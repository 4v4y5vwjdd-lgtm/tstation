import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

import '../../l10n/l10n.dart';
import '../../models/payment_method.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../loading_dialog.dart';
import '../toast.dart';
import 'PaymentStrategy.dart';
import 'payment_handler.dart';

const String STATUS_CANCEL = 'cancel';
const String STATUS_SUSCCESS = 'success';
class PaymentContext {
  final PaymentStrategy strategy;
  final PaymentHandler handler;
  PaymentContext({required this.strategy, required this.handler});
  final _logger = getIt.get<Logger>();
  Future<void> pay(BuildContext context, PaymentMethod method, Map<String, dynamic> registerData) async {


    try {
      _showLoading(context);
      final payData = await strategy.createPayment(method, registerData);

      // 关闭加载弹窗
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();

      if (payData == null) {
        handler.onPaymentError(context, '创建订单失败');
        return;
      }
      if(!context.mounted)return;
      final result = await strategy.jumpToPay(context, payData);
      if (result == STATUS_SUSCCESS) {
        _showLoading(context);
        final success = await strategy.verifyPayment(context, payData);
        _hideLoading(context);
        if (success) {
          handler.onPaymentSuccess(context, payData);
          _logger.i('支付最终成功');
        } else {
          handler.onPaymentError(context, '状态未同步');
          _logger.w('支付状态未确认');
        }
      } else if (result == STATUS_CANCEL && context.mounted) {
        handler.onPaymentCancel(context);
      }

    } catch (e) {
      _hideLoading(context);
      handler.onPaymentError(context, e.toString());
      _logger.e(e.toString());
    }
  }

  void _showLoading(BuildContext context, {String? message}) {
    showDialog(context: context, barrierDismissible: false, builder: (_) => LoadingDialog(text: message));
  }

  void _hideLoading(BuildContext context) {
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
  }
}