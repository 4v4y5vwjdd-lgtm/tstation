import 'package:flutter/cupertino.dart';

abstract class PaymentHandler {
  /// 支付真正成功后的逻辑（比如跳转到结果页、弹出奖励弹窗）
  void onPaymentSuccess(BuildContext context, Map<String, dynamic> payData);

  /// 支付取消后的逻辑
  void onPaymentCancel(BuildContext context);

  /// 支付失败或异常
  void onPaymentError(BuildContext context, String message);
}