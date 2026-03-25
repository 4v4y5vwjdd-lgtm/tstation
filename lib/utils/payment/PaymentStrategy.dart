import 'dart:async';


import '../../models/payment_method.dart';

abstract class PaymentStrategy {
  Future<Map<String, dynamic>?> createPayment(PaymentMethod method, Map<String, dynamic> registerData);

  Future<String?> jumpToPay(Map<String, dynamic> payData);

  /// 确认支付结果
  Future<bool> verifyPayment( Map<String, dynamic> payData);

}