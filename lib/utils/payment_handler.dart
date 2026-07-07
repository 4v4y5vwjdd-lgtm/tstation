import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../l10n/l10n.dart';
import '../models/mystery_order.dart';
import '../models/order.dart';
import '../models/partner.dart';
import '../models/payment_method.dart';
import '../services/api.dart';
import '../services/unipay_api.dart';
import '../widgets/screen/pay_me_screen.dart';
import '../widgets/screen/payment_me_screen.dart';
import '../widgets/screen/paypal_payment_screen.dart';
import 'toast.dart';
final _logger = GetIt.instance.get<Logger>();
class PaymentHandler{
  static void handleDealOrder(BuildContext rootContext, {required Order order,
    required Partner parent,
    required Future<void> Function() onSuccess,
    required PaymentMethod payment})async{
    final Map<String, dynamic> registerData = {
      'price': order.price,
      'doer_id': parent.id,
      'deal_id': order.id,
      'user_id': order.owner!.id
    };
    final navigator = Navigator.of(rootContext, rootNavigator: true);
    try{
      showDialog(
        context: rootContext,
        useRootNavigator: true,
        barrierDismissible: false,
        builder: (_) => PopScope(
          canPop: false,
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: Colors.white),
                  const SizedBox(height: 15),
                  Text(
                    L10n.of(rootContext)!.jumpPaymentPage,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.none, // 2. 或者强行指定没有装饰
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // 请求后端 PayPalController@createPayment
      final response = await Api().post(path: '/api/${payment.missionPath}', payload: registerData);

      if (response?.success ?? false) {
        final data = response!.data!;
        final String? approvalUrl = data['approval_url'];
        final String? orderId = data['order_id'];
        _logger.d('url: $approvalUrl');
        if (approvalUrl != null) {
          if (!rootContext.mounted) {
            _logger.e('context is NULL ');
            return;
          }

          if(rootContext.mounted)rootContext.loaderOverlay.hide();
          final res = await navigator.push(
            MaterialPageRoute(
              builder: (context) => PayPalPaymentScreen(approvalUrl: approvalUrl, successUrl: '/api/paypal/success-order',
                cancelUrl: '/api/paypal/cancel-order',),
            ),
          );
          // 支付成功, 去后端查询是否成功,防止网络问题.
          if(res == 'success'){
            if(rootContext.mounted)_verifyPaymentStatus(rootContext, orderId!, onSuccess);
          }else if(res == 'cancel'){
            if(rootContext.mounted)AppToast.alert(L10n.of(rootContext)!.paymentCancel);
          }
        }
      } else {
        _logger.e('后端创建订单失败: ${response?.message}');
        if(rootContext.mounted)_showSnackBar(rootContext, L10n.of(rootContext)!.createOrderError);
      }
    }catch(e){
      _logger.e(e.toString());
    }finally{
      // if(rootContext.mounted)Navigator.of(rootContext, rootNavigator: true).pop();
      if(navigator.canPop()){
        navigator.pop();
      }
    }
  }


  static void handleDealOrder6(BuildContext rootContext, {required Order order,
    required Partner parent,
    required Future<void> Function() onSuccess,
    required PaymentMethod payment})async{
    final Map<String, dynamic> registerData = {
      'price': order.price,
      'doer_id': parent.id,
      'deal_id': order.id,
      'user_id': order.owner!.id
    };
    final navigator = Navigator.of(rootContext, rootNavigator: true);
    try{
      showDialog(
        context: rootContext,
        useRootNavigator: true,
        barrierDismissible: false,
        builder: (_) => PopScope(
          canPop: false,
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: Colors.white),
                  const SizedBox(height: 15),
                  Text(
                    L10n.of(rootContext)!.jumpPaymentPage,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.none, // 2. 或者强行指定没有装饰
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

      // 请求后端 PayPalController@createPayment
      final response = await Api().post(path: '/api/${payment.missionPath}', payload: registerData);

      if (response?.success ?? false) {
        final data = response!.data!;
        final String? approvalUrl = data['webLink'];
        final String? orderId = data['order_id'];
        final String? appLink = data['appLink'];
        _logger.d('url: $approvalUrl');
        if (approvalUrl != null) {
          if (!rootContext.mounted) {
            _logger.e('context is NULL ');
            return;
          }

          if(rootContext.mounted)rootContext.loaderOverlay.hide();
          final res = await navigator.push(
            MaterialPageRoute(
              builder: (context) => PaymentMeScreen(approvalUrl: appLink!, webLink: approvalUrl,orderId: orderId!,onCheckStatus: ()async{
                var checkRes = await Api().post(
                  path: '/api/deal_payment/check-status',
                  payload: {'order_id': orderId},
                );
                return checkRes?.success ?? false;
              },),
            ),
          );
          // 支付成功, 去后端查询是否成功,防止网络问题.
          if(res == 'success'){
            if(rootContext.mounted)_verifyPaymentStatus(rootContext, orderId!, onSuccess);
          }else if(res == 'failed'){
            if(rootContext.mounted)AppToast.alert(L10n.of(rootContext)!.paymentFailed);
          }
        }
      } else {
        _logger.e('后端创建订单失败: ${response?.message}');
        if(rootContext.mounted)_showSnackBar(rootContext, L10n.of(rootContext)!.createOrderError);
      }
    }catch(e){
      _logger.e(e.toString());
    }finally{
      // if(rootContext.mounted)Navigator.of(rootContext, rootNavigator: true).pop();
      if(navigator.canPop()){
        navigator.pop();
      }
    }
  }

  // static void handleDealOrder1(BuildContext rootContext, {required Order order,
  //   required Partner parent,
  //   required Future<void> Function() onSuccess,
  //   required PaymentMethod payment})async{
  //   final Map<String, dynamic> registerData = {
  //     'price': order.price,
  //     'doer_id': parent.id,
  //     'deal_id': order.id,
  //     'user_id': order.owner!.id
  //   };
  //   final navigator = Navigator.of(rootContext, rootNavigator: true);
  //   try{
  //     showDialog(
  //       context: rootContext,
  //       useRootNavigator: true,
  //       barrierDismissible: false,
  //       builder: (_) => PopScope(
  //         canPop: false,
  //         child: Center(
  //           child: Material(
  //             color: Colors.transparent,
  //             child: Column(
  //               mainAxisSize: MainAxisSize.min,
  //               children: [
  //                 const CircularProgressIndicator(color: Colors.white),
  //                 const SizedBox(height: 15),
  //                 Text(
  //                   L10n.of(rootContext)!.jumpPaymentPage,
  //                   style: const TextStyle(
  //                     color: Colors.white,
  //                     fontSize: 16,
  //                     fontWeight: FontWeight.bold,
  //                     decoration: TextDecoration.none, // 2. 或者强行指定没有装饰
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ),
  //       ),
  //     );

  //     Map<String, dynamic>? res = await UnipayApi.createPayData(
  //         paymentURL: payment.missionPath.toString(),
  //         payload: registerData
  //     );
  //     /*String? data = '{"miniuser":"2019010762862511","msgType":"trade.appPreOrder","package":"Sign=ALI",'
  //                       '"minipath":"pages\/appPay\/index\/index",'
  //   '"sign":"YhlnKvfuveDwdmQfEVeCYEabZlvbTTGDINMGcfUSVdhWmggCxcNWUWPINXYpbWUS","prepayid":"ori=3BP820241126145052",'
  //                           '"noncestr":"qbVMfsQylObZGbTDwjUzmxjrSEzcOSci","timestamp":"20241126145054"}';*/
  //     _logger.d(res);
  //     String? data = res?['payData'];
  //     if(data != null) {
  //       // 2. 拿到响应后，第一时间关闭转圈（要在跳转之前关闭）
  //       if(rootContext.mounted)rootContext.loaderOverlay.hide();
  //       print(data);

  //       const _channel = MethodChannel('UnipayChannel');
  //       await _channel.invokeMethod("payAliPayMiniPro", {"data": data});
  //       String paymentId = res!['payment_id'];
  //       if(rootContext.mounted)_verifyPaymentStatus(rootContext, paymentId, onSuccess);
  //     }
  //   }catch(e){
  //     _logger.e(e.toString());
  //   }finally{
  //     // if(rootContext.mounted)Navigator.of(rootContext, rootNavigator: true).pop();
  //     if(navigator.canPop()){
  //       navigator.pop();
  //     }
  //   }
  // }


  // 辅助方法：显示提示
  static void _showSnackBar(BuildContext context ,String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  static void _verifyPaymentStatus(BuildContext context, String orderId, Future<void> Function() onSuccess) {
    context.loaderOverlay.show(
      widgetBuilder: (progress) =>  Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 15),
            Text(L10n.of(context)!.syncingPayment, style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );

    int timerCount = 0;
    Timer.periodic(const Duration(seconds: 3), (timer) async {
      timerCount++;

      // 如果轮询超过 1 分钟 (20次)，停止
      if (timerCount > 20) {
        timer.cancel();
        if(context.mounted){
          context.loaderOverlay.hide();
          AppToast.alert(L10n.of(context)!.paymentProcessed);
        }
        return;
      }

      try {
        // 请求后端 check-status 接口
        var checkRes = await Api().post(
          path: '/api/deal_payment/check-status',
          payload: {'order_id': orderId},
        );

        if (checkRes?.success ?? false) {
          timer.cancel();
          if(context.mounted)context.loaderOverlay.hide();else{GetIt.instance.get<Logger>().i('context is null');}
          await onSuccess();
        }else{
          // if(context.mounted)AppToast.alert(L10n.of(context)!.paymentFailed);
          _logger.e(checkRes?.message);
        }
      } catch (e) {
        _logger.e('轮询出错: $e');
      }
    });
  }

  static void handleMysteryOrder(BuildContext context, {required MysteryOrder order,
    required Future<void> Function() onSuccess,
    required PaymentMethod payment})async{
    final Map<String, dynamic> registerData = {
      'price': order.price,
      'applicant_id': order.owner!.id, // 收钱
      'mystery_id': order.id,
      'user_id': order.applicantId, // 付钱
    };
    try{
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => PopScope(
          canPop: false,
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: Colors.white),
                  const SizedBox(height: 15),
                  Text(
                    L10n.of(context)!.jumpPaymentPage,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.none, // 2. 或者强行指定没有装饰
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      // 请求后端 PayPalController@createPayment
      final response = await Api().post(path: '/api/${payment.mysteryPath}', payload: registerData);

      if (response?.success ?? false) {
        final data = response!.data!;
        final String? approvalUrl = data['approval_url'];
        final String? orderId = data['order_id'];
        _logger.d('url: $approvalUrl');
        if (approvalUrl != null) {
          if (!context.mounted) {
            _logger.e('context is NULL ');
            return;
          }
          if(context.mounted)context.loaderOverlay.hide();
          final res = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => PayPalPaymentScreen(approvalUrl: approvalUrl, successUrl: '/api/paypal/success-mystery',
                cancelUrl: '/api/paypal/cancel-mystery',),
            ),
          );
          // 支付成功, 去后端查询是否成功,防止网络问题.
          if(res == 'success'){
            if(context.mounted)_verifyMysteryPaymentStatus(context, orderId!, onSuccess);
          }else if(res == 'cancel'){
            if(context.mounted)AppToast.alert(L10n.of(context)!.paymentCancel);
          }
        }
      } else {
        _logger.e('后端创建订单失败: ${response?.message}');
        if(context.mounted)_showSnackBar(context, L10n.of(context)!.createOrderError);
      }
    }catch(e){
      _logger.e(e.toString());
    }finally{
      if(context.mounted)Navigator.of(context, rootNavigator: true).pop();
    }
  }
  static void handleMysteryOrder6(BuildContext context, {required MysteryOrder order,
    required Future<void> Function() onSuccess,
    required PaymentMethod payment})async{
    final Map<String, dynamic> registerData = {
      'price': order.price,
      'applicant_id': order.owner!.id, // 收钱
      'mystery_id': order.id,
      'user_id': order.applicantId, // 付钱
    };
    try{
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => PopScope(
          canPop: false,
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: Colors.white),
                  const SizedBox(height: 15),
                  Text(
                    L10n.of(context)!.jumpPaymentPage,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.none, // 2. 或者强行指定没有装饰
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      // 请求后端 PayPalController@createPayment
      final response = await Api().post(path: '/api/${payment.mysteryPath}', payload: registerData);

      if (response?.success ?? false) {
        final data = response!.data!;
        final String? approvalUrl = data['webLink'];
        final String? orderId = data['order_id'];
        final String? appLink = data['appLink'];
        _logger.d('url: $approvalUrl');
        if (approvalUrl != null) {
          if (!context.mounted) {
            _logger.e('context is NULL ');
            return;
          }
          if(context.mounted)context.loaderOverlay.hide();
          final res = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) =>  PaymentMeScreen(approvalUrl: appLink!, webLink: approvalUrl,orderId: orderId!,
                onCheckStatus: ()async{
                  var checkRes = await Api().post(
                    path: '/api/mystery_payment/check-status',
                    payload: {'order_id': orderId},
                  );
                  return checkRes?.success ?? false;
                },),
            ),
          );
          // 支付成功, 去后端查询是否成功,防止网络问题.
          if(res == 'success'){
            if(context.mounted)_verifyMysteryPaymentStatus(context, orderId!, onSuccess);
          }else if(res == 'failed'){
            if(context.mounted)AppToast.alert(L10n.of(context)!.paymentFailed);
          }
        }
      } else {
        _logger.e('创建订单失败: ${response?.message}');
        if(context.mounted)_showSnackBar(context, L10n.of(context)!.createOrderError);
      }
    }catch(e){
      _logger.e(e.toString());
    }finally{
      if(context.mounted)Navigator.of(context, rootNavigator: true).pop();
    }
  }

  // static void handleMysteryOrder1(BuildContext context, {required MysteryOrder order,
  //   required Future<void> Function() onSuccess,
  //   required PaymentMethod payment})async{
  //   final Map<String, dynamic> registerData = {
  //     'price': order.price,
  //     'applicant_id': order.owner!.id, // 收钱
  //     'mystery_id': order.id,
  //     'user_id': order.applicantId, // 付钱
  //   };
  //   try{
  //     showDialog(
  //       context: context,
  //       barrierDismissible: false,
  //       builder: (_) => PopScope(
  //         canPop: false,
  //         child: Center(
  //           child: Material(
  //             color: Colors.transparent,
  //             child: Column(
  //               mainAxisSize: MainAxisSize.min,
  //               children: [
  //                 const CircularProgressIndicator(color: Colors.white),
  //                 const SizedBox(height: 15),
  //                 Text(
  //                   L10n.of(context)!.jumpPaymentPage,
  //                   style: const TextStyle(
  //                     color: Colors.white,
  //                     fontSize: 16,
  //                     fontWeight: FontWeight.bold,
  //                     decoration: TextDecoration.none, // 2. 或者强行指定没有装饰
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ),
  //       ),
  //     );
  //     Map<String, dynamic>? res = await UnipayApi.createPayData(
  //         paymentURL: payment.mysteryPath.toString(),
  //         payload: registerData
  //     );
  //     /*String? data = '{"miniuser":"2019010762862511","msgType":"trade.appPreOrder","package":"Sign=ALI",'
  //                       '"minipath":"pages\/appPay\/index\/index",'
  //   '"sign":"YhlnKvfuveDwdmQfEVeCYEabZlvbTTGDINMGcfUSVdhWmggCxcNWUWPINXYpbWUS","prepayid":"ori=3BP820241126145052",'
  //                           '"noncestr":"qbVMfsQylObZGbTDwjUzmxjrSEzcOSci","timestamp":"20241126145054"}';*/
  //     _logger.d(res);
  //     String? data = res?['payData'];
  //     if(data != null) {
  //       // 2. 拿到响应后，第一时间关闭转圈（要在跳转之前关闭）
  //       if(context.mounted)context.loaderOverlay.hide();
  //       print(data);

