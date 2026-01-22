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
              appBar: AppBar(
                  backgroundColor: Colors.white,
                  elevation: 0.0,

                  /*leading: IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios,
                      color: Colors.black,
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                    },
                  ),*/
                actions: [
                  Padding(
                    padding: const EdgeInsets.only(right: 10.0), // 距离右边缘的间距
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.home, // 换成房子图标
                            color: Colors.black,
                            size: 24.0,
                          ),
                          Text(
                            L10n.of(context)!.timeTran, // 图标下的文字
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: 10.0, // 字体调小一点以适应 AppBar 高度
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                centerTitle: true,
                title: Text(
                  L10n.of(context)!.cvCenter,
                  style: const TextStyle(
                    fontSize: 18.0,
                    color: Colors.black,
                  ),
                ),
              ),
      body: WebViewWidget(controller: _controller),
    )));
  }
}