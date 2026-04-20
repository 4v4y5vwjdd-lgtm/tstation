import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

import '../../../main.dart';
import '../../../screens/authentication/authentication_screen.dart';
import '../../../utils/common.dart';
import '../../screen/web_screen.dart';

class NoticeActionHandler {
  static Future<void> handle(Map<String, dynamic>? payload) async {
    if (payload == null) return;

    final String? type = payload['type'];
    final String? path = payload['path'];

    if (path == null || path.isEmpty) return;
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    switch (type) {
      case 'app':
        _handleAppNavigation(context, path);
        break;
      case 'web':
        _handleWebLaunch(context, path);
        break;
      default:
        debugPrint('Unknown notice action type: $type');
    }
  }

  // 处理 App 内部跳转
  static void _handleAppNavigation(BuildContext context, String path) {
    if (!context.mounted) return;
    Navigator.of(context).pushNamed(path);
  }

  static Future<void> _handleWebLaunch(BuildContext context, String path) async {
    if (!context.mounted) return;
    getIt.get<Logger>().d(path);
    pushScreen(context, WebScreen(approvalUrl: 'https://www.baidu.com', title: ''));
  }
}