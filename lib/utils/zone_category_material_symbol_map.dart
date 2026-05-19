import 'package:flutter/widgets.dart';
import 'package:material_symbols_icons/symbols.dart';

/// 後端 `categories.material_symbol`（蛇形名）→ 編譯期 [IconData]。
///
/// 新增後台圖標名時須在此登記對應的 `Symbols.xxx` 並發版
const IconData kDefaultZoneCategoryMaterialSymbol = Symbols.category_rounded;

const Map<String, IconData> kZoneCategoryMaterialSymbolMap = {
  'category': Symbols.category_rounded,
  'category_rounded': Symbols.category_rounded,
  'help': Symbols.help_rounded,
  'help_rounded': Symbols.help_rounded,
  'help_center': Symbols.help_rounded,

  // 首頁專區
  'diversity_3': Symbols.diversity_3_rounded,
  'diversity_3_rounded': Symbols.diversity_3_rounded,
  'interests': Symbols.interests_rounded,
  'interests_rounded': Symbols.interests_rounded,
  'cleaning_services': Symbols.cleaning_services_rounded,
  'cleaning_services_rounded': Symbols.cleaning_services_rounded,
  'volunteer_activism': Symbols.volunteer_activism_rounded,

  // 玩盲盒
  'card_giftcard': Symbols.card_giftcard_rounded,
  'card_giftcard_rounded': Symbols.card_giftcard_rounded,
};

String? _normalizeMaterialSymbolKey(String? raw) {
  final trimmed = raw?.trim();
  if (trimmed == null || trimmed.isEmpty) {
    return null;
  }
  return trimmed.toLowerCase();
}

IconData zoneCategoryMaterialSymbolIcon(String? materialSymbol) {
  final key = _normalizeMaterialSymbolKey(materialSymbol);
  if (key == null) {
    return kDefaultZoneCategoryMaterialSymbol;
  }
  return kZoneCategoryMaterialSymbolMap[key] ?? kDefaultZoneCategoryMaterialSymbol;
}
