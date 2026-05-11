import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../enums/mystery_order_status.dart';
import '../enums/order_type.dart';
import '../main.dart';
import '../models/cancellation.dart';
import '../models/mystery_deal.dart';
import '../models/mystery_not_complete.dart';
import '../models/mystery_order.dart';
import '../models/mystery_payment.dart';
import '../models/order.dart';
import '../models/refund.dart';
import '../models/review.dart';
import '../models/user.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/jury/jury_dispute_entry.dart';
import '../screens/order/apis/mystery_api.dart';
import '../screens/order/apis/mystery_debate_api.dart';
import '../screens/order/apis/mystery_order_api.dart';
import '../screens/user_profile/deal_record/do_mystery_screen.dart';
import '../screens/user_profile/deal_record/post_mystery_screen.dart';
import '../screens/user_profile/mystery_deal_record/cancelled_mystery_screen.dart';
import '../screens/user_profile/mystery_deal_record/completed_mystery_screen.dart';
import '../screens/user_profile/mystery_deal_record/failed_mystery_screen.dart';
import '../screens/user_profile/mystery_deal_record/mystery_review_screen.dart';
import '../screens/user_profile/mystery_deal_record/waiting_mystery_screen.dart';
import 'common.dart';
import 'deal.dart';

class OrderRouteHelper{
  OrderRouteHelper._();

  static Future<String?> navigatorByStatus(
      {required int orderId})async{
    final context = navigatorKey.currentContext;
    if(context == null) return null;
    String? res;
    try{
      context.loaderOverlay.show();
      final order = await MysteryOrderApi.getOrderById(orderId: orderId);
      if(!context.mounted)return null;

      res = await _navByStatus(order);
    }catch(e){
      getIt.get<Logger>().e(e);
      return null;
    }
    return res;
  }
  static Future<String?> navWithLoader(
      {required Future<int?> Function() fetchIdAction})async{
    final context = navigatorKey.currentContext;
    if(context == null) return null;
    context.loaderOverlay.show();
    String? res;
    try{
      final orderId = await fetchIdAction();
      if(orderId == null) return null;
      final order = await MysteryOrderApi.getOrderById(orderId: orderId);
      if(!context.mounted)return null;
      res = await _navByStatus(order);
    }finally{
      if(context.mounted) context.loaderOverlay.hide();
    }
    return res;
  }