  //       const _channel = MethodChannel('UnipayChannel');
  //       await _channel.invokeMethod("payAliPayMiniPro", {"data": data});
  //       String paymentId = res!['payment_id'];
  //       if(context.mounted)_verifyMysteryPaymentStatus(context, paymentId, onSuccess);
  //     }
  //   }catch(e){
  //     _logger.e(e.toString());
  //   }finally{
  //     if(context.mounted)Navigator.of(context, rootNavigator: true).pop();
  //   }
  // }

  static void _verifyMysteryPaymentStatus(BuildContext context, String orderId, Future<void> Function() onSuccess) {
    context.loaderOverlay.show(
      widgetBuilder: (progress) =>  Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 15),
            Text(L10n.of(context)!.syncingPayment, style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );

    int timerCount = 0;
    Timer.periodic(const Duration(seconds: 3), (timer) async {
      timerCount++;

      // 如果轮询超过 1 分钟 (20次)，停止
      if (timerCount > 20) {
        timer.cancel();
        if(context.mounted){
          context.loaderOverlay.hide();
          AppToast.alert(L10n.of(context)!.paymentProcessed);
        }else{
          _logger.d('context is NULL');
        }
        return;
      }

      try {
        // 请求后端 check-status 接口
        var checkRes = await Api().post(
          path: '/api/mystery_payment/check-status',
          payload: {'order_id': orderId},
        );

        if (checkRes?.success ?? false) {
          timer.cancel();
          if(context.mounted)context.loaderOverlay.hide();
          await onSuccess();
        }else{
          // if(context.mounted)AppToast.alert(L10n.of(context)!.paymentFailed);
          _logger.e(checkRes?.message);
        }
      } catch (e) {
        _logger.e('轮询出错: $e');
      }
    });
  }
}