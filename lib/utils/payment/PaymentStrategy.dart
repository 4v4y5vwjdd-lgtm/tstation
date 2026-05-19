import 'dart:async';


import '../../models/payment_method.dart';

enum PaymentBusinessType { mission, mystery, register, membershipUpgrade, membership }

abstract class PaymentStrategy {
  Future<Map<String, dynamic>?> createPayment(PaymentMethod method, Map<String, dynamic> registerData);

  Future<String?> jumpToPay(Map<String, dynamic> payData);

  /// 确认支付结果
  Future<Map<String, dynamic>?> verifyPayment( Map<String, dynamic> payData);

}