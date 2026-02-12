import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../l10n/l10n.dart';
import '../../main.dart';
import '../../services/api.dart';
import '../../utils/toast.dart';
import 'pay_me_screen.dart';

class PaymentMeScreen extends StatefulWidget {
  final String approvalUrl;
  final String webLink;
  final String orderId;
  final Future<bool> Function()? onCheckStatus;
  const PaymentMeScreen({super.key, required this.approvalUrl, required this.orderId, required this.webLink, this.onCheckStatus});

  @override
  State<PaymentMeScreen> createState() => _PayMeScreenState();
}

class _PayMeScreenState extends State<PaymentMeScreen> with WidgetsBindingObserver {
  bool _isChecking = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // 延迟一下直接唤起 PayMe App
    _launchPayMe();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // 监听 App 生命周期变化
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 当 App 从后台回到前台时 (resumed)
    if (state == AppLifecycleState.resumed && !_isChecking) {
      _verifyPaymentFromBackend();
    }
  }

  Future<void> _launchPayMe() async {
    final uri = Uri.parse(widget.approvalUrl);
    GetIt.instance.get<Logger>().i(uri);
    /*if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
    } else {
      if(!mounted)return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => PayMeScreen(approvalUrl: widget.webLink)));

    }*/
    try{
      if (await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      } else {
        if(!mounted)return;
        Navigator.of(context).pushReplacement(MaterialPageRoute(
            builder: (_) => PayMeScreen(approvalUrl: widget.webLink)));

      }
    }catch(e){
      debugPrint(e.toString());
      if(!mounted)return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => PayMeScreen(approvalUrl: widget.webLink)));
    }
  }

  Future<void> _verifyPaymentFromBackend() async {
    setState(() => _isChecking = true);

    // 调用你的后端 API 检查订单状态

    final checkFuture = widget.onCheckStatus ?? _userPaymentOnCheckStatus;
    bool isSuccess = await checkFuture();
    if (isSuccess ) {
      if(!mounted) return;
      Navigator.of(context).pop('success');
    } else {
      if(!mounted) return;
      AppToast.alert(L10n.of(context)!.paymentFailed);
      Navigator.of(context).pop('failed');
    }
  }
  Future<bool> _userPaymentOnCheckStatus()async{
    final res = await Api().post(
      path: '/api/user_payment/check-status',
      payload: {'order_id': widget.orderId},
    );
    return res?.success ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }
}