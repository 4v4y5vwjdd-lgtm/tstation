import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart'; // 1. 替换引入
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../utils/payment/payment_context.dart';
import '../../utils/toast.dart';

final _logger = GetIt.instance.get<Logger>();

class UnionPayScreen extends StatefulWidget {
  final String approvalUrl;
  final String successUrl;
  final String cancelUrl;

  const UnionPayScreen({
    super.key,
    required this.approvalUrl,
    this.successUrl = '/paypal/success',
    this.cancelUrl = '/paypal/cancel'
  });

  @override
  State<UnionPayScreen> createState() => _UnionPayScreenState();
}

class _UnionPayScreenState extends State<UnionPayScreen> {
  InAppWebViewController? webViewController;
  String? _customUserAgent;

  @override
  void initState() {
    super.initState();
    _initUserAgent();
  }

  /// 获取系统真实的全局原生 User Agent
  Future<void> _initUserAgent() async {
    try {
      // 获取当前设备的真实原生 UA
      String defaultUA = await InAppWebViewController.getDefaultUserAgent();

      setState(() {
        _customUserAgent = defaultUA;
      });
    } catch (e) {
      _logger.e("获取原生 UA 失败: $e");
    }
  }

  // 处理支付取消
  Future<void> _handleCancel(BuildContext context, String url) async {
    Navigator.of(context).pop(STATUS_CANCEL);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        body: _customUserAgent == null
            ? const Center(child: CircularProgressIndicator()) // 等待真实 UA 获取完毕后再加载
            : InAppWebView(
          initialUrlRequest: URLRequest(url: WebUri(widget.approvalUrl)),
          initialSettings: InAppWebViewSettings(
            javaScriptEnabled: true,
            // 2. 注入刚刚获取到的真实系统 UA
            userAgent: _customUserAgent,
            // 允许自动跳转 DeepLink
            useShouldOverrideUrlLoading: true,
          ),
          onWebViewCreated: (controller) {
            webViewController = controller;
          },
          // 3. 拦截 URL 逻辑替换
          shouldOverrideUrlLoading: (controller, navigationAction) async {
            final request = navigationAction.request;
            final url = request.url?.toString() ?? '';
            _logger.i('【WebView 准备跳转】-> $url');
            // 拦截 Return URL (支付成功)
            if (url.contains(widget.successUrl)) {
              Navigator.of(context).pop(STATUS_SUCCESS);
              return NavigationActionPolicy.CANCEL; // 相当于 prevent
            }

            // 拦截银联/云闪付 App 的 Schema 跳转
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
              return NavigationActionPolicy.CANCEL;
            }

            // 拦截取消 URL
            if (url.contains(widget.cancelUrl)) {
              _handleCancel(context, url);
              return NavigationActionPolicy.CANCEL;
            }

            return NavigationActionPolicy.ALLOW; // 相当于 navigate
          },
        ),
      ),
    );
  }
}