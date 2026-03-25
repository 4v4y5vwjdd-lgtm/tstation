import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../utils/payment/payment_context.dart';

class FPayCashierScreen extends StatefulWidget {
  final String payUrl;
  final String successUrl;

  const FPayCashierScreen({
    super.key,
    required this.payUrl,
    required this.successUrl,
  });

  @override
  State<FPayCashierScreen> createState() => _FPayCashierScreenState();
}

class _FPayCashierScreenState extends State<FPayCashierScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (request) {
          // 拦截 returnUrl，不让 WebView 真正加载
          if (request.url.startsWith(widget.successUrl)) {
            Navigator.of(context).pop(STATUS_SUSCCESS);
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ))
      ..loadRequest(
        Uri.parse(widget.payUrl),
        headers: {
          'Referer': 'https://${dotenv.env['APP_HOST']}',
        },
      );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvoked: (didPop) {
        if (!didPop) Navigator.of(context).pop(STATUS_CANCEL);
      },
      child: Scaffold(
        appBar: AppBar(
          title: const Text('安全支付'),
          leading: IconButton(
            icon: const Icon(Icons.close),
            onPressed: () => Navigator.of(context).pop(STATUS_CANCEL),
          ),
        ),
        body: WebViewWidget(controller: _controller),
      ),
    );
  }
}
