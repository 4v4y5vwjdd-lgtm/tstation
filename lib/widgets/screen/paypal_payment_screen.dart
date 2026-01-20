import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../l10n/l10n.dart';
import '../../screens/authentication/register_pwd_screen.dart';
import '../../services/api.dart';
import '../../utils/toast.dart';
import '../navigation.dart';

final _logger = GetIt.instance.get<Logger>();
class PayPalPaymentScreen extends StatefulWidget {
  final String approvalUrl; // 后端返回的链接
  final String successUrl;
  final String cancelUrl;
  const PayPalPaymentScreen({super.key, required this.approvalUrl,
    this.successUrl= '/paypal/success',
    this.cancelUrl = '/paypal/cancel'});

  @override
  State<PayPalPaymentScreen> createState() => _PayPalPaymentScreenState();
}

class _PayPalPaymentScreenState extends State<PayPalPaymentScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(
        NavigationDelegate(
          onNavigationRequest: (NavigationRequest request) async {
            // 1. 拦截 Return URL (支付成功)
            if (request.url.contains(widget.successUrl)) {
              //提取 PayPal 传回来的参数
              Uri uri = Uri.parse(request.url);
              String? token = uri.queryParameters['token'];
              String? payerId = uri.queryParameters['PayerID'];
              _logger.d(uri);
              context.loaderOverlay.show();

              try {
                //发起带 Header 的请求
                var response = await Api().get(
                  path: widget.successUrl,
                  queries: {
                    'token': token,
                    'PayerID': payerId,
                  },
                );

                if (response?.success ?? false) {
                  if (mounted) {
                    context.loaderOverlay.hide();
                    Navigator.pop(context, 'success');
                  }
                } else {
                  throw Exception('Backend failed to capture payment');
                }
              } catch (e) {
                if(mounted){
                  context.loaderOverlay.hide();
                  AppToast.alert(L10n.of(context)!.payFailedTip);
                  Navigator.pop(context, 'error');
                }
              }
              return NavigationDecision.prevent;
            }
            // 2. 拦截 Cancel URL (支付取消)
            if (request.url.contains(widget.cancelUrl)) {
              _handleCancel(context, request.url);
              return NavigationDecision.prevent;
            }
            /*if (request.url.contains('/paypal/success')) {
              // 返回 'success' 告诉上个页面：用户点过支付了，去轮询吧
              Navigator.pop(context, 'success');
              return NavigationDecision.prevent; // 阻止 WebView 继续加载
            }*/
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.approvalUrl));
  }

  // 处理支付取消
  Future<void> _handleCancel(BuildContext context, String url) async {
    try {
      final uri = Uri.parse(url);
      _logger.d(uri);
      final token = uri.queryParameters['token'];

      // 使用你封装的 Api 类，它会自动带上 Header
      final response = await Api().get(
        path: widget.cancelUrl,
        queries: {'token': token},
      );
      if (context.mounted) {
        Navigator.of(context).pop('cancel');
      }
    } catch (e) {
      if (context.mounted) Navigator.of(context).pop('cancel');
    }
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(child: Scaffold(
      body: WebViewWidget(controller: _controller),
    ));
  }
}