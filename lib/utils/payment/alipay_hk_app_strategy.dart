import 'dart:async';

import 'package:flutter/services.dart';
import 'package:logger/logger.dart';
import 'package:tobias/tobias.dart';
//import 'package:wechat_kit/wechat_kit.dart';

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
  static const MethodChannel _unipayChannel = MethodChannel('UnipayChannel');
  @override
  Future<String?> jumpToPay(
      Map<String, dynamic> payData,
      ) async {
    _logger.d('AliPayHKAppStrategy jumpToPay payData: ${payData}');
    final orderString = payData['data']['token_id'];
    // final orderString = payData['url'];
    if (orderString == null) {
      return null;
    }
    final tobias = Tobias();
    if(!await tobias.isAliPayHKInstalled) {
      return STATUS_FAIL;
    }
    final result = await tobias.pay(
      orderString,
    );
    _logger.d('AliPayHKAppStrategy jumpToPay result: $result');
    /*final context = navigatorKey.currentContext;
    if(context == null || !context.mounted) return null;
    pushScreen(context, FPayOfficialWebView(url: orderString,));*/

    // try {
    //   _logger.d('开始通过 UnipayChannel 调用 Android 原生 SDK...');
    //
    //   // 4. 【核心跳转逻辑】调用你在 MainActivity 里写好的 "callNativeAlipay" 方法
    //   // 注意：这里传参的 key 要跟原生 call.argument<String>("orderString") 对应上
    //   final dynamic result = await _unipayChannel.invokeMethod('callNativeAlipay', {
    //     'orderString': orderString,
    //   });
    //
    //   _logger.d('Android 原生 SDK 返回的原始结果: $result');
    //
    //   // 5. 解析原生返回的结果
    //   // 支付宝原生返回的 result 是一个形如 "{resultStatus=9000, memo=..., result=...}" 的 Map 或 String
    //   if (result != null && result.toString().contains('resultStatus=9000')) {
    //     _logger.d('原生 SDK 唤起并支付成功（或处理中）');
    //     return STATUS_SUCCESS;
    //   } else {
    //     _logger.w('原生 SDK 返回非成功状态: $result');
    //     return STATUS_FAIL;
    //   }
    //
    // } catch (e) {
    //   _logger.e('调起 Android 原生 SDK 失败，发生异常: $e');
    //   return STATUS_FAIL;
    // }
    switch(result['resultStatus']) {
      case '6001':
        _logger.d('success');
        return STATUS_CANCEL;
      case '4000':
        _logger.d('fail');
        return STATUS_FAIL;
      default:
        return STATUS_SUCCESS;
    }
    return STATUS_SUCCESS;
  }
  // StreamSubscription? _subscription;
  //
  // @override
  // Future<String?> jumpToPay(
  //     Map<String, dynamic> payData,
  //     ) async {
  //
  //   final data = payData['data'];
  //   _logger.d('AliPayHKAppStrategy jumpToPay payData: ${data}');
  //   final installed = await WechatKitPlatform.instance.isInstalled();
  //
  //   if (!installed) {
  //     return STATUS_FAIL;
  //   }
  //
  //   final completer = Completer<String?>();
  //   _subscription = WechatKitPlatform.instance
  //       .respStream()
  //       .listen((WechatResp resp) {
  //
  //     if (resp is WechatPayResp) {
  //
  //       switch (resp.errorCode) {
  //
  //         case 0:
  //           completer.complete(STATUS_SUCCESS);
  //           break;
  //
  //         case -2:
  //           completer.complete(STATUS_CANCEL);
  //           break;
  //
  //         default:
  //           completer.complete(STATUS_FAIL);
  //           break;
  //       }
  //     }
  //   });
  //
  //   await WechatKitPlatform.instance.pay(
  //     appId: data['appid'],
  //     partnerId: data['partnerid'],
  //     prepayId: data['prepayid'],
  //     package: data['package'],
  //     nonceStr: data['noncestr'],
  //     timeStamp: data['timestamp'].toString(),
  //     sign: data['sign'],
  //   );
  //
  //   final result = await completer.future;
  //
  //   await _subscription?.cancel();
  //
  //   return result;
  // }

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