import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../l10n/l10n.dart';
import '../../main.dart';
import '../../models/user.dart';
import '../../widgets/navigation.dart';
import '../toast.dart';
import 'payment_handler.dart';

/// 會員升級支付成功：刷新用戶資料並清棧回到主頁「我的」分頁。
class MemberUpgradeHandler implements PaymentHandler {
  @override
  void onPaymentSuccess(Map<String, dynamic> payData) {
    final context = navigatorKey.currentContext;
    if (context == null) return;
    final user = GetIt.instance.get<User>();
    final t = payData['token'] as String?;
    if (t != null && t.isNotEmpty) {
      user.login(token: t);
    }
    AppToast.success(L10n.of(context)!.paymentSuccessTip);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final ctx = navigatorKey.currentContext;
      if (ctx == null) return;
      await user.fetchUserData(ctx);
      if (ctx.mounted) {
        Navigator.of(ctx).pushAndRemoveUntil(
          MaterialPageRoute<void>(
            builder: (context) => const DealAppLayout(index: 4),
          ),
              (route) => false,
        );
      }
    });
  }

  @override
  void onPaymentCancel() {
    final context = navigatorKey.currentContext;
    if (context == null) return;
    AppToast.alert(L10n.of(context)!.paymentCancel);
  }

  @override
  void onPaymentError(String message) {
    final context = navigatorKey.currentContext;
    if (context == null) return;
    AppToast.alert('${L10n.of(context)!.paymentFailed}: $message');
  }
}
