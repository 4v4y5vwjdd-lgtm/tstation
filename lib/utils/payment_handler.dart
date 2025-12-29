import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../l10n/l10n.dart';
import '../models/mystery_order.dart';
import '../models/order.dart';
import '../services/api.dart';
import '../widgets/screen/paypal_payment_screen.dart';
import 'toast.dart';
final _logger = GetIt.instance.get<Logger>();
class PaymentHandler{
  static void handleDealOrder(BuildContext context, {required Order order, required Future<void> Function() onSuccess})async{
    final Map<String, dynamic> registerData = {
      'price': order.price,
      'doer_id': order.finalApplicant!.id,
      'deal_id': order.id,
      'user_id': order.owner!.id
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
      final response = await Api().post(path: '/api/paypal/create-order', payload: registerData);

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
          final res = await Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => PayPalPaymentScreen(approvalUrl: approvalUrl, successUrl: '/api/paypal/success-order',
              cancelUrl: '/api/paypal/cancel-order',),
            ),
          );
          // 支付成功, 去后端查询是否成功,防止网络问题.
          if(res == 'success'){
            if(context.mounted)_verifyPaymentStatus(context, orderId!, onSuccess);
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

          await onSuccess();

          if(context.mounted)context.loaderOverlay.hide();
        }else{
          if(context.mounted)AppToast.alert(L10n.of(context)!.paymentFailed);
          _logger.e(checkRes?.message);
        }
      } catch (e) {
        _logger.e('轮询出错: $e');
      }finally{
        if(context.mounted)context.loaderOverlay.hide();
      }
    });
  }

  static void handleMysteryOrder(BuildContext context, {required MysteryOrder order, required Future<void> Function() onSuccess})async{
    final Map<String, dynamic> registerData = {
      'price': order.price,
      'doer_id': order.applicantId,
      'mystery_id': order.id,
      'user_id': order.owner!.id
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
      final response = await Api().post(path: '/api/paypal/create-mystery', payload: registerData);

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
          if(context.mounted)AppToast.alert(L10n.of(context)!.paymentFailed);
          _logger.e(checkRes?.message);
        }
      } catch (e) {
        _logger.e('轮询出错: $e');
      }finally{
        if(context.mounted)context.loaderOverlay.hide();
      }
    });
  }
}