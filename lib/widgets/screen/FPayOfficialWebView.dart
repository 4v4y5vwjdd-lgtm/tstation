import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:logger/logger.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:url_launcher/url_launcher_string.dart';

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
  State<FPayOfficialWebView> createState() =>
      _FPayOfficialWebViewState();
}

class _FPayOfficialWebViewState
    extends State<FPayOfficialWebView> {

  InAppWebViewController? controller;

  @override
  Widget build(BuildContext context) {

    final refer = dotenv.env['ENV'] == 'development'
        ? 'https://apphk.tstation.hk'
        : 'https://${AppConnectivity.appHost}';

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;

        if (mounted) {
          Navigator.pop(context, STATUS_CANCEL);
        }
      },
      child: SafeArea(
        child: InAppWebView(
          initialUrlRequest: widget.url != null
              ? URLRequest(
            url: WebUri(widget.url!),
            headers: {
              'Referer': refer,
            },
          )
              : null,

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

            useShouldOverrideUrlLoading: true,

            mediaPlaybackRequiresUserGesture: false,

            allowsInlineMediaPlayback: true,

            allowsBackForwardNavigationGestures: true,

            mixedContentMode:
            MixedContentMode.MIXED_CONTENT_ALWAYS_ALLOW,

            thirdPartyCookiesEnabled: true,

            transparentBackground: false,

            userAgent: getUA(),

            // Android
            useHybridComposition: true,
          ),

          onWebViewCreated: (c) async {
            controller = c;

            final cookieManager = CookieManager.instance();

            await cookieManager.setCookie(
              url: WebUri(widget.url ?? ''),
              name: 'platform',
              value: 'android',
              isSecure: true,
            );
          },

          shouldOverrideUrlLoading:
              (controller, navigationAction) async {

            final url =
            navigationAction.request.url.toString();

            getIt.get<Logger>().d(url);

            /// intent://
            if (url.startsWith('intent://')) {

              try {

                debugPrint('raw => $url');

                /// 提取 scheme
                final schemeMatch =
                RegExp(r'scheme=([^;]+)')
                    .firstMatch(url);

                final scheme =
                schemeMatch?.group(1);

                debugPrint('scheme => $scheme');

                /// 取 #Intent 前部分
                final beforeIntent =
                    url.split('#Intent').first;

                debugPrint('beforeIntent => $beforeIntent');

                /// 转真正 scheme
                final realUrl =
                beforeIntent.replaceFirst(
                  'intent://',
                  '$scheme://',
                );

                debugPrint('realUrl => $realUrl');

                final uri = Uri.parse(realUrl);

                final can =
                await canLaunchUrl(uri);

                debugPrint('can => $can');

                if (can) {

                  await launchUrl(
                    uri,
                    mode: LaunchMode.externalApplication,
                  );

                } else {

                  debugPrint('cannot launch');
                }

              } catch (e, s) {

                debugPrint('error => $e');

                debugPrintStack(stackTrace: s);
              }

              return NavigationActionPolicy.CANCEL;
            }

            /// alipay
            if (url.startsWith('alipay://') ||
                url.startsWith('alipays://') ||
                url.startsWith('alipayhk://')) {

              try {

                final uri = Uri.parse(url);

                final canLaunch =
                await canLaunchUrl(uri);

                if (canLaunch) {

                  await launchUrl(
                    uri,
                    mode: LaunchMode.externalApplication,
                  );

                } else {

                  getIt.get<Logger>()
                      .d('cannot launch: $url');
                }

              } catch (e) {

                getIt.get<Logger>().e(e);
              }

              return NavigationActionPolicy.CANCEL;
            }

            /// wechat
            if (url.startsWith('weixin://') ||
                url.startsWith('wechat://')) {

              try {

                final uri = Uri.parse(url);

                final canLaunch =
                await canLaunchUrl(uri);

                if (canLaunch) {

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

              } catch (e) {

                getIt.get<Logger>().e(e);
              }

              return NavigationActionPolicy.CANCEL;
            }

            /// success
            if (url.contains(
                'payment/result?status=success')) {

              if (mounted) {
                Navigator.pop(
                  context,
                  STATUS_SUCCESS,
                );
              }

              return NavigationActionPolicy.CANCEL;
            }

            /// app callback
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
              'console: ${consoleMessage.message}',
            );
          },

          onLoadError:
              (controller, url, code, message) {

            getIt.get<Logger>().e(
              'load error: $message',
            );
          },

          onReceivedError:
              (controller, request, error) {

            getIt.get<Logger>().e(
              'received error: ${error.description}',
            );
          },
        ),
      ),
    );
  }

  String? getUA() {

    if (kIsWeb) {
      return null;
    }

    if (Platform.isAndroid) {

      return 'Mozilla/5.0 (Linux; Android 13; '
          'Pixel 7 Pro) AppleWebKit/537.36 '
          '(KHTML, like Gecko) Chrome/123.0.0.0 '
          'Mobile Safari/537.36';
    }

    if (Platform.isIOS) {

      return 'Mozilla/5.0 (iPhone; CPU iPhone OS 17_0 like Mac OS X) '
          'AppleWebKit/605.1.15 (KHTML, like Gecko) '
          'Version/17.0 Mobile/15E148 Safari/604.1';
    }

    return null;
  }
}