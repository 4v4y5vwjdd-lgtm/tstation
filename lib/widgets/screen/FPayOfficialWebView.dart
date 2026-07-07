import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../utils/payment/payment_context.dart';
import '../../utils/toast.dart';

final _logger = GetIt.instance.get<Logger>();
class FPayOfficialWebView extends StatefulWidget {
  final String? htmlContent;
  final String? url;

  const FPayOfficialWebView({
    super.key,
    this.htmlContent,
    this.url,
  });

  @override
  State<FPayOfficialWebView> createState() => _FPayOfficialWebViewState();
}

class _FPayOfficialWebViewState extends State<FPayOfficialWebView> {
  InAppWebViewController? controller;

  String? customUA;

  bool ready = false;

  @override
  void initState() {
    super.initState();

    init();
  }

  Future<void> init() async {
    try {
      /// 获取系统真实 UA
      final originUA = await InAppWebViewController.getDefaultUserAgent();



      String ua = originUA ?? '';

      /// Android 去除 WebView 标识
      /*if (Platform.isAndroid) {
        ua = ua.replaceAll('; wv', '').replaceAll('Version/4.0 ', '');
      }*/

      customUA = ua;



      ready = true;

      if (mounted) {
        setState(() {});
      }
    } catch (e, s) {
      _logger.e(e, stackTrace: s);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!ready) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final refer = dotenv.env['ENV'] == 'development'
        ? 'https://apphk.tstation.hk'
        : 'https://${AppConnectivity.appHost}';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        if (mounted) {
          Navigator.pop(
            context,
            STATUS_CANCEL,
          );
        }
      },
      child: SafeArea(
        child: InAppWebView(
          /// 不要 initialUrlRequest
          /// iOS Cookie 会丢
          initialData: widget.htmlContent != null
              ? InAppWebViewInitialData(
                  data: widget.htmlContent!,
                )
              : null,

          initialSettings: InAppWebViewSettings(
            javaScriptEnabled: true,
            domStorageEnabled: true,
            databaseEnabled: true,
            cacheEnabled: true,
            clearCache: false,
            supportZoom: false,
            transparentBackground: false,
            useShouldOverrideUrlLoading: true,
            mediaPlaybackRequiresUserGesture: false,
            allowsInlineMediaPlayback: true,
            allowsBackForwardNavigationGestures: true,
            mixedContentMode: MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,
            thirdPartyCookiesEnabled: true,
            sharedCookiesEnabled: true,
            useHybridComposition: true,
            userAgent: customUA,
          ),

          onWebViewCreated: (c) async {
            controller = c;

            try {
              if (widget.url != null) {
                final uri = Uri.parse(widget.url!);

                final cookieManager = CookieManager.instance();

                /// iOS/Android 通用
                await cookieManager.setCookie(
                  url: WebUri(widget.url!),
                  name: 'platform',
                  value: Platform.isIOS ? 'ios' : 'android',
                  domain: uri.host,
                  path: '/',
                  isSecure: true,
                  isHttpOnly: false,
                  sameSite: HTTPCookieSameSitePolicy.NONE,
                );


                /// iOS 必须：
                /// Cookie 后再 loadUrl
                await controller?.loadUrl(
                  urlRequest: URLRequest(
                    url: WebUri(widget.url!),
                    headers: {
                      'Referer': refer,
                    },
                  ),
                );
              }
            } catch (e, s) {
              _logger.e(
                'cookie error => $e',
                stackTrace: s
              );

              debugPrintStack(
                stackTrace: s,
              );
            }
          },

          shouldOverrideUrlLoading: (controller, navigationAction) async {
            final url = navigationAction.request.url.toString();

            getIt.get<Logger>().d(url);

            /// intent://
            if (url.startsWith('intent://')) {
              try {
                debugPrint('raw => $url');
                final schemeMatch = RegExp(r'scheme=([^;]+)').firstMatch(url);
                final scheme = schemeMatch?.group(1) ?? 'alipayhk';

                final beforeIntent = url.split('#Intent').first;
                final realUrl = beforeIntent.replaceFirst('intent://', '$scheme://');
                final uri = Uri.parse(realUrl);

                final can = await canLaunchUrl(uri);
                debugPrint('intent can launch => $can');

                if (can) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                  return NavigationActionPolicy.CANCEL;
                } else {

                  return NavigationActionPolicy.ALLOW;
                }
              } catch (e, s) {
                _logger.e(e, stackTrace: s);
                return NavigationActionPolicy.ALLOW;
              }
            }

            /// alipay
            if (url.startsWith('alipay://') ||
                url.startsWith('alipays://') ||
                url.startsWith('alipayhk://')) {
              try {
                final uri = Uri.parse(url);
                final can = await canLaunchUrl(uri);
                debugPrint('alipay can launch => $can');

                if (can) {
                  await launchUrl(uri, mode: LaunchMode.externalApplication);
                  return NavigationActionPolicy.CANCEL; // 能唤起，拦截网页
                } else {
                  getIt.get<Logger>().d(
                      'cannot launch alipay, opening app store...');

                  Uri storeUri;
                  if (Platform.isIOS) {
                    storeUri = Uri.parse(
                        'https://apps.apple.com/cn/app/alipayhk-%E6%94%AF%E4%BB%98%E5%AF%B6%E9%A6%99%E6%B8%AF/id1210638245');
                  } else {
                    storeUri = Uri.parse(
                        'https://play.google.com/store/apps/details?id=hk.alipay.wallet');
                  }

                  if (await canLaunchUrl(storeUri)) {
                    await launchUrl(
                        storeUri, mode: LaunchMode.externalApplication);
                  }
                  return NavigationActionPolicy.CANCEL;
                }
              } catch (e, s) {
                getIt.get<Logger>().e(e, stackTrace: s);
                return NavigationActionPolicy.ALLOW;
              }
            }

            /// wechat
            if (url.startsWith('weixin://') || url.startsWith('wechat://')) {
              try {
                final uri = Uri.parse(url);

                final can = await canLaunchUrl(
                  uri,
                );

                if (can) {
                  await launchUrl(
                    uri,
                    mode: LaunchMode.externalApplication,
                  );
                } else {
                  if (mounted) {
                    AppToast.alert(
                      L10n.of(context)!.cannotWechat,
                    );
                  }
                }
              } catch (e, s) {
                getIt.get<Logger>().e(e);

                debugPrintStack(
                  stackTrace: s,
                );
              }

              return NavigationActionPolicy.CANCEL;
            }
            final callback = dotenv.env['ENV'] == 'development' ? ('apphk.tstation.hk') : (AppConnectivity.appHost);
            /// success
            if (url.contains('payment/result?status=success') || url.contains(callback)) {
              if (mounted) {
                Navigator.pop(
                  context,
                  STATUS_SUCCESS,
                );
              }

              return NavigationActionPolicy.CANCEL;
            }

            /// callback
            if (url.startsWith('jbjhk://payment/')) {
              if (mounted) {
                if (url.contains('success')) {
                  Navigator.pop(
                    context,
                    STATUS_SUCCESS,
                  );
                } else {
                  Navigator.pop(
                    context,
                    STATUS_FAIL,
                  );
                }
              }

              return NavigationActionPolicy.CANCEL;
            }

            return NavigationActionPolicy.ALLOW;
          },

          onConsoleMessage: (controller, consoleMessage) {
            /*getIt.get<Logger>().d(
                  'console => '
                  '${consoleMessage.message}',
                );*/
          },

          onLoadStart: (controller, url) {
            debugPrint(
              'onLoadStart => $url',
            );
          },

          onLoadStop: (controller, url) async {
            debugPrint(
              'onLoadStop => $url',
            );

            try {
              final jsUA = await controller.evaluateJavascript(
                source: 'navigator.userAgent',
              );

              debugPrint(
                'js ua => $jsUA',
              );
            } catch (_) {}
          },

          onLoadError: (controller, url, code, message) {
            getIt.get<Logger>().e(
                  'load error => '
                  '$message',
                );
          },

          onReceivedError: (controller, request, error) {
            getIt.get<Logger>().e(
                  'received error => '
                  '${error.description}',
                );
          },
        ),
      ),
    );
  }
}
