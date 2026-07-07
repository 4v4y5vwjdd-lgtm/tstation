import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

import '../../l10n/l10n.dart';
import '../../main.dart';
import '../../models/payment_method.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../loading_dialog.dart';
import 'PaymentStrategy.dart';
import 'payment_handler.dart';
import 'union_pay_disclosure.dart';

const String STATUS_CANCEL = 'cancel';
const String STATUS_SUCCESS = 'success';
const String STATUS_FAIL = 'FAIL';
class PaymentContext {
  final PaymentStrategy strategy;
  final PaymentHandler handler;
  PaymentContext({required this.strategy, required this.handler});
  final _logger = getIt.get<Logger>();
  Future<void> pay(BuildContext context, PaymentMethod method, Map<String, dynamic> registerData) async {


    try {
      // if (requiresUnionPayDisclosure(strategy)) {
      //   final agreed = await ensureUnionPayDisclosureConsent(context);
      //   if (!agreed) {
      //     if (context.mounted) handler.onPaymentCancel();
      //     return;
      //   }
      // }

      _showLoading();
      final payData = await strategy.createPayment(method, registerData);

      // 关闭加载弹窗
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();

      if (payData == null) {
        handler.onPaymentError('创建订单失败');
        return;
      }
      if(!context.mounted)return;
      final message =  L10n.of(context)!.syncingPayment;
      final result = await strategy.jumpToPay(payData);
      if (result == STATUS_SUCCESS) {
        _showLoading(message:message);
        final resultData = await strategy.verifyPayment(payData);
        _hideLoading();
        if (resultData != null) {
          handler.onPaymentSuccess( resultData);
          _logger.i('支付最终成功');
        } else {
          handler.onPaymentError('状态未同步');
          _logger.w('支付状态未确认');
        }
      } else if (result == STATUS_CANCEL) {
        if (context.mounted) handler.onPaymentCancel();
      } else if (result == STATUS_FAIL) {
        if (context.mounted) {
          handler.onPaymentError(L10n.of(context)!.paymentFailed);
        }
      }

    } catch (e, s) {
      _hideLoading();
      handler.onPaymentError(e.toString());
      _logger.e(e.toString(), stackTrace: s);
    }
  }

  void _showLoading({String? message}) {
    final ctx = navigatorKey.currentContext;
    if (ctx == null) return;
    showDialog(context: ctx, barrierDismissible: false, builder: (_) => LoadingDialog(text: message));
  }

  void _hideLoading() {
    final ctx = navigatorKey.currentContext;
    if (ctx == null) return;
    if (ctx.mounted) Navigator.of(ctx, rootNavigator: true).pop();
  }
}