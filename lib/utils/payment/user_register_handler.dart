// 示例：会员充值处理器
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../l10n/l10n.dart';
import '../../models/user.dart';
import '../../screens/authentication/register_pwd_screen.dart';
import '../toast.dart';
import 'payment_handler.dart';



class UserRegisterHandler implements PaymentHandler {
  @override
  void onPaymentSuccess(BuildContext context, Map<String, dynamic> payData) {
// 1. 保存 Token 自动登录
    String? token = payData['token'];
    if (token != null) {
      GetIt.instance.get<User>().login(token: token);
    }

    // 2. 提示并跳转
    AppToast.success(L10n.of(context)!.paymentSuccessTip);
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const RegisterPwdScreen()),
          (route) => false,
    );
  }

  @override
  void onPaymentCancel(BuildContext context) => AppToast.alert(L10n.of(context)!.paymentCancel);

  @override
  void onPaymentError(BuildContext context, String message) =>AppToast.alert('${L10n.of(context)!.paymentFailed}: $message');
}