import 'package:flutter/foundation.dart';

import '../config/definition.dart';
import '../enums/supported_locale.dart';
import 'translation.dart';

/// 後端 `categories` 表（首頁專區 / 發布非盲盒時選的「專區」），與任務單業務名 deal 無必然對應。
@immutable
class ZoneCategory {
  const ZoneCategory({
    required this.id,
    required this.name,
    this.sortOrder = 0,
  });

  final int id;
  final String name;
  final int sortOrder;

  factory ZoneCategory.fromJson(Map<String, dynamic> json) {
    final rawName = json['name'];
    final String resolvedName;
    if (rawName is String) {
      resolvedName = rawName;
    } else if (rawName is Map) {
      final wrapped = <String, dynamic>{
        'name': Map<String, dynamic>.from(rawName as Map),
      };
      resolvedName = Translation.fromFieldName('name', wrapped)
          .get(AppLocalization.currentLocale ?? SupportedLocale.zhHk);
    } else {
      resolvedName = '';
    }

    return ZoneCategory(
      id: (json['id'] as num).toInt(),
      name: resolvedName,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
    );
  }
}
