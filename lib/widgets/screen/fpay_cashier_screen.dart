import 'dart:io' show Platform;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:logger/logger.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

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
  InAppWebViewController? _webViewController;

/*  @override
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
            Navigator.of(context).pop(STATUS_SUCCESS);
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
    final settings = _controller.platform;
    if(settings is AndroidWebViewController){
      final androidController = _controller.platform as AndroidWebViewController;

    }
  }*/

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
        onPopInvoked: (didPop) {
        if (!didPop) Navigator.of(context).pop(STATUS_CANCEL);
      },
      child: Scaffold(
        body: SafeArea(
          child: InAppWebView(
            initialUrlRequest: URLRequest(
              url: WebUri(widget.payUrl),
              headers: {
                // 必须与你报备给 FPay 的域名完全一致
                'Referer': 'https://${AppConnectivity.appHost}',
              },
            ),
            initialSettings: InAppWebViewSettings(
              // --- 核心配置：解决 Google Pay 弹窗报错 ---
              javaScriptEnabled: true,
              javaScriptCanOpenWindowsAutomatically: true, // 允许 JS 自动弹窗
              supportMultipleWindows: true,               // 开启多窗口支持
              // ---------------------------------------
              userAgent: getUA(),
              useShouldOverrideUrlLoading: true,           // 允许拦截 URL
              isInspectable: kDebugMode,                   // 允许 Chrome/Safari 调试
              disableDefaultErrorPage: true,
              safeBrowsingEnabled: true
            ),
            onWebViewCreated: (controller) {
              _webViewController = controller;
            },
            // --- 处理 Google Pay / 3DS 验证弹窗的核心回调 ---
            onCreateWindow: (controller, createWindowAction) async {
              final windowId = createWindowAction.windowId;
              showDialog(
                context: context,
                barrierDismissible: false, // 强制用户完成支付或手动关闭
                builder: (context) {
                  return AlertDialog(
                    contentPadding: EdgeInsets.zero,
                    insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 20),
                    content: SizedBox(
                      width: MediaQuery.of(context).size.width * 0.9,
                      height: MediaQuery.of(context).size.height * 0.7,
                      child: Column(
                        children: [
                          Align(
                            alignment: Alignment.topRight,
                            child: IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () => Navigator.of(context).pop(),
                            ),
                          ),
                          Expanded(
                            child: InAppWebView(
                              // 核心：使用 windowId 初始化，承接父窗口的 JS 注入
                              windowId: windowId,
                              initialSettings: InAppWebViewSettings(
                                javaScriptEnabled: true,
                                userAgent: getUA(),
                              ),
                              onCloseWindow: (controller) {
                                // 支付验证完成后，JS 通常会调用 window.close()
                                Navigator.of(context).pop();
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
              return true; // 告知系统我们已接管此窗口
            },
            // 导航拦截逻辑
            shouldOverrideUrlLoading: (controller, navigationAction) async {
              var uri = navigationAction.request.url;
              if (uri != null) {

                // 拦截成功返回地址
                if (uri.toString().startsWith(widget.successUrl)) {
                  Navigator.of(context).pop(STATUS_SUCCESS);
                  return NavigationActionPolicy.CANCEL;
                }
              }
              return NavigationActionPolicy.ALLOW;
            },
            onConsoleMessage: (controller, consoleMessage) {
              // 方便在开发阶段查看 Google Pay 的报错详情
              debugPrint("WebView Console: ${consoleMessage.message}");
            },
          ),
        ),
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
