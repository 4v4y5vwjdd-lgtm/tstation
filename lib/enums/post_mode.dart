import 'package:flutter/cupertino.dart';
import '../l10n/l10n.dart';

///   发布任务模式枚举
///   Post patterns are enumerated
enum PostMode {
  buyTime,
  sellMystery
}
extension PostModeLocalization on PostMode {
  String getLocalizedLabel(BuildContext context) {
    final l10n = L10n.of(context)!;
    switch (this) {
      case PostMode.buyTime:
        return l10n.buyTime;
      case PostMode.sellMystery:
        return l10n.sellMystery;
    }
  }
}