import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';

class PayMeQrPage extends StatelessWidget {
  final String approvalUrl;
  final String orderId;

  const PayMeQrPage({
    super.key,
    required this.approvalUrl,
    required this.orderId,
  });

  /*@override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (kIsWeb) {
      html.window.onBeforeUnload.listen((event) {
        event.preventDefault();
        event.returnValue = '';
      });
    }
  }*/


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PayMe 扫码支付'),
        leading: BackButton(
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            QrImageView(
              data: approvalUrl,
              size: 240,
            ),
            const SizedBox(height: 16),
            const Text('请使用 PayMe 扫码完成支付'),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () {
                _verifyPaymentStatus(context, orderId);
              },
              child: const Text('我已支付'),
            ),
          ],
        ),
      ),
    );
  }

  void _verifyPaymentStatus(BuildContext context, String orderId) {
    // TODO: 轮询 / 查询订单状态
  }

}
