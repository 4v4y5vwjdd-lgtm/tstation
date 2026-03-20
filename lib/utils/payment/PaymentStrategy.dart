import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../l10n/l10n.dart';
import '../../models/payment_method.dart';
import '../../models/user.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../screens/authentication/register_pwd_screen.dart';
import '../../services/api.dart';
import '../toast.dart';

abstract class PaymentStrategy {
  Future<Map<String, dynamic>?> createPayment(PaymentMethod method, Map<String, dynamic> registerData);

  Future<String?> jumpToPay(BuildContext context, Map<String, dynamic> payData);

  /// 确认支付结果
  Future<bool> verifyPayment(BuildContext context, Map<String, dynamic> payData);

}