  static Future<String?> navByStatus( String type, int orderId)async{
    final ctx = navigatorKey.currentContext;
    if(ctx == null) return null;
    var res;
    ctx.loaderOverlay.show();
    if(type == OrderType.mystery.name){
      res = await OrderRouteHelper.navigatorByStatus(orderId: orderId);
    }else{
      // Deal
      ctx.loaderOverlay.show();
      final user = getIt.get<User>();
      final Order order  = await Order.getDealById(context: ctx, ids: orderId);
      if(!ctx.mounted)return null;
      final page = await pagePresetByStatus(order: order, user: user, context: ctx, cancelId: order.cancelId);
      if(!ctx.mounted)return null;
      ctx.loaderOverlay.hide();
      res = pushScreen(ctx, page);
    }
    return res;
  }
  static Future<String?> _navByStatus(MysteryOrder order)async{
    final context = navigatorKey.currentContext;
    if(context == null) return null;
    final user = getIt.get<User>();
    final status = MysteryOrderStatus.fromId(order.orderStatus!);
    bool isConfirm = order.orderStatus == MysteryOrderStatus.confirm.id;
    if(status == MysteryOrderStatus.cancel){
      final res = await Future.wait([
        MysteryPayment.fetchPaymentDetails(
          orderId: order.id,
        ),
        Cancellation.fetchByOrderId(orderId: order.id)
      ]);
      MysteryPayment? payment =  res[0] as MysteryPayment?;
      Cancellation? cancellation = res[1] as Cancellation?;
      Refund? refund;
      if(payment != null && payment.refundedId != null){
        refund = await Refund.fetchRefund(id: payment.refundedId!);
      }
      if (!context.mounted) return null;
      context.loaderOverlay.hide();
      return Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => CancelledMysteryScreen(
            order: order,
            payment: payment,
            cancellation: cancellation!,
            userId: user.id!,
            refund: refund,),
        ),
      );
    }
    else if(status == MysteryOrderStatus.executing || status == MysteryOrderStatus.confirm){
      final payment = await MysteryPayment.fetchPaymentDetails(
        orderId: order.id,
      );
      bool isOwner = !(user.id == order.applicantId);
      if(!context.mounted) return null;
      context.loaderOverlay.hide();
      if(isOwner){
        return pushScreen(context, WaitingMysteryScreen(order: order, partner: order.applicant!, isApplicant: false, payment: payment, enableReminder: isConfirm,));
      }else{
        return pushScreen(context, WaitingMysteryScreen(order: order, partner: order.owner!, isApplicant: true, payment: payment, enableReminder: isConfirm,));
      }
    }
    else if(status == MysteryOrderStatus.complete){
      bool isOwner = !(user.id == order.applicantId);
      var res = await Future.wait([
        Order.getReview(recipientId: user.id!, dealId: order.id, type: OrderType.mystery.name),
        MysteryPayment.fetchPaymentDetails(orderId: order.id)
      ]);
      Review? review = res[0] as Review?;
      MysteryPayment? payment = res[1] as MysteryPayment?;
      if(!context.mounted)return null;
      context.loaderOverlay.hide();
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => CompletedMysteryScreen(
            order: order,
            review: review,
            doRecord: isOwner,
            payment: payment,
          ),
        ),
      );
    }
    else if(status == MysteryOrderStatus.rate){
      final isReview = await Order.reviewed(order.id, OrderType.mystery.name);
      final status = MysteryOrderStatus.fromId(order.orderStatus!);
      final futures = <Future<dynamic>>[];
      bool isOwner = order.owner!.id == user.id;
      futures.add(MysteryPayment.fetchPaymentDetails(orderId: order.id));
      // 查看是否已评价对方
      if(isReview){
        futures.add(Order.getReview(recipientId: user.id!, dealId: order.id, type: OrderType.mystery.name));
      }
      final results = await Future.wait(futures);
      final payment = results[0] as MysteryPayment;

      final partner = isOwner ? order.applicant! : order.owner!;
      if(!context.mounted)return null;
      context.loaderOverlay.hide();
      if(status == MysteryOrderStatus.rate){
        if(!isReview){
          pushScreen(context, MysteryReviewScreen(order: order, partner: partner, payment: payment, isOwner: isOwner));
        }else{
          final review = results[1] as Review?;
          pushScreen(context, CompletedMysteryScreen(order: order, review: review, doRecord: isOwner, payment: payment));
        }
      }else if(status == MysteryOrderStatus.complete){
        final review = results[1] as Review?;
        context.loaderOverlay.hide();
        pushScreen(context, CompletedMysteryScreen(order: order, review: review, doRecord: isOwner, payment: payment));
      }
    }
    else if(status == MysteryOrderStatus.debatable){
      final res = await Future.wait([
        MysteryDebateApi.getDebate(orderId: order.id),
        MysteryApi.getDealById(id: order.mysteryId),
        MysteryPayment.fetchPaymentDetails(orderId: order.id),
      ]);
      final notComplete = res[0] as MysteryNotComplete;
      final deal = res[1] as MysteryDeal;
      final payment = res[2] as MysteryPayment?;
      bool isOwner = deal.owner!.id == user.id;
      if(context.mounted && payment != null) {
        final page = await JuryDisputeEntry.buildMysteryReplyOrJuryProgress(
          order: order,
          partner: isOwner ? order.applicant! : deal.owner!,
          notCompleted: notComplete,
          isOwner: isOwner,
          deal: deal,
          payment: payment,
        );
        if (!context.mounted) return null;
        return await Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => page),
        );
      }
    }
    else if(status == MysteryOrderStatus.failed){
      final res = await Future.wait([
        MysteryPayment.fetchPaymentDetails(
          orderId: order.id,
        ),
        MysteryDebateApi.getDebate(orderId: order.id)
      ]);
      MysteryOrder newOrder = order;
      bool isOwner = order.owner?.id == user.id;
      MysteryPayment? payment =  res[0] as MysteryPayment?;
      MysteryNotComplete notComplete = res[1] as MysteryNotComplete;
      if (!context.mounted) return null;
      context.loaderOverlay.hide();
      return Navigator.of(context).push(
        MaterialPageRoute(
            builder: (context) => FailedMysteryScreen(isOwner: isOwner, payment: payment, notCompleted: notComplete, order: newOrder,)
        ),
      );
    }
    else if(status == MysteryOrderStatus.pending){
      context.loaderOverlay.hide();
      bool isOwner = order.owner?.id == user.id;
      if(!isOwner){
        return pushScreen(context, DoMysteryScreen(tabIndex: 1));
      }else{
        return pushScreen(context, PostMysteryScreen(tabIndex: 2));
      }
    }
    return null;
  }

}