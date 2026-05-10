import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../l10n/l10n.dart';
import '../../main.dart';
import '../../models/mystery_order.dart';
import '../../models/order.dart';
import '../../models/partner.dart';
import '../../models/payment_method.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../screens/user_profile/deal_record/application_selection/application_selection_screen.dart';
import '../../screens/user_profile/deal_record/do_mystery_screen.dart';
import '../../screens/user_profile/deal_record/post_deal_records_screen.dart';
import '../../screens/user_profile/deal_record/waiting_deal_screen.dart';
import '../toast.dart';
import 'payment_handler.dart';

class MysteryHandler implements PaymentHandler{
  final _logger = getIt.get<Logger>();
  @override
  void onPaymentCancel() {
    final context = navigatorKey.currentContext;
    if(context == null || !context.mounted)return;
    AppToast.alert(L10n.of(context)!.paymentCancel);
  }

  @override
  void onPaymentError(String message) {
    _logger.e(message);
    final context = navigatorKey.currentContext;
    if(context == null || !context.mounted)return;
    AppToast.alert(L10n.of(context)!.paymentFailed);
  }

  @override
  void onPaymentSuccess(Map<String, dynamic> payData) async{
    _goToDoMysteryPendingAfterPayment();
  }
  /// 支付成功去「待确认」Tab：仅 pushReplacement 会留下底下的 DoMysteryScreen（仍为待支付 Tab），返回会回到待支付。
  Future<void> _goToDoMysteryPendingAfterPayment() async {
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    final navigator = Navigator.of(context);
    navigator.pop();
    navigator.pushReplacement(
      MaterialPageRoute(
        builder: (_) => const DoMysteryScreen(tabIndex: 2),
      ),
    );
  }
}