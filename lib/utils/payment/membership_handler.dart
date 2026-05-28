import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

import '../../l10n/l10n.dart';
import '../../main.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../widgets/navigation.dart';
import '../toast.dart';
import 'payment_handler.dart';

class MembershipHandler extends PaymentHandler{
  @override
  void onPaymentCancel() {
    final context = navigatorKey.currentContext;
    if(context == null || !context.mounted)return;
    AppToast.alert(L10n.of(context)!.paymentCancel);
  }

  @override
  void onPaymentError(String message) {
   getIt.get<Logger>().e(message);
    final context = navigatorKey.currentContext;
    if(context == null || !context.mounted)return;
    AppToast.alert(L10n.of(context)!.paymentFailed);
  }

  @override
  void onPaymentSuccess(Map<String, dynamic> payData){
    final context = navigatorKey.currentContext;
    if ( context == null || !context.mounted) return;
    AppToast.success(L10n.of(context)!.paymentSuccess);
    Navigator.of(context).pushAndRemoveUntil( MaterialPageRoute(
      builder: (context) => const DealAppLayout(index: 4),
    ),
          (route) => false,);
    
  }
  
}