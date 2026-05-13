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
    this.active = 1,
    this.materialSymbol,
    this.iconImage,
  });

  final int id;
  final String name;
  final int sortOrder;
  /// 1 = 首頁展示，0 = 隱藏
  final int active;

  /// 對應 `material_symbols_icons` 的 [Symbols] 蛇形名，如 `diversity_3`。
  final String? materialSymbol;

  /// 自訂圖：`assets/...` 或 `https://...`；非空時首頁專區欄優先顯示圖片。
  final String? iconImage;

  factory ZoneCategory.fromJson(Map<String, dynamic> json) {
    final rawName = json['name'];
    final String resolvedName;
    if (rawName is String) {
      resolvedName = rawName;
    } else if (rawName is Map) {
      final wrapped = <String, dynamic>{
        'name': Map<String, dynamic>.from(rawName),
      };
      resolvedName = Translation.fromFieldName('name', wrapped)
          .get(AppLocalization.currentLocale ?? SupportedLocale.zhHk);
    } else {
      resolvedName = '';
    }

    final rawSymbol = json['material_symbol'];
    final rawImage = json['icon_image'];

    return ZoneCategory(
      id: (json['id'] as num).toInt(),
      name: resolvedName,
      sortOrder: (json['sort_order'] as num?)?.toInt() ?? 0,
      active: (json['active'] as num?)?.toInt() ?? 1,
      materialSymbol: rawSymbol is String && rawSymbol.trim().isNotEmpty
          ? rawSymbol.trim()
          : null,
      iconImage: rawImage is String && rawImage.trim().isNotEmpty
          ? rawImage.trim()
          : null,
    );
  }
}
