import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../../l10n/l10n.dart';
import '../../models/user.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../services/api.dart';
import '../../utils/file_pick_util.dart';
import '../../utils/image_picker_util.dart';
import '../../utils/share_util.dart';
import '../navigation.dart';
import 'jbj_webview.dart';
final _logger = GetIt.instance.get<Logger>();

/// App 內嵌介紹頁「去註冊」：與 H5 約定路徑，由 [WebScreen] 攔截後進原生頁（見 [NavigationDelegate]）。
///
/// [path] 使用 `endsWith` 以兼容站點子目錄、尾隨 `/`。
bool isAppIntroRegisterNavigationUrl(String url) {
  try {
    final u = Uri.parse(url);
    if (u.scheme == 'https' || u.scheme == 'http') {
      var p = u.path;
      if (p.endsWith('/') && p.length > 1) {
        p = p.substring(0, p.length - 1);
      }
      return p.endsWith('/app/intro-register');
    }
    if (u.scheme == 'jbjhk') {
      var combined = '/${u.host}${u.path}';
      if (combined.endsWith('/') && combined.length > 1) {
        combined = combined.substring(0, combined.length - 1);
      }
      return combined.endsWith('/app/intro-register');
    }
  } catch (_) {
    /* ignore */
  }
  return false;
}

/// App 內 WebView 攔截 H5 `/login`，改走原生登入頁（避免 Web 登入頁「請用瀏覽器開啟」占位圖）。
bool isAppIntroLoginNavigationUrl(String url) {
  try {
    final u = Uri.parse(url);
    if (u.scheme != 'https' && u.scheme != 'http') {
      return false;
    }
    var p = u.path;
    if (p.endsWith('/') && p.length > 1) {
      p = p.substring(0, p.length - 1);
    }
    return p.endsWith('/login');
  } catch (_) {
    /* ignore */
  }
  return false;
}

Future<void> _openAppNativeLogin(BuildContext context) async {
  if (!context.mounted) return;
  await Navigator.of(context).push(
    MaterialPageRoute(
      builder: (context) => const AuthenticationScreen(),
    ),
  );
}

Future<void> _handleAppInvite(BuildContext context, {String? message}) async {
  if (!context.mounted) return;
  final user = GetIt.instance.get<User>();
  if (!user.isLoggedIn) {
    await _openAppNativeLogin(context);
    if (!context.mounted || !user.isLoggedIn) {
      return;
    }
  }

  final res = await Api().get(path: '/api/user/invite-share');
  if (!context.mounted) return;
  if (res == null || !res.success || res.data == null) {
    return;
  }

  String? inviteSharePrefix;
  if (message != null && message.isNotEmpty && message != 'invite') {
    try {
      final parsed = jsonDecode(message);
      if (parsed is Map<String, dynamic>) {
        inviteSharePrefix = parsed['inviteSharePrefix']?.toString();
      }
    } catch (_) {
      /* ignore */
    }
  }

  final url = res.data!['url']?.toString() ?? '';
  ShareUtil.shareRegister(
    context,
    json: inviteSharePrefix != null &&
        inviteSharePrefix.isNotEmpty &&
        url.contains('/register/')
        ? {'text': '$inviteSharePrefix$url', 'url': ''}
        : {
      'text': res.data!['text'] ?? '快啲註冊成為「接不接」用戶！',
      'url': url,
    },
  );
}

