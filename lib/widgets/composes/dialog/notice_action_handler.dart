import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

import '../../../main.dart';
import '../../../screens/authentication/authentication_screen.dart';
import '../../../utils/common.dart';
import '../../../utils/order_route_helper.dart';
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
        await _handleAppNavigation(context, path);
        break;
      case 'web':
        await _handleWebLaunch(context, path);
        break;
      default:
        debugPrint('Unknown notice action type: $type');
    }
  }

  // 处理 App 内部跳转
  static Future<void> _handleAppNavigation(BuildContext context, String path) async{
    if (!context.mounted) return;
    await OrderRouteHelper.navigateToInternalPage(path);
  }

  static Future<void> _handleWebLaunch(BuildContext context, String path) async {
    if (!context.mounted) return;
    getIt.get<Logger>().d(path);
    await pushScreen(context, WebScreen(approvalUrl: path, title: ''));
  }
}