import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../screens/authentication/authentication_screen.dart';

class FPayOfficialWebView extends StatefulWidget {
  final String htmlContent; // 后端返回的 <form>...<script>submit()</script>

  const FPayOfficialWebView({Key? key, required this.htmlContent})
      : super(key: key);

  @override
  State<FPayOfficialWebView> createState() => _FPayOfficialWebViewState();
}

class _FPayOfficialWebViewState extends State<FPayOfficialWebView> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();

    // 1. 初始化控制器
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted) // 必须开启 JS 以便自动提交表单
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) async {
            final url = request.url;
            getIt.get<Logger>().d(url);
            if (url.startsWith('alipayhk')) {
              try {
                final Uri uri = Uri.parse(url);

                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }
              } catch (e) {
                print(e);
              }
              return NavigationDecision
                  .prevent;
            }

            if (request.url.startsWith('jbjhk://')) {
              if (request.url.contains("success")) {
                Navigator.pop(context, "SUCCESS");
              } else {
                Navigator.pop(context, "FAIL");
              }
              return NavigationDecision.prevent; // 阻止 WebView 继续跳转
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadHtmlString(widget.htmlContent);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("正在安全支付..."),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context, "CANCEL"),
        ),
      ),
      body: WebViewWidget(controller: _controller),
    );
  }
}
