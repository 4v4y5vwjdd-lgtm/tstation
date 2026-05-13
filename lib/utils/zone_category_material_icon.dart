import 'package:flutter/widgets.dart';
import 'package:material_symbols_icons/get.dart';

/// [ZoneCategory.materialSymbol]（與 Google Material Symbols 蛇形名一致，如 `diversity_3`）
/// 轉為 [IconData]。
///
/// 使用 [SymbolsGet.get]（見 `package:material_symbols_icons/get.dart`）。未知名稱時包內會回退為問號圖標；
/// 空值時使用 `category`。
///
/// **Release 打包**：動態按名取圖標時，請對 `flutter build` 加上 `--no-tree-shake-icons`，
/// 例如：`flutter build apk --no-tree-shake-icons`；否則
/// Material Symbols 字體可能被搖樹優化裁掉，導致圖標方塊空白。
IconData zoneCategoryMaterialSymbolIcon(String? materialSymbol) {
  const style = SymbolStyle.rounded;
  final name = materialSymbol?.trim();
  if (name == null || name.isEmpty) {
    return SymbolsGet.get('category', style);
  }
  return SymbolsGet.get(name, style);
}
