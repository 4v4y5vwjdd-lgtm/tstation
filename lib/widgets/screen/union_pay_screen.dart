import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../utils/payment/payment_context.dart';
import '../../utils/toast.dart';

final _logger = GetIt.instance.get<Logger>();
class UnionPayScreen extends StatefulWidget {
  final String approvalUrl; // 后端返回的链接
  final String successUrl;
  final String cancelUrl;
  const UnionPayScreen({super.key, required this.approvalUrl,
    this.successUrl= '/paypal/success',
    this.cancelUrl = '/paypal/cancel'});

  @override
  State<UnionPayScreen> createState() => _PayPalPaymentScreenState();
}

class _PayPalPaymentScreenState extends State<UnionPayScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setUserAgent(getUA())
      // ..setUserAgent('Mozilla/5.0 (Linux; Android 13; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/116.0.0.0 Mobile Safari/537.36')
      // ..setUserAgent('Mozilla/5.0 (iPhone; CPU iPhone OS 15_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.0 Mobile/15E148 Safari/604.1')

      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) async {
            // 1. 拦截 Return URL (支付成功)
            // getIt.get<Logger>().i(request.url);
            final url = request.url;
            if (request.url.contains(widget.successUrl)) {
              Navigator.of(context).pop(STATUS_SUSCCESS);
              return NavigationDecision.prevent;
            }
            // upwrp://uppayservice/?style=token&paydata=dG49NDkwNzA1OTE3MjE3MjU0NTA2MzIzLHJlc3VsdFVSTD1leGl0LHNjaGVtZT0scGFja2FnZU5hbWU9LHVzZXRlc3Rtb2RlPXRydWU%3D
            // uri: uppaywallet://uppay?paydata=2b05bc751cfe43b043cc9fcd8423ad217b891acb55214861d0cfb752e0adb31496f9919f45abb039f7c2ea977f09906ca472e73a4e11a7a5&s=28031166301600201664
            if (url.startsWith('uppaywallet://') || url.startsWith('upwrp://')) {
              final Uri uri = Uri.parse(url);
              if (await canLaunchUrl(uri)) {
                await launchUrl(
                  uri,
                  mode: LaunchMode.externalApplication,
                );
              } else {
                AppToast.alert('未安装云闪付');
                _logger.i('未安装云闪付');
              }
              return NavigationDecision.prevent;
            }
            if (request.url.contains(widget.cancelUrl)) {
              _handleCancel(context, request.url);
              return NavigationDecision.prevent;
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.approvalUrl));
  }

  // 处理支付取消
  Future<void> _handleCancel(BuildContext context, String url) async {
    Navigator.of(context).pop(STATUS_CANCEL);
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

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: Scaffold(
      body: WebViewWidget(controller: _controller),
    ));
  }
}