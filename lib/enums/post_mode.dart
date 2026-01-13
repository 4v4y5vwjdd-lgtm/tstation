import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import '../l10n/l10n.dart';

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
        return Icons.work_history;
      case PostMode.sellMystery:
        return Icons.view_in_ar;
      case PostMode.giveMystery:
        return Icons.view_in_ar;
      default:
        return Icons.help_outline;
    }
  }
}