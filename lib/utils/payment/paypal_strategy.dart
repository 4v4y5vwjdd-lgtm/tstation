import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:path/path.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../main.dart';
import '../../models/payment_method.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../services/api.dart';
import '../../widgets/screen/paypal_payment_screen.dart';
import 'PaymentStrategy.dart';

class PayPalStrategy implements PaymentStrategy{
  final PaymentBusinessType businessType;

  PayPalStrategy(this.businessType);
  @override
  Future<Map<String, dynamic>?> createPayment(PaymentMethod method, Map<String, dynamic> registerData)async {
    String? requestPath;
    switch (businessType) {
      case PaymentBusinessType.mission:
        requestPath = method.missionPath;
        break;
      case PaymentBusinessType.mystery:
        requestPath = method.mysteryPath;
        break;
      case PaymentBusinessType.register:
      case PaymentBusinessType.membershipUpgrade:
        requestPath = method.path;
      case PaymentBusinessType.membership:
        requestPath = '/api/paypal/membership';
        break;
    }
    if(requestPath == null) return null;
    final response = await Api().post(
        path: requestPath, payload: registerData);
    if (response?.success ?? false) {
      final data = response!.data!;
      return data;
    } else {
      return null;
    }
  }

  @override
  Future<String?> jumpToPay( Map<String, dynamic> payData)async {
    final context = navigatorKey.currentContext;
    if(context == null) return null;
    final String? approvalUrl = payData['approval_url'];

    if (approvalUrl != null) {
      if (!context.mounted) {
        return null;
      }
      if(kIsWeb) {
        await launchUrl(toUri(approvalUrl));
      } else{
        return await Navigator.of(context).push<String?>(
          MaterialPageRoute(
            builder: (context) =>
                PayPalPaymentScreen(approvalUrl: approvalUrl),
          ),
        );
      }
    }
    return null;
  }

  @override
  Future<Map<String, dynamic>?> verifyPayment(Map<String, dynamic> payData) async{
    final String orderId = payData['order_id']?.toString() ?? '';
    if (orderId.isEmpty) return null;

    final completer = Completer<Map<String, dynamic>?>();
    int timerCount = 0;

    Timer.periodic(const Duration(seconds: 3), (timer) async {
      timerCount++;
      if (timerCount > 20) {
        timer.cancel();
        completer.complete(null); // 超时失败
        return;
      }

      try {
        /*var checkRes = await Api().post(
          path: '/api/user_payment/check-status',
          payload: {'order_id': orderId},
        );*/
        var checkRes = await _checkStatus(orderId);

        if (checkRes!= null) {
          timer.cancel();
          // 将验证成功拿到的 token 存入 payData 传给 Handler 使用
          // payData['token'] = checkRes!.data!['token'];
          completer.complete(checkRes);
        }
      } catch (e) {
        debugPrint('轮询出错: $e');
      }
    });
    return completer.future;
  }
  Future<Map<String, dynamic>?> _checkStatus(String orderId) async {
    String checkPath;
    switch(businessType){
      case PaymentBusinessType.mystery:
        checkPath =  '/api/mystery_payment/check-status';
        break;
      case PaymentBusinessType.register:
      case PaymentBusinessType.membershipUpgrade:
        checkPath = '/api/user_payment/check-status';
        break;
      case PaymentBusinessType.mission:
        checkPath = '/api/deal_payment/check-status';
      case PaymentBusinessType.membership:
        checkPath = '/api/membership_order/check-status';
    }
    final res = await Api().post(path: checkPath, payload: {'order_id': orderId});
    if(res?.success ?? false){
      return res!.data ?? {};
    }else{
      return null;
    }
  }
}