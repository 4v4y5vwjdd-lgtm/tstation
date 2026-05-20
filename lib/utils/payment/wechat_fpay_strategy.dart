import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logger/logger.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/definition.dart';
import '../../main.dart';
import '../../models/payment_method.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../services/api.dart';
import '../../widgets/screen/FPayOfficialWebView.dart';
import 'PaymentStrategy.dart';
import 'payment_context.dart';

class WechatFPayStrategy implements PaymentStrategy {
  final PaymentBusinessType businessType;

  WechatFPayStrategy(this.businessType);
  @override
  Future<Map<String, dynamic>?> createPayment(PaymentMethod method,
      Map<String, dynamic> registerData) async {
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
        requestPath = '/api/fpay-wx/membership';
        break;
    }
    if(requestPath == null) return null;
    final response = await Api().post(
        path: requestPath, payload: registerData);
    if (response?.success ?? false) {
      final data = response!.data!;
      getIt.get<Logger>().d('createPayment ${jsonEncode(data)}');
      return data;
    } else {
      getIt.get<Logger>().e('createPayment failed');
      return null;
    }
  }
/*
* {"res":{"authMchtId":"344100054110001","returnCode":"P000","amount":0.03,"returnMsg":"payment processing","transType":"WXPAY_H5","orderId":"260429100610311","mchtId":"344100054110001","currency":"HKD","payUrl":"https://wx.tenpay.com/cgi-bin/mmpayweb-bin/checkmweb?prepay_id=wx290838561363256229bee6d9aea7bb0000&ct=1777423136&sign=BgAAPKHTo49eCkXa7CW-7WERzQkrPBdco_ju_4UTJvVcGSI&package=1939585563","version":"V1.0.0","reqId":"JBJ2026042908385394"}}
*
* [2026-04-29 08:38:53] local.INFO: array (
  'sign_string' => '/gateway/qr/unifiedOrdering?reqId=JBJ2026042908385394&version=V1.0.0&authMchtId=344100054110001&{"amount":"0.03","business_type":"5","currency":"HKD","mchtId":"344100054110001","mchtIp":"113.70.223.177","notifyUrl":"https://app.deal5deal.com/fpay/deal-webhook","other_business_type":"D2604FNVYYQ","paymentInstitution":"HK","referUrl":"https://app.deal5deal.com","returnUrl":"jbjhk://payment/success","subAppid":"wxb87f5b9ce9a9d1ef","transType":"WXPAY_H5"}',
)
* */
  @override
  Future<String?> jumpToPay(
      Map<String, dynamic> payData) async {
    final context = navigatorKey.currentContext;
    if(context == null) return null;
    final url = payData['res']['payUrl'];
    final redirectUrl = dotenv.env['ENV'] == 'development' ? Uri.encodeComponent('https://apphk.tstation.hk/payment/result?status=success') : Uri.encodeComponent('https://${AppConnectivity.appHost}/payment/result?status=success');
    final finalUrl = '$url&redirect_url=$redirectUrl';
    if (url == null) return null;
    final res = await Navigator.of(context).push<String?>(
      MaterialPageRoute(
        builder: (context) =>
            FPayOfficialWebView(url: finalUrl,),
      ),
    );
    return res;
    /*launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    return STATUS_SUSCCESS;*/
  }

  @override
  Future<Map<String, dynamic>?> verifyPayment(
      Map<String, dynamic> payData) async {
    final String orderId = payData['order_id']?.toString() ?? '';
    if (orderId.isEmpty) return null;

    // 将你的 Timer 逻辑转为 Future 包装，配合 await 使用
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

        if (checkRes != null) {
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