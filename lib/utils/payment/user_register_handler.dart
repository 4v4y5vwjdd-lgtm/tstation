// 示例：会员充值处理器
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../l10n/l10n.dart';
import '../../main.dart';
import '../../models/user.dart';
import '../../screens/authentication/register_pwd_screen.dart';
import '../../widgets/navigation.dart';
import '../toast.dart';
import 'payment_handler.dart';



class UserRegisterHandler implements PaymentHandler {
  final bool isRegister;
  UserRegisterHandler({this.isRegister = true});
  @override
  void onPaymentSuccess(Map<String, dynamic> payData) {
// 1. 保存 Token 自动登录
    String? token = payData['token'];
    if (token != null) {
      GetIt.instance.get<User>().login(token: token);
    }
    final context = navigatorKey.currentContext;
    if(context == null) return;
    // 2. 提示并跳转
    AppToast.success(L10n.of(context)!.paymentSuccessTip);
    if(isRegister){
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) => const RegisterPwdScreen()),
            (route) => false,
      );
    }else{
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (context) =>  const DealAppLayout(index: 4)),
            (route) => false,
      );
    }
  }

  @override
  void onPaymentCancel() {
    final context = navigatorKey.currentContext;
    if(context == null) return;
    AppToast.alert(L10n.of(context)!.paymentCancel);
  }

  @override
  void onPaymentError( String message){
    final context = navigatorKey.currentContext;
    if(context == null) return;
    AppToast.alert('${L10n.of(context)!.paymentFailed}: $message');
  }
}