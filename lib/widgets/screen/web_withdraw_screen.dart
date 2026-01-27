import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:webview_flutter/webview_flutter.dart';

import '../../l10n/l10n.dart';
import '../navigation.dart';

final _logger = GetIt.instance.get<Logger>();
class WebWithdrawScreen extends StatefulWidget {
  final String approvalUrl; // 后端返回的链接
  const WebWithdrawScreen({super.key, required this.approvalUrl});

  @override
  State<WebWithdrawScreen> createState() => _WebWithdrawScreenState();
}

class _WebWithdrawScreenState extends State<WebWithdrawScreen> {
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
                  L10n.of(context)!.withdrawal,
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