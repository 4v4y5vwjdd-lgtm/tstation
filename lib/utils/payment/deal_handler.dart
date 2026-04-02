import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../l10n/l10n.dart';
import '../../main.dart';
import '../../models/order.dart';
import '../../models/partner.dart';
import '../../models/payment_method.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../screens/user_profile/deal_record/application_selection/application_selection_screen.dart';
import '../../screens/user_profile/deal_record/post_deal_records_screen.dart';
import '../../screens/user_profile/deal_record/waiting_deal_screen.dart';
import '../toast.dart';
import 'payment_handler.dart';

class DealHandler implements PaymentHandler{
  final Order order;
  final Partner partner;
  final PaymentMethod method;
  DealHandler({
    required this.order,
    required this.partner,
    required this.method
  });
  final _logger = getIt.get<Logger>();
  @override
  void onPaymentCancel() {
    final context = navigatorKey.currentContext;
    if(context == null || !context.mounted)return;
    AppToast.alert(L10n.of(context)!.paymentCancel);
  }

  @override
  void onPaymentError(String message) {
    _logger.e(message);
    final context = navigatorKey.currentContext;
    if(context == null || !context.mounted)return;
    AppToast.alert(L10n.of(context)!.paymentFailed);
  }

  @override
  void onPaymentSuccess(Map<String, dynamic> payData) async{
    try{
      final success = await Order.acceptDeal(dealId: order.id, applicantId: partner.id, paymentMethod: method.id);
      final context = navigatorKey.currentContext;
      if(context == null || !context.mounted)return;
      context.loaderOverlay.show();
      Order? newOrder = await Order.getDealById(context: context, ids: order.id);
      if(!context.mounted) return;
      if (success) {
        if (context.mounted) {
          // Navigator.of(context).pop();
          // Navigator.of(context).pushReplacement(
          //   MaterialPageRoute(
          //     builder: (context) => WaitingDealScreen(
          //       order: newOrder ?? order,
          //       partner: partner,
          //       isOwner: true,
          //       payment: newOrder?.payment ?? order.payment,
          //     ),
          //   ),
          // );
          _goToPostDealRecordsAfterPaymentSuccess();

        }
      } else {
        if (!context.mounted) return;
        Navigator.of(context).pop();
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => ApplicationSelectionScreen(order: newOrder ?? order),
          ),
        );
      }
    }catch(e, s){
      _logger.e(e, stackTrace: s);
    }finally{
      final context = navigatorKey.currentContext;
      if(context != null && context.mounted){
        context.loaderOverlay.hide();
      }
    }
  }
  /// 支付成功：清栈到根后再打开「发任务」待完成 Tab。
  void _goToPostDealRecordsAfterPaymentSuccess() {
    final context = navigatorKey.currentContext;
    if ( context == null || !context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const PostDealRecordsScreen(tabIndex: 2),
      ),
          (route) => route.isFirst,
    );
  }
}