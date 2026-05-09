import 'dart:io';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:permission_handler/permission_handler.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';

Future<String> webViewUserAgentWithJbjAppSuffix() async {
  if (kIsWeb) {
    return 'JBJApp/1.0.0';
  }
  final tempController = WebViewController();
  await tempController.loadHtmlString('<html></html>');
  final raw =
      await tempController.runJavaScriptReturningResult('navigator.userAgent');
  final platformUserAgent = (raw as String).replaceAll('"', '');
  return '$platformUserAgent JBJApp/1.0.0';
}

void attachAndroidWebViewCameraPermissions(WebViewController controller) {
  if (!Platform.isAndroid) return;
  final platform = controller.platform;
  if (platform is AndroidWebViewController) {
    platform.setOnPlatformPermissionRequest(
      (PlatformWebViewPermissionRequest request) async {
        var status = await Permission.camera.status;
        if (status.isDenied || status.isLimited) {
          status = await Permission.camera.request();
        }
        if (status.isGranted) {
          request.grant();
        } else {
          request.deny();
        }
      },
    );
  }
}
