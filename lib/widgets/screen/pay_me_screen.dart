import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:webview_flutter/webview_flutter.dart';

final _logger = GetIt.instance.get<Logger>();
class PayMeScreen extends StatefulWidget {
  final String approvalUrl; // 后端返回的链接
  final String successUrl;
  final String cancelUrl;
  const PayMeScreen({super.key, required this.approvalUrl,
    this.successUrl= 'payme/order-success',
    this.cancelUrl = 'payme/order-failed'});

  @override
  State<PayMeScreen> createState() => _PayMeScreenState();
}

class _PayMeScreenState extends State<PayMeScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) async {
            String url = request.url;
            if (url.startsWith('hsbcpaymepay://')) {
              return NavigationDecision.prevent;
            }
            _logger.i(request.url);
            // 1. 拦截 Return URL (支付成功)
            if (request.url.contains(widget.successUrl)) {
              Navigator.pop(context, 'success');
              return NavigationDecision.prevent;
            }
            // 2. 拦截 Cancel URL (支付失败)
            if (request.url.contains(widget.cancelUrl)) {
              Uri uri = Uri.parse(request.url);
              _logger.i(uri.queryParameters);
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
    Navigator.pop(context, 'failed');
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: Scaffold(
      body: WebViewWidget(controller: _controller),
    ));
  }
}