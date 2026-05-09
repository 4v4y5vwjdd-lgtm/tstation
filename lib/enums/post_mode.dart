import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../styles/material_icon_assets.dart';

///   发布任务模式枚举
///   Post patterns are enumerated
enum PostMode {
  buyTime,
  sellMystery,
  giveMystery
}
extension PostModeLocalization on PostMode {
  String getLocalizedLabel(BuildContext context) {
    final l10n = L10n.of(context)!;
    switch (this) {
      case PostMode.buyTime:
        return l10n.buyTime;
      case PostMode.sellMystery:
        return l10n.sellMystery;
      case PostMode.giveMystery:
        return l10n.giveMystery;
    }
  }
}
extension PostModeIcon on PostMode {
  IconData get icon {
    switch (this) {
      case PostMode.buyTime:
        return Icons.tips_and_updates;
      case PostMode.sellMystery:
        return Icons.volunteer_activism;
      case PostMode.giveMystery:
        return Icons.help_center;
      default:
        return Icons.help_outline;
    }
  }

  String get menuIconAsset {
    switch (this) {
      case PostMode.buyTime:
        return MaterialIconAssets.postMenuTipsAndUpdates;
      case PostMode.sellMystery:
        return MaterialIconAssets.postMenuVolunteerActivism;
      case PostMode.giveMystery:
        return MaterialIconAssets.postMenuHelpCenter;
    }
  }
}