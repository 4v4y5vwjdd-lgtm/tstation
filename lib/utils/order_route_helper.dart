import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../enums/mystery_order_status.dart';
import '../enums/order_type.dart';
import '../enums/user_member_status.dart';
import '../enums/user_verify_status.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/bank_verify_model.dart';
import '../models/cancellation.dart';
import '../models/identity_verify_model.dart';
import '../models/listing_blind_box_summary.dart';
import '../models/mystery_deal.dart';
import '../models/mystery_not_complete.dart';
import '../models/mystery_order.dart';
import '../models/mystery_payment.dart';
import '../models/order.dart';
import '../models/refund.dart';
import '../models/review.dart';
import '../models/user.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/idle_goods_screen/idle_goods_main_screen.dart';
import '../screens/jury/jury_dispute_entry.dart';
import '../screens/order/apis/mystery_api.dart';
import '../screens/order/apis/mystery_debate_api.dart';
import '../screens/order/apis/mystery_favorites_api.dart';
import '../screens/order/apis/mystery_order_api.dart';
import '../screens/settings/verify/bank_verify_screen.dart';
import '../screens/settings/verify/identity_verify_screen.dart';
import '../screens/user_profile/deal_record/do_mystery_screen.dart';
import '../screens/user_profile/deal_record/post_mystery_screen.dart';
import '../screens/user_profile/mystery_deal_record/cancelled_mystery_screen.dart';
import '../screens/user_profile/mystery_deal_record/completed_mystery_screen.dart';
import '../screens/user_profile/mystery_deal_record/failed_mystery_screen.dart';
import '../screens/user_profile/mystery_deal_record/mystery_application_selection_screen.dart';
import '../screens/user_profile/mystery_deal_record/mystery_review_screen.dart';
import '../screens/user_profile/mystery_deal_record/waiting_mystery_screen.dart';
import '../screens/user_profile/transaction_record/withdraw_screen.dart';
import '../widgets/navigation.dart';
import '../widgets/screen/plan_select_page.dart';
import '../widgets/screen/view_mystery_screen.dart';
import '../widgets/screen/web_screen.dart';
import 'common.dart';
import 'deal.dart';
import 'dialog.dart';
import 'misc.dart';
import 'toast.dart';

class OrderRouteHelper {
  OrderRouteHelper._();

  static Future<String?> navigatorByStatus({required int orderId}) async {
    final context = navigatorKey.currentContext;
    if (context == null) return null;
    String? res;
    try {
      context.loaderOverlay.show();
      final order = await MysteryOrderApi.getOrderById(orderId: orderId);
      if (!context.mounted) return null;
      res = await _navByStatus(order);
    } catch (e) {
      getIt.get<Logger>().e(e);
      return null;
    }
    return res;
  }

  static Future<String?> navWithLoader(
      {required Future<int?> Function() fetchIdAction}) async {
    final context = navigatorKey.currentContext;
    if (context == null) return null;
    context.loaderOverlay.show();
    String? res;
    try {
      final orderId = await fetchIdAction();
      if (orderId == null) return null;
      final order = await MysteryOrderApi.getOrderById(orderId: orderId);
      if (!context.mounted) return null;
      res = await _navByStatus(order);
    } finally {
      if (context.mounted) context.loaderOverlay.hide();
    }
    return res;
  }

  static Future<String?> navByStatus(String type, int orderId) async {
    final ctx = navigatorKey.currentContext;
    if (ctx == null) return null;
    var res;
    ctx.loaderOverlay.show();
    if (type == OrderType.mystery.name) {
      res = await OrderRouteHelper.navigatorByStatus(orderId: orderId);
    } else {
      // Deal
      ctx.loaderOverlay.show();
      final user = getIt.get<User>();
      final Order order = await Order.getDealById(context: ctx, ids: orderId);
      if (!ctx.mounted) return null;
      final page = await pagePresetByStatus(
          order: order, user: user, context: ctx, cancelId: order.cancelId);
      if (!ctx.mounted) return null;
      ctx.loaderOverlay.hide();
      res = await pushScreen(ctx, page);
    }
    return res;
  }

