import 'package:webview_flutter/webview_flutter.dart';

/// 登出/注销时清空 WebView 内嵌页 Cookie，避免仍带着上一账号的网站 Session 打开推广中心等 H5。
Future<void> clearEmbeddedWebViewCookies() async {
  try {
    await WebViewCookieManager().clearCookies();
  } catch (_) {
    // 忽略：无 WebView 实现或平台异常时不阻塞登出
  }
}
