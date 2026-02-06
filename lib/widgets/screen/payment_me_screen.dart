import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/api.dart';
import '../../utils/toast.dart';

class PaymentMeScreen extends StatefulWidget {
  final String approvalUrl;
  final String orderId;
  const PaymentMeScreen({super.key, required this.approvalUrl, required this.orderId});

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
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      AppToast.alert('无法唤起支付应用');
    }
  }

  Future<void> _verifyPaymentFromBackend() async {
    setState(() => _isChecking = true);

    // 调用你的后端 API 检查订单状态
    var checkRes = await Api().post(
      path: '/api/user_payment/check-status',
      payload: {'order_id': widget.orderId},
    );

    if (checkRes?.success ?? false ) {
      Navigator.of(context).pop('success');
    } else {

      AppToast.alert('支付已取消或尚未完成');
      Navigator.of(context).pop('failed');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('正在支付...')),
      body: Center(child: CircularProgressIndicator()),
    );
  }
}