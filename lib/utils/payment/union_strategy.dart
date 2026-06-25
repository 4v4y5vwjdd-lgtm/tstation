import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../../main.dart';
import '../../models/payment_method.dart';
import '../../services/api.dart';
import '../../widgets/screen/union_pay_screen.dart';
import 'PaymentStrategy.dart';
import 'payment_context.dart';

///
/// 银联支付(银联支付, 中消金支付)
class UnionStrategy implements PaymentStrategy{
  final PaymentBusinessType businessType;

  UnionStrategy(this.businessType);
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
        requestPath = '/api/union-pay/membership';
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
    if (context == null) return null;
    final String? approvalUrl = payData['url'];
    GetIt.instance.get<Logger>().d(payData);
    if (approvalUrl != null) {
      if (!context.mounted) {
        return null;
      }
      return await Navigator.of(context).push<String?>(
        MaterialPageRoute(
          builder: (context) =>
              UnionPayScreen(approvalUrl: approvalUrl,
                successUrl: 'jbjhk://payment/success',),
        ),
      );

    }
    return null;
  }
  // static const MethodChannel _sicpayChannel = MethodChannel('com.sicpay.plugin/pay');
  // @override
  // Future<String?> jumpToPay(Map<String, dynamic> payData) async {
  //   GetIt.instance.get<Logger>().d(payData);
  //
  //   // 从你传入的返回数据结构中提取 "data" 节点
  //   final Map<String, dynamic>? orderData = payData['data'];
  //   if (orderData == null) return null;
  //
  //   try {
  //     // 2. 根据官方接口规范组装传递给原生 SDK 的 JSONObject 参数
  //     final Map<String, dynamic> sdkParams = {
  //       'busi_code': 'PRE_PAY', // 预下单支付固定传 PRE_PAY
  //       'merchant_no': orderData['agencyId']?.toString() ?? '', // 对应商户号 agencyId
  //       'terminal_no': orderData['terminal_no']?.toString() ?? '', // 终端号
  //       'token_id': orderData['token_id']?.toString() ?? '', // 支付授权码
  //       'access_type': '2', // SDK端必传，固定为2
  //       'bank_code': payData['bank_code']?.toString() ?? '', // 直连云闪付/银联组件，跳过收银台直接唤起,
  //       'version': '2.0.0'
  //     };
  //     GetIt.instance.get<Logger>().d(sdkParams);
  //     // 3. 异步调用 Android 原生通道，并传入标题
  //     final String? nativeResultString = await _sicpayChannel.invokeMethod('startPay', {
  //       'orderData': sdkParams,
  //       'title': '银联安全支付',
  //     });
  //
  //     if (nativeResultString != null) {
  //       final Map<String, dynamic> resultJson = jsonDecode(nativeResultString);
  //       String respCode = resultJson['resp_code']?.toString() ?? '';
  //
  //       // 4. 返回支付状态：由于中消金同步返回 "00" 代表成功，在此处映射
  //       if (respCode == '00') {
  //         return STATUS_SUCCESS;
  //       } else {
  //         return STATUS_FAIL;
  //       }
  //     }
  //   } on PlatformException catch (e) {
  //     GetIt.instance.get<Logger>().e("唤起原生云闪付SDK失败: ${e.message}");
  //   }
  //
  //   return null;
  // }
  /*

   */

  @override
  Future<Map<String, dynamic>?> verifyPayment(Map<String, dynamic> payData) async{
    final String orderId = payData['data']['order_no']?.toString() ?? '';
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