WebViewController createAppIntroWebViewController(
    BuildContext context,
    String approvalUrl, {
      void Function(String url)? onPageFinished,
      Future<NavigationDecision?> Function(NavigationRequest request)?
      appIntroNavigationHandler,
    })  {
  late final PlatformWebViewControllerCreationParams params;

  // 1. 在创建参数时就注入 iOS 的特有设置
  if (WebViewPlatform.instance is WebKitWebViewPlatform) {
    params = WebKitWebViewControllerCreationParams(
      allowsInlineMediaPlayback: true, // 允许行内播放（扫码关键）
      mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{}, // 允许自动播放
    );
  } else {
    params = const PlatformWebViewControllerCreationParams();
  }
  final customUa =  webViewUserAgentWithJbjAppSuffix();
  final controller = WebViewController.fromPlatformCreationParams(params);
  controller
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setUserAgent(customUa)
    ..setNavigationDelegate(
      NavigationDelegate(
        onPageFinished: onPageFinished,
        onNavigationRequest: (NavigationRequest request) async {
          final url = request.url;
          _logger.d(url);

          if (isAppIntroRegisterNavigationUrl(url)) {
            final user = GetIt.instance.get<User>();
            if (context.mounted) {
              if (user.isLoggedIn) {
                await Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => const DealAppLayout(index: 4),
                  ),
                      (route) => false,
                );
              } else {
                await Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => const AuthenticationScreen(),
                  ),
                      (route) => false,
                );
              }
            }
            return NavigationDecision.prevent;
          }

          if (isAppIntroLoginNavigationUrl(url)) {
            final user = GetIt.instance.get<User>();
            if (!user.isLoggedIn) {
              await _openAppNativeLogin(context);
            }
            return NavigationDecision.prevent;
          }

          if (url.startsWith('whatsapp://')) {
            try {
              final uri = Uri.parse(url);
              await launchUrl(
                uri,
                mode: LaunchMode.externalNonBrowserApplication,
              );
              _logger.d('尝试唤起成功');
            } catch (e) {
              _logger.e('无法唤起 WhatsApp: $e');
            }
            return NavigationDecision.prevent;
          }

          if (appIntroNavigationHandler != null) {
            final handled = await appIntroNavigationHandler(request);
            if (handled != null) {
              return handled;
            }
          }

          return NavigationDecision.navigate;
        },
      ),
    )
    ..addJavaScriptChannel('FlutterShare', onMessageReceived: (JavaScriptMessage message) {
      // 接收來自網頁的 JSON 字符串
      _handleAppShare(context, message.message);
    })
    ..addJavaScriptChannel('FlutterInvite', onMessageReceived: (JavaScriptMessage message) {
      _handleAppInvite(context, message: message.message);
    })
    ..addJavaScriptChannel('FlutterLogin', onMessageReceived: (JavaScriptMessage message) {
      _handleAppInvite(context, message: message.message);
    })
    ..loadRequest(Uri.parse(approvalUrl));

  if (Platform.isAndroid) {
    final platform = controller.platform;
    if (platform is AndroidWebViewController) {
      platform.setOnPlatformPermissionRequest(
              (PlatformWebViewPermissionRequest request) async {
            final statuses = await [
              Permission.camera,
              Permission.photos, // 针对相册
            ].request();
            if (statuses[Permission.camera]!.isGranted || statuses[Permission.photos]!.isGranted) {
              request.grant();
            } else {
              request.deny();
            }
          });
      platform.setOnShowFileSelector((params) async {
        final acceptTypes = params.acceptTypes.join(',').toLowerCase();
        final maxUploadCount = 4;
        int limit = params.mode == FileSelectorMode.openMultiple ? maxUploadCount : 1;
        bool isMultiple = params.mode == FileSelectorMode.openMultiple;
        List<String> finalPaths = [];
        if (acceptTypes.contains('pdf')) {
          finalPaths = await FilePickerUtil.pickFiles(
            context,
            allowedExtensions: ['pdf', 'jpg', 'jpeg', 'png'],
            allowMultiple: isMultiple,
            maxCount: isMultiple ? maxUploadCount : 1,
            maxSizeInMB: 5.0,
          );
        }else{
          final List<File>? pickedFiles = await ImagePickerUtil.pickImage(
              context,
              capacity: limit
          );
          if (pickedFiles != null) {
            finalPaths = pickedFiles.map((file) => file.path).toList();
          }
        }

        if (finalPaths.isEmpty) return <String>[];
        return finalPaths.map((path) => Uri.file(path).toString()).toList();
      });
    }
  }
  if (Platform.isIOS) {
    final platform = controller.platform;
    if (platform is WebKitWebViewController) {
      // 1. 允许行内播放（扫码关键）


      // 2. 如果网页需要检查相机权限，确保系统级拦截被正确处理
      // 注意：iOS 通常在网页请求 getUserMedia 时自动弹出，
      // 但开启这个配置可以增加兼容性
      platform.setInspectable(true); // 调试用，允许 Safari 调试 WebView
    }
  }
  return controller;
}
void _handleAppShare(BuildContext context, String jsonString) {
  try {
    final Map<String, dynamic> data = jsonDecode(jsonString);
    ShareUtil.shareRegister(context, json: data);
  } catch (e) {
    debugPrint('解析分享數據失敗: $e');
  }
}

class WebScreen extends StatefulWidget {
  final String approvalUrl;
  final String title;
  final String? returnActionLabel;
  final VoidCallback? onReturnAction;

  /// 当前 URL 满足此条件时，系统返回直接走 [onReturnAction]（不消耗 WebView 历史）。
  final bool Function(String url)? shouldExitOnBack;

  const WebScreen({
    super.key,
    required this.approvalUrl,
    required this.title,
    this.returnActionLabel,
    this.onReturnAction,
    this.shouldExitOnBack,
  });

  @override
  State<WebScreen> createState() => _PayPalPaymentScreenState();
}

class _PayPalPaymentScreenState extends State<WebScreen> {
  late final WebViewController _controller;

  @override
  void initState() {
    super.initState();
    _controller = createAppIntroWebViewController(context, widget.approvalUrl);
  }


  void _handleReturn(BuildContext context) {
    if (widget.onReturnAction != null) {
      widget.onReturnAction!();
      return;
    }
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => DealAppLayout(index: 4)),
    );
  }

  Future<bool> _shouldExitInsteadOfWebBack() async {
    final checker = widget.shouldExitOnBack;
    if (checker == null) {
      return false;
    }
    final currentUrl = await _controller.currentUrl();
    if (currentUrl == null || currentUrl.isEmpty) {
      return false;
    }
    return checker(currentUrl);
  }

  Future<void> _handleWebBack(BuildContext context) async {
    if (await _shouldExitInsteadOfWebBack()) {
      if (context.mounted) {
        _handleReturn(context);
      }
      return;
    }
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return;
    }
    if (!context.mounted) return;
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      _handleReturn(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null) {
      return const Scaffold(
        body: SafeArea(child: Center(child: CircularProgressIndicator())),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _handleWebBack(context);
      },
      child: SafeArea(
        child: Scaffold(
          appBar: PreferredSize(
            preferredSize: const Size.fromHeight(40),
            child: AppBar(
              backgroundColor: Colors.black,
              elevation: 0.0,
              automaticallyImplyLeading: false,
              leading: IconButton(
                icon: const Icon(
                  Icons.arrow_back_ios_new,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: () => _handleWebBack(context),
              ),
              leadingWidth: 40,
              actions: [
                Padding(
                  padding: const EdgeInsets.only(right: 10.0),
                  child: InkWell(
                    onTap: () => _handleReturn(context),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(
                          Icons.home,
                          color: Colors.white,
                          size: 22.0,
                        ),
                        Text(
                          widget.returnActionLabel ?? L10n.of(context)!.timeTran,
                          style: const TextStyle(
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
            ),
          ),
          body: WebViewWidget(controller: controller),
        ),
      ),
    );
  }
}
