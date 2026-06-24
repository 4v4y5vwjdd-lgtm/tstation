import 'dart:async';

import 'package:flutter/services.dart';
import 'package:logger/logger.dart';
import 'package:tobias/tobias.dart';
import 'package:wechat_kit/wechat_kit.dart';

import '../../models/payment_method.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../services/api.dart';
import 'PaymentStrategy.dart';
import 'payment_context.dart';


final _logger = getIt.get<Logger>();
class WechatAppStrategy implements PaymentStrategy {
  final PaymentBusinessType businessType;

  WechatAppStrategy(this.businessType);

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
        requestPath = 'api/secure-wechat/membership';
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
  StreamSubscription? _subscription;

  @override
  Future<String?> jumpToPay(
      Map<String, dynamic> payData,
      ) async {

    final data = payData['data'];
    _logger.d('AliPayHKAppStrategy jumpToPay payData: ${data}');
    final installed = await WechatKitPlatform.instance.isInstalled();

    if (!installed) {
      return STATUS_FAIL;
    }

    final completer = Completer<String?>();
    _subscription = WechatKitPlatform.instance
        .respStream()
        .listen((WechatResp resp) {

      if (resp is WechatPayResp) {
        switch (resp.errorCode) {
          case 0:
            completer.complete(STATUS_SUCCESS);
            break;

          case -2:
            completer.complete(STATUS_CANCEL);
            break;

          default:
            completer.complete(STATUS_FAIL);
            break;
        }
      }
    });

    await WechatKitPlatform.instance.pay(
      appId: data['appid'],
      partnerId: data['partnerid'],
      prepayId: data['prepayid'],
      package: data['package'],
      nonceStr: data['noncestr'],
      timeStamp: data['timestamp'].toString(),
      sign: data['sign'],
    );

    final result = await completer.future;

    await _subscription?.cancel();

    return result;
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