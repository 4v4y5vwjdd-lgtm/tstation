import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../main.dart';
import '../../models/payment_method.dart';
import '../../services/api.dart';
import '../../widgets/screen/fpay_cashier_screen.dart';
import 'PaymentStrategy.dart';

class CreditCardStrategy implements PaymentStrategy{
  @override
  Future<Map<String, dynamic>?> createPayment(PaymentMethod method, Map<String, dynamic> registerData) async{
    final response = await Api().post(
        path: method.path ?? '', payload: registerData);
    if (response?.success ?? false) {
      final data = response!.data!;
      return data;
    } else {
      return null;
    }
  }

  @override
  Future<String?> jumpToPay(Map<String, dynamic> payData) async{
    final context = navigatorKey.currentContext;
    if(context == null) return null;
    final String? payUrl = payData['payUrl'];
    final String? successUrl = payData['successUrl'];
    if (payUrl != null) {
      if (!context.mounted) {
        return null;
      }
      return await Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) =>
              FPayCashierScreen(payUrl: payUrl, successUrl: successUrl!,),
        ),
      );
    }
    return null;
  }

  @override
  Future<bool> verifyPayment(Map<String, dynamic> payData)async {
    final String orderId = payData['order_id']?.toString() ?? '';
    if (orderId.isEmpty) return false;

    // 将你的 Timer 逻辑转为 Future 包装，配合 await 使用
    final completer = Completer<bool>();
    int timerCount = 0;

    Timer.periodic(const Duration(seconds: 3), (timer) async {
      timerCount++;
      if (timerCount > 20) {
        timer.cancel();
        completer.complete(false); // 超时失败
        return;
      }

      try {
        var checkRes = await Api().post(
          path: '/api/user_payment/check-status',
          payload: {'order_id': orderId},
        );

        if (checkRes?.success ?? false) {
          timer.cancel();
          // 将验证成功拿到的 token 存入 payData 传给 Handler 使用
          payData['token'] = checkRes!.data!['token'];
          completer.complete(true);
        }
      } catch (e) {
        debugPrint('轮询出错: $e');
      }
    });
    return completer.future;
  }

}