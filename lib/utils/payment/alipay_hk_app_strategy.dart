import 'dart:async';
import 'dart:convert';

import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:tobias/tobias.dart';

import '../../models/payment_method.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../services/api.dart';
import 'PaymentStrategy.dart';
import 'payment_context.dart';


final _logger = getIt.get<Logger>();
class AliPayHKAppStrategy implements PaymentStrategy {
  final PaymentBusinessType businessType;

  AliPayHKAppStrategy(this.businessType);

  @override
  Future<Map<String, dynamic>?> createPayment(
      PaymentMethod method,
      Map<String, dynamic> registerData,
      ) async {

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
        break;

      case PaymentBusinessType.membership:
        requestPath = 'api/secure-alipay/membership';
        break;
    }

    if (requestPath == null) return null;

    final response = await Api().post(
      path: requestPath,
      payload: registerData,
    );

    if (response?.success ?? false) {
      return response!.data;
    }

    return null;
  }
  // @override
  // Future<String?> jumpToPay(
  //     Map<String, dynamic> payData,
  //     ) async {
  //   _logger.d('AliPayHKAppStrategy jumpToPay payData: ${payData}');
  //   final orderString = payData['data']['token_id'];
  //   // final orderString = payData['url'];
  //   if (orderString == null) {
  //     return null;
  //   }
  //   final tobias = Tobias();
  //   if(!await tobias.isAliPayHKInstalled) {
  //     return STATUS_FAIL;
  //   }
  //   final result = await tobias.pay(
  //     orderString,
  //     universalLink: dotenv.env['UNIVERSAL_LINK']
  //   );
  //   debugPrint('AliPayHKAppStrategy jumpToPay payData: $payData', wrapWidth: 1024);
  //   switch(result['resultStatus']) {
  //     case '6001':
  //       _logger.d('success');
  //       return STATUS_CANCEL;
  //     case '4000':
  //       _logger.d('fail');
  //       return STATUS_FAIL;
  //     default:
  //       return STATUS_SUCCESS;
  //   }
  //   return STATUS_SUCCESS;
  // }
  static const MethodChannel _sicpayChannel = MethodChannel('com.sicpay.plugin/pay');
  @override
  Future<String?> jumpToPay(Map<String, dynamic> payData) async {
    GetIt.instance.get<Logger>().d(payData);

    // 从你传入的返回数据结构中提取 "data" 节点
    final Map<String, dynamic>? orderData = payData['data'];
    if (orderData == null) return null;

    try {
      // 2. 根据官方接口规范组装传递给原生 SDK 的 JSONObject 参数
      final Map<String, dynamic> sdkParams = {
        'busi_code': 'PRE_PAY', // 预下单支付固定传 PRE_PAY
        'merchant_no': orderData['agencyId']?.toString() ?? '', // 对应商户号 agencyId
        'terminal_no': orderData['terminal_no']?.toString() ?? '', // 终端号
        'token_id': orderData['token_id']?.toString() ?? '', // 支付授权码
        'access_type': '2', // SDK端必传，固定为2
        'bank_code': 'APPALIPAY', // 直连云闪付/银联组件，跳过收银台直接唤起
      };
      GetIt.instance.get<Logger>().d(sdkParams);
      // 3. 异步调用 Android 原生通道，并传入标题
      final String? nativeResultString = await _sicpayChannel.invokeMethod('startPay', {
        'orderData': sdkParams,
        'title': '银联安全支付',
      });

      if (nativeResultString != null) {
        final Map<String, dynamic> resultJson = jsonDecode(nativeResultString);
        String respCode = resultJson['resp_code']?.toString() ?? '';

        // 4. 返回支付状态：由于中消金同步返回 "00" 代表成功，在此处映射
        if (respCode == "00") {
          return "success";
        } else if (respCode == "03") {
          return "processing"; // 支付结果处理中
        }
      }
    } on PlatformException catch (e) {
      GetIt.instance.get<Logger>().e("唤起原生云闪付SDK失败: ${e.message}");
    }

    return null;
  }

  @override
  Future<Map<String, dynamic>?> verifyPayment(
      Map<String, dynamic> payData,
      ) async {

    final orderId = payData['order_id']?.toString();

    if (orderId == null || orderId.isEmpty) {
      return null;
    }

    final completer = Completer<Map<String, dynamic>?>();

    int count = 0;

    Timer.periodic(const Duration(seconds: 3), (timer) async {
      count++;

      if (count > 100) {
        timer.cancel();
        completer.complete(null);
        return;
      }

      final result = await _checkStatus(orderId);

      if (result != null) {
        timer.cancel();
        completer.complete(result);
      }
    });

    return completer.future;
  }

  Future<Map<String, dynamic>?> _checkStatus(String orderId) async {
    String checkPath;

    switch (businessType) {
      case PaymentBusinessType.mystery:
        checkPath = '/api/mystery_payment/check-status';
        break;

      case PaymentBusinessType.register:
      case PaymentBusinessType.membershipUpgrade:
        checkPath = '/api/user_payment/check-status';
        break;

      case PaymentBusinessType.mission:
        checkPath = '/api/deal_payment/check-status';
        break;

      case PaymentBusinessType.membership:
        checkPath = '/api/membership_order/check-status';
        break;
    }

    final res = await Api().post(
      path: checkPath,
      payload: {
        'order_id': orderId,
      },
    );

    if (res?.success ?? false) {
      return res!.data;
    }

    return null;
  }
}