  static Future<void> navigatorToWithdraw() async {
    final user = getIt.get<User>();
    final context = navigatorKey.currentContext;
    if (context == null) return;
    if (user.kyc == UserVerifyStatus.confirmed &&
        user.withdrawStatus == UserVerifyStatus.confirmed) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => WithdrawScreen()),
      );
      return;
    } else if (user.kyc != UserVerifyStatus.confirmed) {
      if (user.kyc == UserVerifyStatus.pending) {
        pushScreen(context, IdentityVerifyScreen());
        return;
      } else {
        context.loaderOverlay.show();
        try {
          final model = await IdentityVerifyModel.getLasterModel();
          if (!context.mounted) return;
          if (model != null) {
            pushScreen(
                context,
                IdentityVerifyScreen(
                  initialStatus: user.kyc,
                  model: model,
                ));
          }
        } finally {
          context.loaderOverlay.hide();
        }
        return;
      }
    } else if (user.withdrawStatus != UserVerifyStatus.confirmed) {
      if (user.withdrawStatus == UserVerifyStatus.pending) {
        context.loaderOverlay.show();
        try {
          final model = await IdentityVerifyModel.getLasterModel();
          if (!context.mounted) return;
          context.loaderOverlay.hide();
          if (model == null) return;
          pushScreen(
              context,
              BankVerifyScreen(
                accountHolderName: model.idName,
              ));
        } finally {}
      } else {
        context.loaderOverlay.show();
        try {
          final res = await Future.wait([
            BankVerifyModel.getModel(),
            IdentityVerifyModel.getLasterModel()
          ]);
          final bank = res[0] as BankVerifyModel?;
          final identity = res[1] as IdentityVerifyModel;
          if (!context.mounted) return;
          if (bank != null) {
            pushScreen(
                context,
                BankVerifyScreen(
                  initialModel: bank,
                  accountHolderName: identity.idName,
                ));
          }
        } finally {
          context.loaderOverlay.hide();
        }
      }
    }
  }

  static Future<String?> _navByStatus(MysteryOrder order) async {
    GetIt.instance.get<Logger>().e(order.statusName);
    final context = navigatorKey.currentContext;
    if (context == null) return null;
    final user = getIt.get<User>();
    final status = MysteryOrderStatus.fromId(order.orderStatus!);
    bool isConfirm = order.orderStatus == MysteryOrderStatus.confirm.id;
    if (status == MysteryOrderStatus.cancel) {
      final res = await Future.wait([
        MysteryPayment.fetchPaymentDetails(
          orderId: order.id,
        ),
        Cancellation.fetchByOrderId(orderId: order.id)
      ]);
      MysteryPayment? payment = res[0] as MysteryPayment?;
      Cancellation? cancellation = res[1] as Cancellation?;
      Refund? refund;
      if (payment != null && payment.refundedId != null) {
        refund = await Refund.fetchRefund(id: payment.refundedId!);
      }
      if (!context.mounted) return null;
      context.loaderOverlay.hide();
      return Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) =>
              CancelledMysteryScreen(
                order: order,
                payment: payment,
                cancellation: cancellation!,
                userId: user.id!,
                refund: refund,
              ),
        ),
      );
    } else if (status == MysteryOrderStatus.executing ||
        status == MysteryOrderStatus.confirm) {
      final payment = await MysteryPayment.fetchPaymentDetails(
        orderId: order.id,
      );
      bool isOwner = !(user.id == order.applicantId);
      if (!context.mounted) return null;
      context.loaderOverlay.hide();
      if (isOwner) {
        return pushScreen(
            context,
            WaitingMysteryScreen(
              order: order,
              partner: order.applicant!,
              isApplicant: false,
              payment: payment,
              enableReminder: isConfirm,
            ));
      } else {
        return pushScreen(
            context,
            WaitingMysteryScreen(
              order: order,
              partner: order.owner!,
              isApplicant: true,
              payment: payment,
              enableReminder: isConfirm,
            ));
      }
    } else if (status == MysteryOrderStatus.complete) {
      bool isOwner = !(user.id == order.applicantId);
      var res = await Future.wait([
        Order.getReview(
            recipientId: user.id!,
            dealId: order.id,
            type: OrderType.mystery.name),
        MysteryPayment.fetchPaymentDetails(orderId: order.id)
      ]);
      Review? review = res[0] as Review?;
      MysteryPayment? payment = res[1] as MysteryPayment?;
      if (!context.mounted) return null;
      context.loaderOverlay.hide();
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) =>
              CompletedMysteryScreen(
                order: order,
                review: review,
                doRecord: isOwner,
                payment: payment,
              ),
        ),
      );
    } else if (status == MysteryOrderStatus.rate) {
      final isReview = await Order.reviewed(order.id, OrderType.mystery.name);
      final status = MysteryOrderStatus.fromId(order.orderStatus!);
      final futures = <Future<dynamic>>[];
      bool isOwner = order.owner!.id == user.id;
      futures.add(MysteryPayment.fetchPaymentDetails(orderId: order.id));
      // 查看是否已评价对方
      if (isReview) {
        futures.add(Order.getReview(
            recipientId: user.id!,
            dealId: order.id,
            type: OrderType.mystery.name));
      }
      final results = await Future.wait(futures);
      final payment = results[0] as MysteryPayment;

      final partner = isOwner ? order.applicant! : order.owner!;
      if (!context.mounted) return null;
      context.loaderOverlay.hide();
      if (status == MysteryOrderStatus.rate) {
        if (!isReview) {
          pushScreen(
              context,
              MysteryReviewScreen(
                  order: order,
                  partner: partner,
                  payment: payment,
                  isOwner: isOwner));
        } else {
          final review = results[1] as Review?;
          pushScreen(
              context,
              CompletedMysteryScreen(
                  order: order,
                  review: review,
                  doRecord: isOwner,
                  payment: payment));
        }
      } else if (status == MysteryOrderStatus.complete) {
        final review = results[1] as Review?;
        context.loaderOverlay.hide();
        pushScreen(
            context,
            CompletedMysteryScreen(
                order: order,
                review: review,
                doRecord: isOwner,
                payment: payment));
      }
    } else if (status == MysteryOrderStatus.debatable) {
      final res = await Future.wait([
        MysteryDebateApi.getDebate(orderId: order.id),
        MysteryApi.getDealById(id: order.mysteryId),
        MysteryPayment.fetchPaymentDetails(orderId: order.id),
      ]);
      final notComplete = res[0] as MysteryNotComplete;
      final deal = res[1] as MysteryDeal;
      final payment = res[2] as MysteryPayment?;
      bool isOwner = deal.owner!.id == user.id;
      if (context.mounted && payment != null) {
        final page = await JuryDisputeEntry.buildMysteryReplyOrJuryProgress(
          order: order,
          partner: isOwner ? order.applicant! : deal.owner!,
          notCompleted: notComplete,
          isOwner: isOwner,
          deal: deal,
          payment: payment,
        );
        if (!context.mounted) return null;
        context.loaderOverlay.hide();
        return await Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => page),
        );
      }
    } else if (status == MysteryOrderStatus.failed) {
      final res = await Future.wait([
        MysteryPayment.fetchPaymentDetails(
          orderId: order.id,
        ),
        MysteryDebateApi.getDebate(orderId: order.id)
      ]);
      MysteryOrder newOrder = order;
      bool isOwner = order.owner?.id == user.id;
      MysteryPayment? payment = res[0] as MysteryPayment?;
      MysteryNotComplete notComplete = res[1] as MysteryNotComplete;
      if (payment?.refundedId == null) {
        if (context.mounted) AppToast.warn(L10n.of(context)!.noResult);
        return null;
      }
      final refund = await Refund.fetchRefund(id: payment!.refundedId!);
      if (!context.mounted) return null;
      context.loaderOverlay.hide();
      return Navigator.of(context).push(
        MaterialPageRoute(
            builder: (context) =>
                FailedMysteryScreen(
                  isOwner: isOwner,
                  payment: payment,
                  notCompleted: notComplete,
                  order: newOrder,
                  refund: refund!,
                )),
      );
    } else if (status == MysteryOrderStatus.applying) {
      bool isOwner = order.owner?.id == user.id;
      if (!isOwner) {
        context.loaderOverlay.hide();
        return pushScreen(context, DoMysteryScreen(tabIndex: 0));
      } else {
        final newDealFuture = MysteryApi.getMysteryDetails(id: order.mysteryId);
        final favoriteFuture =
        MysteryFavoritesApi.checkFavorites(mysteryId: order.mysteryId);
        final favorite = await favoriteFuture;
        final deal = await newDealFuture;
        if (deal == null) return null;
        final bool hasDoing = (deal.doingCount ?? 0) > 0;
        final bool hasApplied = deal.applicationsCount > 0;
        if (context.mounted) {
          context.loaderOverlay.hide();
          return Navigator.of(context).push(MaterialPageRoute(
              builder: (context) =>
                  ViewMysteryScreen(
                    deal: deal,
                    initFavorite: favorite,
                    customButtonText: hasApplied
                        ? L10n.of(context)!.application(deal.applicationsCount)
                        : L10n.of(context)!.unpublish,
                    customButtonColor: Colors.red,
                    customOnPressed: hasApplied
                        ? () {
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) =>
                              MysteryApplicationSelectionScreen(
                                deal: deal,
                              )));
                    }
                        : () {
                      showUnpublishDealDialog(
                          deal: deal, context: context);
                    },
                  )));
        }
      }
      return null;
    } else if (status == MysteryOrderStatus.pending) {
      // TODO pending
      bool isOwner = order.owner?.id == user.id;
      if (!isOwner) {
        context.loaderOverlay.hide();
        return pushScreen(context, DoMysteryScreen(tabIndex: 1));
      } else {
        context.loaderOverlay.hide();
        return pushScreen(context, PostMysteryScreen(tabIndex: 2));
      }
    } else if (status == MysteryOrderStatus.withdraw) {
      // 取消申请
      /*bool isOwner = order.owner?.id == user.id;
      if (!isOwner) {
        context.loaderOverlay.hide();
        return pushScreen(context, DoMysteryScreen(tabIndex: 1));
      } else {
        context.loaderOverlay.hide();
        return pushScreen(context, PostMysteryScreen(tabIndex: 2));
      }*/
      context.loaderOverlay.hide();
      AppToast.warn(L10n.of(context)!.orderHasBeenCanceled);
    }
    else {
      context.loaderOverlay.hide();
    }
    return null;
  }

  static Future<void> navigateToTimeTradingRegistration(
      BuildContext context) async {
    final user = getIt.get<User>();

    if (user.hasMembership) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => DealAppLayout(index: 4),
        ),
      );
      return;
    }

    final phone = createPhoneNumber(
      isdCode: user.phoneCountryCode,
      phoneNumber: user.phoneNumber,
    );

    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) =>
            PlanSelectionPage(phone: phone, isRegister: false,),
      ),
    );
  }

  // 导航到APP内部的某个页面
  static Future<void> navigateToInternalPage(String path) async {
    final user = GetIt.instance.get<User>();
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    if (path == '/profile') {
      if (user.hasMembership) {
        await Navigator.of(context).pushNamed(path);
        return;
      } else {
        await pushScreen(
            context, IdleGoodsMainScreen(initTab: MainTab.profile,));
        return;
      }
    }
    if (path == '/draw_mystery') {
      context.loaderOverlay.show();
      final url = await ListingBlindBoxSummary.launchUrl();
      if (!context.mounted) return;
      context.loaderOverlay.hide();

      if (url == null) return;

      await pushScreen(
        context,
        WebScreen(
          approvalUrl: url,
          title: L10n.of(context)!.listingBlindBoxWebTitle,
          returnActionLabel: L10n.of(context)!.returnIdleGoods,
          onReturnAction: () {
            Navigator.of(context).pop();
          },
          shouldExitOnBack: _isListingBlindBoxListUrl,
        ),
      );
      return;
    }
    if(path == '/time_profile'){
      await pushScreen(context, DealAppLayout(index: 4));
      return;
    }
    await Navigator.of(context).pushNamed(path);
  }
  static bool _isListingBlindBoxListUrl(String url) {
    try {
      var path = Uri.parse(url).path;
      if (path.endsWith('/')) {
        path = path.substring(0, path.length - 1);
      }
      return path.endsWith('/app/blindbox');
    } catch (_) {
      return false;
    }
  }
}
