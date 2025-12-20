import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../services/api.dart';
import '../../utils/toast.dart';
import '../navigation.dart';

final _logger = GetIt.instance.get<Logger>();
class PayPalPaymentScreen extends StatefulWidget {
  final String approvalUrl; // 后端返回的链接

  const PayPalPaymentScreen({super.key, required this.approvalUrl});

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
            _logger.d('WebView 正在尝试跳转到: ${request.url}');
            // 1. 拦截 Return URL (支付成功)
            if (request.url.contains('/paypal/final-success')) {
              _logger.d('后端业务已全部处理完毕');
              Navigator.pop(context, 'success');
              return NavigationDecision.prevent;
            }
            // 2. 拦截 Cancel URL (支付取消)
            if (request.url.contains('/paypal/cancel')) {
              _logger.e('Cancel');
              Navigator.pop(context, 'cancelled');
              return NavigationDecision.prevent;
            }
            if (request.url.contains('/paypal/success')) {
              // 3. 从 URL 中提取参数 (token 和 PayerID)
              Uri uri = Uri.parse(request.url);
              String? token = uri.queryParameters['token'];
              String? payerId = uri.queryParameters['PayerID'];

              context.loaderOverlay.show();

              if(await _confirmPayment(token, payerId)){ // 执行带 Header 的正式请求)
                _handlePaymentSuccess('url');
                if(mounted) {
                  context.loaderOverlay.hide();
                  AppToast.success('支付成功');

                }
              }


              return NavigationDecision.prevent; // 阻止 WebView 继续加载
            }
            return NavigationDecision.navigate;
          },
        ),
      )
      ..loadRequest(Uri.parse(widget.approvalUrl));
  }
  Future<bool> _confirmPayment(String? token, String? payerId) async {
    var response = await Api().get(
      path: '/paypal/success',
      queries:{
        'token': token,
        'PayerID': payerId,
      },
    );
    return response?.success ?? false;
  }

  void _handlePaymentSuccess(String url) {
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (context)=>DealAppLayout(index: 4)));
    _logger.d('FINISH');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PayPal 支付')),
      body: WebViewWidget(controller: _controller),
    );
  }
}