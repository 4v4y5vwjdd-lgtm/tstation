import 'package:flutter/material.dart';
import 'package:logger/logger.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../screens/authentication/authentication_screen.dart';
import '../../utils/payment/payment_context.dart';

class FPayOfficialWebView extends StatefulWidget {
  final String htmlContent;

  const FPayOfficialWebView({super.key, required this.htmlContent});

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
    ..setUserAgent('Mozilla/5.0 (Linux; Android 13; Pixel 7) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Mobile Safari/537.36')
      ..setJavaScriptMode(JavaScriptMode.unrestricted) // 必须开启 JS 以便自动提交表单
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) async {
            final url = request.url;
            getIt.get<Logger>().d(url);
            if (url.startsWith('intent://')) {
              try {
                // 从 intent URL 里提取 package 名，直接用 Android Intent 启动
                final uri = Uri.parse(
                    url.replaceFirst('intent://', 'alipays://')
                        .split('#Intent')[0]
                );
                final alipaysUri = Uri.parse('alipays://platformapi/startApp?' + uri.query);

                if (await canLaunchUrl(alipaysUri)) {
                  await launchUrl(alipaysUri, mode: LaunchMode.externalApplication);
                } else {
                  // 支付宝没安装，用原始 intent URL 让系统处理
                  final intentUri = Uri.parse(url);
                  await launchUrl(intentUri, mode: LaunchMode.externalApplication);
                }
              } catch (e) {
                getIt.get<Logger>().d('Intent 启动失败: $e');
              }
              return NavigationDecision.prevent;
            }
            if (url.startsWith('alipayhk') || url.startsWith('alipays://')) {
              try {
                final Uri uri = Uri.parse(url);
                
                if (await canLaunchUrl(uri)) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                }else{
                  getIt.get<Logger>().d('无法打开链接,$url');
                }
              } catch (e) {
                getIt.get<Logger>().d('无法打开链接,$url');
                print(e);
              }
              return NavigationDecision
                  .prevent;
            }

            if (request.url.startsWith('jbjhk://payment/')) {
              getIt.get<Logger>().d('success: $url');
              if (request.url.contains('success')) {
                getIt.get<Logger>().d('success2: $url');
                Navigator.pop(context, STATUS_SUSCCESS);
              } else {
                Navigator.pop(context, "FAIL");
              }
              return NavigationDecision.prevent; // 阻止 WebView 继续跳转
            }
            return NavigationDecision.navigate;
          },
          onUrlChange: (UrlChange change) async{
            final url = change.url ?? '';
            // getIt.get<Logger>().d('onUrlChange: $url');
          },

        ),
      )
      ..loadHtmlString(widget.htmlContent);
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        if (await _controller.canGoBack()) {
          final currentUrl = await _controller.currentUrl() ?? '';
          if (currentUrl.contains('alipay.com') ||
              currentUrl.contains('alipayplus.com')) {
            _controller.goBack();
          } else {
            if (context.mounted) Navigator.pop(context, 'CANCEL');
          }
        } else {
          if (context.mounted) Navigator.pop(context, 'CANCEL');
        }
      },
      child: SafeArea(
        child: WebViewWidget(controller: _controller),
      ),
    );
  }
}
