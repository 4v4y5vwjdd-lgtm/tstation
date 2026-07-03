import 'package:flutter/material.dart';

import '../../../models/idle/product_category_node.dart';
import 'product_category_picker_content.dart';

/// 筛选场景下分类选择结果（含「清空 = 不限分类」）。
class ProductCategoryPickResult {
  const ProductCategoryPickResult.selected(this.node)
      : cleared = false;

  const ProductCategoryPickResult.cleared()
      : node = null,
        cleared = true;

  final ProductCategoryNode? node;
  final bool cleared;
}

/// 仿美团多级分类选择 BottomSheet。
class ProductCategoryPickerSheet extends StatelessWidget {
  const ProductCategoryPickerSheet({
    super.key,
    required this.roots,
    this.initialSelection,
    this.resetClearsFilter = false,
  });

  final List<ProductCategoryNode> roots;
  final ProductCategoryNode? initialSelection;
  final bool resetClearsFilter;

  static Future<ProductCategoryNode?> show({
    required BuildContext context,
    required List<ProductCategoryNode> roots,
    ProductCategoryNode? initialSelection,
  }) {
    return showModalBottomSheet<ProductCategoryNode>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.62,
        child: ProductCategoryPickerSheet(
          roots: roots,
          initialSelection: initialSelection,
        ),
      ),
    );
  }

  static Future<ProductCategoryPickResult?> showForFilter({
    required BuildContext context,
    required List<ProductCategoryNode> roots,
    ProductCategoryNode? initialSelection,
  }) {
    return showModalBottomSheet<ProductCategoryPickResult>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => SizedBox(
        height: MediaQuery.of(context).size.height * 0.62,
        child: ProductCategoryPickerSheet(
          roots: roots,
          initialSelection: initialSelection,
          resetClearsFilter: true,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ProductCategoryPickerContent(
      roots: roots,
      initialSelection: initialSelection,
      onConfirmed: (selection) {
        if (resetClearsFilter) {
          Navigator.of(context).pop(
            ProductCategoryPickResult.selected(selection),
          );
        } else {
          Navigator.of(context).pop(selection);
        }
      },
      onFilterClear: resetClearsFilter
          ? () => Navigator.of(context).pop(
        const ProductCategoryPickResult.cleared(),
      )
          : null,
    );
  }
}
