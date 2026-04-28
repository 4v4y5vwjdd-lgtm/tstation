import 'dart:io' show Platform;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logger/logger.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../config/definition.dart';
import '../../screens/authentication/authentication_screen.dart';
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
    ..setUserAgent(getUA())
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (request) {
          // 拦截 returnUrl，不让 WebView 真正加载
          getIt.get<Logger>().d(request.url);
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
          'Referer': 'https://${AppConnectivity.appHost}',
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
  String? getUA() {
    if (kIsWeb) {

      return null;
    }

    // App 环境：此时可以安全使用 Platform
    if (Platform.isAndroid) {
      return 'Mozilla/5.0 (Linux; Android 13; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/116.0.0.0 Mobile Safari/537.36';
    } else if (Platform.isIOS) {
      return 'Mozilla/5.0 (iPhone; CPU iPhone OS 15_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.0 Mobile/15E148 Safari/604.1';
    }
    return null;
  }
}
