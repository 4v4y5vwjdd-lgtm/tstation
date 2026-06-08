import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../../enums/user_member_status.dart';
import '../../../l10n/l10n.dart';
import '../../../main.dart';
import '../../../models/listing_blind_box_summary.dart';
import '../../../models/user.dart';
import '../../../screens/authentication/authentication_screen.dart';
import '../../../screens/idle_goods_screen/idle_goods_main_screen.dart';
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
    final user = GetIt.instance.get<User>();
    if(path == '/profile'){
      if(user.hasMembership){
        await Navigator.of(context).pushNamed(path);
        return;
      }else{
        await pushScreen(context, IdleGoodsMainScreen(initTab: MainTab.profile,));
        return;
      }
    }
    if(path == '/draw_mystery'){
      context.loaderOverlay.show();
      final url = await ListingBlindBoxSummary.launchUrl();
      if (!context.mounted) return;
      context.loaderOverlay.hide();

      if (url == null) return;

      await pushScreen(
        context,
        WebScreen(
          approvalUrl: url,
          title: L10n.of(context)!.listingBlindBoxWebTitle,
          returnActionLabel: L10n.of(context)!.returnIdleGoods,
          onReturnAction: () {
            Navigator.of(context).pop();
          },
          shouldExitOnBack: _isListingBlindBoxListUrl,
        ),
      );
      return;
    }
    await Navigator.of(context).pushNamed(path);
  }

  static Future<void> _handleWebLaunch(BuildContext context, String path) async {
    if (!context.mounted) return;
    getIt.get<Logger>().d(path);
    await pushScreen(context, WebScreen(approvalUrl: path, title: ''));
  }

  static bool _isListingBlindBoxListUrl(String url) {
    try {
      var path = Uri.parse(url).path;
      if (path.endsWith('/')) {
        path = path.substring(0, path.length - 1);
      }
      return path.endsWith('/app/blindbox');
    } catch (_) {
      return false;
    }
  }
}