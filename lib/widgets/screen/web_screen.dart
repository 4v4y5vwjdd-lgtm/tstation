import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../screens/authentication/register_pwd_screen.dart';
import '../../services/api.dart';
import '../../utils/toast.dart';
import '../navigation.dart';

final _logger = GetIt.instance.get<Logger>();
class WebScreen extends StatefulWidget {
  final String approvalUrl; // 后端返回的链接
  const WebScreen({super.key, required this.approvalUrl});

  @override
  State<WebScreen> createState() => _PayPalPaymentScreenState();
}

class _PayPalPaymentScreenState extends State<WebScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadRequest(Uri.parse(widget.approvalUrl));
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
        onPopInvokedWithResult: (didPop, result) async{
        if(didPop) return;
        if (await _controller.canGoBack()) {
          // 如果可以返回上一页，则执行网页后退
          await _controller.goBack();
          } else {
          // 如果已经在网页首页，则退出当前 Flutter 页面回到 App
          if (context.mounted) {
          Navigator.of(context).pop();
          }
          }
        },
        child: SafeArea(
            child: Scaffold(
      body: WebViewWidget(controller: _controller),
    )));
  }
}