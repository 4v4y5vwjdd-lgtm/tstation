import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../models/idle/product_category_node.dart';
import '../../../styles/color.dart';

/// 多级分类选择 UI（可嵌入 BottomSheet 或 Tab 页）。
class ProductCategoryPickerContent extends StatefulWidget {
  const ProductCategoryPickerContent({
    super.key,
    required this.roots,
    this.initialSelection,
    this.showHeader = true,
    this.showTabHeader = false,
    this.onClose,
    this.onFilterClear,
    required this.onConfirmed,
  });

  final List<ProductCategoryNode> roots;
  final ProductCategoryNode? initialSelection;
  final bool showHeader;
  /// 分類 Tab：黑色顶栏 + 标题 + 搜尋分類。
  final bool showTabHeader;
  final VoidCallback? onClose;
  final VoidCallback? onFilterClear;
  final ValueChanged<ProductCategoryNode> onConfirmed;

  @override
  State<ProductCategoryPickerContent> createState() =>
      _ProductCategoryPickerContentState();
}

class _ProductCategoryPickerContentState
    extends State<ProductCategoryPickerContent> {
  late List<ProductCategoryNode> _navigationPath;
  ProductCategoryNode? _pendingSelection;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _isSearching => _searchQuery.trim().isNotEmpty;

  List<List<ProductCategoryNode>> get _visibleColumns {
    final columns = <List<ProductCategoryNode>>[widget.roots];
    for (final node in _navigationPath) {
      if (node.children.isNotEmpty) {
        columns.add(node.children);
      }
    }
    return columns;
  }

  List<ProductCategoryNode> get _searchResults {
    final query = _searchQuery.trim().toLowerCase();
    if (query.isEmpty) {
      return const [];
    }

    final results = <ProductCategoryNode>[];
    void walk(List<ProductCategoryNode> nodes) {
      for (final node in nodes) {
        final name = node.localizedName.toLowerCase();
        final path = node.localizedPath(widget.roots).toLowerCase();
        if (name.contains(query) || path.contains(query)) {
          results.add(node);
        }
        walk(node.children);
      }
    }

    walk(widget.roots);
    return results;
  }

  ProductCategoryNode _parentForAllOption(int columnIndex) {
    return _navigationPath[columnIndex - 1];
  }

  void _clearSearch() {
    setState(() {
      _searchController.clear();
      _searchQuery = '';
    });
  }

  void _dismissKeyboard() {
    FocusManager.instance.primaryFocus?.unfocus();
  }

  void _onTapNode(int columnIndex, ProductCategoryNode node) {
    _dismissKeyboard();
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
    _dismissKeyboard();
    final parent = _parentForAllOption(columnIndex);
    setState(() {
      _navigationPath = [..._navigationPath.take(columnIndex)];
      _pendingSelection = parent;
    });
  }

  void _onTapSearchResult(ProductCategoryNode node) {
    _dismissKeyboard();
    final path = ProductCategoryNode.pathTo(widget.roots, node.id);
    if (path == null) {
      return;
    }

    setState(() {
      _searchController.clear();
      _searchQuery = '';
      if (node.isLeaf) {
        _navigationPath =
        path.length > 1 ? path.sublist(0, path.length - 1) : [];
      } else {
        _navigationPath = path;
      }
      _pendingSelection = node;
    });
  }

  void _reset() {
    _dismissKeyboard();
    if (widget.onFilterClear != null) {
      widget.onFilterClear!();
      return;
    }
    setState(() {
      _navigationPath = [];
      _pendingSelection = null;
      _searchController.clear();
      _searchQuery = '';
    });
  }

  void _confirm() {
    _dismissKeyboard();
    final selection = _pendingSelection;
    if (selection == null) {
      return;
    }
    widget.onConfirmed(selection);
  }

  Widget _buildSearchField(L10n l10n, {bool compact = false}) {
    final fieldHeight = compact ? 40.0 : null;
    final iconSize = compact ? 18.0 : 20.0;
    final verticalPadding = compact ? 0.0 : 10.0;

    final field = TextField(
      controller: _searchController,
      textInputAction: TextInputAction.search,
      onTapOutside: (_) => _dismissKeyboard(),
      style: const TextStyle(fontSize: 14, color: Colors.black),
      decoration: InputDecoration(
        filled: true,
        fillColor: Colors.white,
        hintText: l10n.searchCategory,
        hintStyle: TextStyle(
          color: AppColor.paragraph,
          fontSize: 14,
        ),
        prefixIcon: Icon(
          Icons.search,
          size: iconSize,
          color: AppColor.paragraph,
        ),
        prefixIconConstraints: compact
            ? const BoxConstraints(minWidth: 40, minHeight: 40)
            : null,
        suffixIcon: _searchQuery.isNotEmpty
            ? IconButton(
          icon: Icon(
            Icons.clear,
            size: compact ? 16 : 18,
            color: AppColor.paragraph,
          ),
          onPressed: _clearSearch,
        )
            : null,
        contentPadding: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: verticalPadding,
        ),
        isDense: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(50),
          borderSide: BorderSide(color: AppColor.title),
        ),
      ),
      onChanged: (value) => setState(() => _searchQuery = value),
    );

    if (fieldHeight != null) {
      return SizedBox(height: fieldHeight, child: field);
    }
    return field;
  }

  Widget _buildSheetHeader(L10n l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 16, 8),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.close, color: Colors.black),
            onPressed: widget.onClose ?? () => Navigator.of(context).pop(),
          ),
          Expanded(child: _buildSearchField(l10n)),
        ],
      ),
    );
  }

  Widget _buildTabHeader(L10n l10n) {
    return ColoredBox(
      color: AppColor.primary,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          16,
          MediaQuery.paddingOf(context).top + 10,
          16,
          10,
        ),
        child: _buildSearchField(l10n, compact: true),
      ),
    );
  }

  Widget _buildSearchResults(L10n l10n) {
    final results = _searchResults;
    if (results.isEmpty) {
      return Center(
        child: Text(
          l10n.noResult,
          style: TextStyle(color: AppColor.paragraph, fontSize: 14),
        ),
      );
    }

    return ListView.separated(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: results.length,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        color: Colors.grey.shade200,
      ),
      itemBuilder: (context, index) {
        final node = results[index];
        final isSelected = _pendingSelection?.id == node.id;
        final pathLabel = node.localizedPath(widget.roots);

        return InkWell(
          onTap: () => _onTapSearchResult(node),
          child: Container(
            color: isSelected
                ? AppColor.secondary.withValues(alpha: 0.08)
                : Colors.transparent,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    pathLabel,
                    style: TextStyle(
                      fontSize: 14,
                      color: isSelected ? AppColor.secondary : AppColor.title,
                      fontWeight:
                      isSelected ? FontWeight.w600 : FontWeight.normal,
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
    );
  }

  Widget _buildCategoryColumns(L10n l10n) {
    final columns = _visibleColumns;

    return Row(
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
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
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
                final isHighlighted = isActive || isSelected;

                return InkWell(
                  onTap: () => _onTapNode(i, node),
                  child: Container(
                    color: isHighlighted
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
                              color: isHighlighted
                                  ? AppColor.secondary
                                  : AppColor.title,
                              fontWeight: isHighlighted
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
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;

    return GestureDetector(
      onTap: _dismissKeyboard,
      behavior: HitTestBehavior.translucent,
      child: Column(
        children: [
          if (widget.showTabHeader) _buildTabHeader(l10n),
          if (widget.showHeader) _buildSheetHeader(l10n),
          if (widget.showHeader) const Divider(height: 1),
          Expanded(
            child: _isSearching
                ? _buildSearchResults(l10n)
                : _buildCategoryColumns(l10n),
          ),
          const Divider(height: 1),
          SafeArea(
            top: false,
            child: Padding(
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
          ),
        ],
      ),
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
