import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:logger/logger.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../utils/payment/payment_context.dart';
import '../../utils/toast.dart';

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

      debugPrint('origin UA => $originUA');

      String ua = originUA ?? '';

      /// Android 去除 WebView 标识
      if (Platform.isAndroid) {
        ua = ua.replaceAll('; wv', '').replaceAll('Version/4.0 ', '');
      }

      customUA = ua;

      debugPrint('custom UA => $customUA');

      ready = true;

      if (mounted) {
        setState(() {});
      }
    } catch (e, s) {
      debugPrint('init error => $e');

      debugPrintStack(stackTrace: s);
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

                debugPrint(
                  'cookie injected',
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
              debugPrint(
                'cookie error => $e',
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
                debugPrint(
                  'raw => $url',
                );

                /// scheme
                final schemeMatch = RegExp(
                  r'scheme=([^;]+)',
                ).firstMatch(url);

                final scheme = schemeMatch?.group(1) ?? 'alipayhk';

                debugPrint(
                  'scheme => $scheme',
                );

                /// 去掉 #Intent
                final beforeIntent = url.split('#Intent').first;

                debugPrint(
                  'beforeIntent => '
                  '$beforeIntent',
                );

                /// intent:// -> scheme://
                final realUrl = beforeIntent.replaceFirst(
                  'intent://',
                  '$scheme://',
                );

                debugPrint(
                  'realUrl => '
                  '$realUrl',
                );

                final uri = Uri.parse(realUrl);

                final can = await canLaunchUrl(
                  uri,
                );

                debugPrint(
                  'can => $can',
                );

                if (can) {
                  await launchUrl(
                    uri,
                    mode: LaunchMode.externalApplication,
                  );
                } else {
                  debugPrint(
                    'cannot launch',
                  );
                }
              } catch (e, s) {
                debugPrint(
                  'intent error => $e',
                );

                debugPrintStack(
                  stackTrace: s,
                );
              }

              return NavigationActionPolicy.CANCEL;
            }

            /// alipay
            if (url.startsWith('alipay://') ||
                url.startsWith('alipays://') ||
                url.startsWith('alipayhk://')) {
              try {
                final uri = Uri.parse(url);

                final can = await canLaunchUrl(
                  uri,
                );

                debugPrint(
                  'alipay can => '
                  '$can',
                );

                if (can) {
                  await launchUrl(
                    uri,
                    mode: LaunchMode.externalApplication,
                  );
                } else {
                  getIt.get<Logger>().d(
                        'cannot launch: '
                        '$url',
                      );
                }
              } catch (e, s) {
                getIt.get<Logger>().e(e);

                debugPrintStack(
                  stackTrace: s,
                );
              }

              return NavigationActionPolicy.CANCEL;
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
            getIt.get<Logger>().d(
                  'console => '
                  '${consoleMessage.message}',
                );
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
