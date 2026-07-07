import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../models/idle/product_category_node.dart';
import '../../../styles/color.dart';

/// 仿美团多级分类选择：左侧逐级展开，叶子或「全部」可确认。
class ProductCategoryPickerSheet extends StatefulWidget {
  const ProductCategoryPickerSheet({
    super.key,
    required this.roots,
    this.initialSelection,
  });

  final List<ProductCategoryNode> roots;
  final ProductCategoryNode? initialSelection;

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

  @override
  State<ProductCategoryPickerSheet> createState() =>
      _ProductCategoryPickerSheetState();
}

class _ProductCategoryPickerSheetState extends State<ProductCategoryPickerSheet> {
  late List<ProductCategoryNode> _navigationPath;
  ProductCategoryNode? _pendingSelection;

  @override
  void initState() {
    super.initState();
    _navigationPath = [];
    _pendingSelection = widget.initialSelection;

    if (widget.initialSelection != null) {
      final path = ProductCategoryNode.pathTo(
        widget.roots,
        widget.initialSelection!.id,
      );
      if (path != null && path.isNotEmpty) {
        if (path.last.isLeaf) {
          _navigationPath =
          path.length > 1 ? path.sublist(0, path.length - 1) : [];
        } else {
          _navigationPath = path;
        }
      }
    }
  }

  List<List<ProductCategoryNode>> get _visibleColumns {
    final columns = <List<ProductCategoryNode>>[widget.roots];
    for (final node in _navigationPath) {
      if (node.children.isNotEmpty) {
        columns.add(node.children);
      }
    }
    return columns;
  }

  ProductCategoryNode _parentForAllOption(int columnIndex) {
    return _navigationPath[columnIndex - 1];
  }

  void _onTapNode(int columnIndex, ProductCategoryNode node) {
    setState(() {
      _navigationPath = [..._navigationPath.take(columnIndex), node];
      if (node.isLeaf) {
        _pendingSelection = node;
      } else {
        _pendingSelection = null;
      }
    });
  }

  void _onTapAll(int columnIndex) {
    final parent = _parentForAllOption(columnIndex);
    setState(() {
      _navigationPath = [..._navigationPath.take(columnIndex)];
      _pendingSelection = parent;
    });
  }

  void _reset() {
    setState(() {
      _navigationPath = [];
      _pendingSelection = null;
    });
  }

  void _confirm() {
    if (_pendingSelection == null) {
      return;
    }
    Navigator.of(context).pop(_pendingSelection);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;
    final columns = _visibleColumns;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: Row(
            children: [
              IconButton(
                icon: const Icon(Icons.close, color: Colors.black),
                onPressed: () => Navigator.of(context).pop(),
              ),
              Expanded(
                child: Text(
                  l10n.category,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: Row(
            children: [
              for (var i = 0; i < columns.length; i++) ...[
                if (i > 0)
                  VerticalDivider(
                    width: 1,
                    thickness: 1,
                    color: Colors.grey.shade200,
                  ),
                Expanded(
                  child: ListView.builder(
                    itemCount: i == 0 ? columns[i].length : columns[i].length + 1,
                    itemBuilder: (context, index) {
                      if (i > 0 && index == 0) {
                        return _buildAllRow(
                          l10n: l10n,
                          columnIndex: i,
                        );
                      }

                      final nodeIndex = i == 0 ? index : index - 1;
                      final node = columns[i][nodeIndex];
                      final isActive = i < _navigationPath.length &&
                          _navigationPath[i].id == node.id;
                      final isSelected = _pendingSelection?.id == node.id;

                      return InkWell(
                        onTap: () => _onTapNode(i, node),
                        child: Container(
                          color: isActive
                              ? AppColor.secondary.withValues(alpha: 0.08)
                              : Colors.transparent,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 14,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  node.localizedName,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: isActive || isSelected
                                        ? AppColor.secondary
                                        : AppColor.title,
                                    fontWeight: isActive || isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                  ),
                                ),
                              ),
                              if (isSelected)
                                Icon(
                                  Icons.check,
                                  size: 18,
                                  color: AppColor.secondary,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _reset,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    side: BorderSide(color: Colors.grey.shade300),
                  ),
                  child: Text(
                    l10n.idleMarketClearRecent,
                    style: TextStyle(color: AppColor.paragraph),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _pendingSelection != null ? _confirm : null,
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size.fromHeight(44),
                    backgroundColor: AppColor.secondary,
                    disabledBackgroundColor:
                    AppColor.secondary.withValues(alpha: 0.35),
                  ),
                  child: Text(
                    l10n.confirm,
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildAllRow({
    required L10n l10n,
    required int columnIndex,
  }) {
    final parent = _parentForAllOption(columnIndex);
    final isSelected = _pendingSelection?.id == parent.id;

    return InkWell(
      onTap: () => _onTapAll(columnIndex),
      child: Container(
        color: isSelected
            ? AppColor.secondary.withValues(alpha: 0.08)
            : Colors.transparent,
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '${l10n.all}${parent.localizedName}',
                style: TextStyle(
                  fontSize: 14,
                  color: isSelected ? AppColor.secondary : AppColor.title,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check,
                size: 18,
                color: AppColor.secondary,
              ),
          ],
        ),
      ),
    );
  }
}
