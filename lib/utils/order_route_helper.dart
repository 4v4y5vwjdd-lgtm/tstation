import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../enums/mystery_order_status.dart';
import '../enums/order_type.dart';
import '../models/cancellation.dart';
import '../models/mystery_order.dart';
import '../models/mystery_payment.dart';
import '../models/order.dart';
import '../models/refund.dart';
import '../models/review.dart';
import '../models/user.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/order/apis/mystery_order_api.dart';
import '../screens/user_profile/mystery_deal_record/cancelled_mystery_screen.dart';
import '../screens/user_profile/mystery_deal_record/completed_mystery_screen.dart';
import '../screens/user_profile/mystery_deal_record/mystery_review_screen.dart';
import '../screens/user_profile/mystery_deal_record/waiting_mystery_screen.dart';
import 'common.dart';
import 'deal.dart';

class OrderRouteHelper{
  OrderRouteHelper._();

  static Future<String?> navigatorByStatus(BuildContext context,
      {required int orderId})async{

    context.loaderOverlay.show();
    String? res;
    try{
      final order = await MysteryOrderApi.getOrderById(orderId: orderId);
      if(!context.mounted)return null;
      res = await _navByStatus(context, order);
    }finally{
      if(context.mounted) context.loaderOverlay.hide();
    }
    return res;
  }
  static Future<String?> navWithLoader(BuildContext context,
      {required Future<int?> Function() fetchIdAction})async{

    context.loaderOverlay.show();
    String? res;
    try{
      final orderId = await fetchIdAction();
      if(orderId == null) return null;
      final order = await MysteryOrderApi.getOrderById(orderId: orderId);
      if(!context.mounted)return null;
      res = await _navByStatus(context, order);
    }finally{
      if(context.mounted) context.loaderOverlay.hide();
    }
    return res;
  }

  static Future<String?> navByStatus(BuildContext ctx, String type, int orderId)async{
    var res;
    if(type == OrderType.mystery.name){
      res = await OrderRouteHelper.navigatorByStatus(ctx, orderId: orderId);
    }else{
      // Deal
      ctx.loaderOverlay.show();
      final user = getIt.get<User>();
      final Order order  = await Order.getDealById(context: ctx, ids: orderId);
      if(!ctx.mounted)return null;
      final page = await pagePresetByStatus(order: order, user: user, context: ctx, cancelId: order.cancelId);
      if(!ctx.mounted)return null;
      res = pushScreen(ctx, page);
      ctx.loaderOverlay.hide();
    }
    return res;
  }
  static Future<String?> _navByStatus(BuildContext context, MysteryOrder order)async{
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
      if(status == MysteryOrderStatus.rate){
        if(!isReview){
          pushScreen(context, MysteryReviewScreen(order: order, partner: partner, payment: payment, isOwner: isOwner));
        }else{
          final review = results[1] as Review?;
          pushScreen(context, CompletedMysteryScreen(order: order, review: review, doRecord: isOwner, payment: payment));
        }
      }else if(status == MysteryOrderStatus.complete){
        final review = results[1] as Review?;
        pushScreen(context, CompletedMysteryScreen(order: order, review: review, doRecord: isOwner, payment: payment));
      }
    }
    return null;
  }

}