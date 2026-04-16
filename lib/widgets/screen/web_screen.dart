import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
// 必须导入这个包来使用 Android 特有的类
import 'package:webview_flutter_android/webview_flutter_android.dart';

import '../../l10n/l10n.dart';
import '../navigation.dart';

final _logger = GetIt.instance.get<Logger>();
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
        onNavigationRequest: (request) async{
          final url = request.url;
          final uri = Uri.parse(url);
          _logger.d(request.url);
          if(url.startsWith('whatsapp://')){
            try {
              final uri = Uri.parse(url);

              // 核心改动：不再使用 if(canLaunch)，直接尝试 launch
              // 这种方式直接向 Android 系统发送 Intent，如果系统能处理（如 ADB 演示的那样），就会成功
              await launchUrl(
                  uri,
                  mode: LaunchMode.externalNonBrowserApplication
              );
              _logger.d('尝试唤起成功');
            } catch (e) {
              _logger.e('无法唤起 WhatsApp: $e');
              // 只有在这里 catch 到错误时，才说明真的没安装或协议彻底坏了
            }
            return NavigationDecision.prevent;
          }

          return NavigationDecision.navigate;
        },
      ))
      ..loadRequest(Uri.parse(widget.approvalUrl));

    if (Platform.isAndroid) {
      final platform = _controller.platform;
      if(platform is AndroidWebViewController){
        platform.setOnPlatformPermissionRequest((PlatformWebViewPermissionRequest request)async{
          var status = await Permission.camera.status;
          if(status.isDenied || status.isLimited){
            status = await Permission.camera.request();
          }
          if(status.isGranted){
            request.grant();
          }else{
            request.deny();
          }

        });
      }
    }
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