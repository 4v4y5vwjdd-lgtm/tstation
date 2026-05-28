import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/definition.dart';
import '../l10n/l10n.dart';
import '../services/api.dart';

class SimpleVersionChecker {
  /// （发布新版本时改这里）
  static String _serverVersion = '1.0.0';
  static String get latestVersion => _serverVersion;
  static void setServerVersion({required String version}){
    _serverVersion = version;
  }
  /// 判断是否需要更新
  static Future<bool> isUpdateAvailable() async {
    final PackageInfo packageInfo = await PackageInfo.fromPlatform();
    /*PackageInfo packageInfo = PackageInfo(
        appName: 'Test',
        packageName: 'com.example.app',
        version: '1.0.0',
        buildNumber: '1'
    );*/
    final String currentVersion = packageInfo.version;
    return _compareVersions(currentVersion, latestVersion) < 0;
  }

  /// 版本比较方法
  static int _compareVersions(String v1, String v2) {
    final v1Parts = v1.split('.').map(int.parse).toList();
    final v2Parts = v2.split('.').map(int.parse).toList();

    for (int i = 0; i < 3; i++) {
      final v1Part = i < v1Parts.length ? v1Parts[i] : 0;
      final v2Part = i < v2Parts.length ? v2Parts[i] : 0;

      if (v1Part < v2Part) return -1;
      if (v1Part > v2Part) return 1;
    }
    return 0;
  }

  /// 弹窗
  static void showUpdateDialog(BuildContext context, bool forceUpdate) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context){

        return PopScope(
          canPop: !forceUpdate,
          child: AlertDialog(
            title: Text(L10n.of(context)!.findNewVersion),
            content: Text(L10n.of(context)!.newVersionTip(latestVersion)),
            actions: [
              if (!forceUpdate)
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(L10n.of(context)!.later),
                ),
              ElevatedButton(
                onPressed: () {
                  _launchStore();
                  if (!forceUpdate) {
                    Navigator.pop(context);
                  }
                },
                child: Text(L10n.of(context)!.updating),
              ),
            ],
          ),
        );
      },
    );
  }
  static Future<void> _launchStore() async {
    String? url;
    if (Platform.isAndroid) {
      url = dotenv.env['PLAY_STORE_URL'];
    } else if (Platform.isIOS) {
      url = dotenv.env['APP_STORE_URL'];
    }

    if (url != null && await canLaunchUrl(Uri.parse(url))) {
      await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
    } else {
      debugPrint('无法打开商店链接: $url');
    }
  }

  static Future<void> checkUpdate() async {
    try {
      final res = await Future.wait([
        _getForceUpdate(),
        SimpleVersionChecker.isUpdateAvailable()
      ]);
      Global.isForceUpdate = res[0] ?? true;
      Global.needsUpdate = res[1] as bool;
    } catch (e) {
      debugPrint('版本检查失败: $e');
    }
  }
  static Future<bool?> _getForceUpdate() async{
    final res = await Api().get(path: 'api/settings/key', queries: {'key': 'app_force_update'});
    if(res?.success ?? false){
      return  res?.data!['data'] == '1';
    }
    return null;
  }
}
