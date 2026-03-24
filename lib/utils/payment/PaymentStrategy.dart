import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../models/payment_method.dart';

abstract class PaymentStrategy {
  Future<Map<String, dynamic>?> createPayment(PaymentMethod method, Map<String, dynamic> registerData);

  Future<String?> jumpToPay(BuildContext context, Map<String, dynamic> payData);

  /// 确认支付结果
  Future<bool> verifyPayment(BuildContext context, Map<String, dynamic> payData);

}