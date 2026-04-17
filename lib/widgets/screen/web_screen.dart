import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../l10n/l10n.dart';
import '../../models/user.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../navigation.dart';

final _logger = GetIt.instance.get<Logger>();

/// App 內嵌介紹頁「去註冊」：與 H5 約定路徑，由 [WebScreen] 攔截後進原生頁（見 [NavigationDelegate]）。
bool isAppIntroRegisterNavigationUrl(String url) {
  final u = Uri.parse(url);
  if (u.scheme == 'https' || u.scheme == 'http') {
    var p = u.path;
    if (p.endsWith('/') && p.length > 1) {
      p = p.substring(0, p.length - 1);
    }
    return p == '/app/intro-register';
  }
  if (u.scheme == 'jbjhk') {
    var combined = '/${u.host}${u.path}';
    if (combined.endsWith('/') && combined.length > 1) {
      combined = combined.substring(0, combined.length - 1);
    }
    return combined == '/app/intro-register';
  }
  return false;
}
class WebScreen extends StatefulWidget {
  final String approvalUrl;
  final String title;
  const WebScreen({super.key, required this.approvalUrl, required this.title});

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
      ..setNavigationDelegate(NavigationDelegate(
        onNavigationRequest: (NavigationRequest request) {
          _logger.d(request.url);
          if (isAppIntroRegisterNavigationUrl(request.url)) {
            final user = GetIt.instance.get<User>();
            if (context.mounted) {
              if (user.isLoggedIn) {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => const DealAppLayout(index: 4),
                  ),
                      (route) => false,
                );
              } else {
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => const AuthenticationScreen(),
                  ),
                      (route) => false,
                );
              }
            }
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ))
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
              Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => DealAppLayout(index: 4)));
            }
          }
        },
        child: SafeArea(
            child: Scaffold(
              appBar:PreferredSize(preferredSize: const Size.fromHeight(40), child:  AppBar(
                backgroundColor: Colors.black,
                elevation: 0.0,
                automaticallyImplyLeading: false,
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
                    padding: const EdgeInsets.only(right: 10.0),
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pushReplacement(
                            MaterialPageRoute(builder: (_) => DealAppLayout(index: 4)));

                      },
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(
                            Icons.home,
                            color: Colors.white,
                            size: 22.0,
                          ),
                          Text(
                            L10n.of(context)!.timeTran,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 10.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                centerTitle: true,

                title: Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 14.0,
                    color: Colors.white,
                  ),
                ),
              )),
              body: WebViewWidget(controller: _controller),
            )));
  }
}