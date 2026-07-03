import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../l10n/l10n.dart';
import '../../services/local_storage.dart';
import '../../styles/color.dart';
import '../../widgets/keyword_box.dart';
import '../../utils/product_repository.dart';
import 'idle_market_product_detail_screen.dart';
import 'idle_market_search_history.dart';
import 'widgets/idle_item_grid_view.dart';
import 'widgets/idle_market_search_filter_panel.dart';

/// 闲置物品搜寻结果（顶栏：返回 + 搜索框 + 横排/双列切换）。
/// 支持纯关键词搜索，或在指定分类内搜索。
class IdleMarketSearchResultScreen extends StatefulWidget {
  const IdleMarketSearchResultScreen({
    super.key,
    this.keyword = '',
    this.categoryId,
    this.categoryLabel,
  });

  final String keyword;
  final int? categoryId;
  final String? categoryLabel;

  @override
  State<IdleMarketSearchResultScreen> createState() =>
      _IdleMarketSearchResultScreenState();
}

class _IdleMarketSearchResultScreenState
    extends State<IdleMarketSearchResultScreen> {
  late final TextEditingController _keywordController;
  late String _keyword;
  bool _listView = false;
  late IdleMarketSearchFilterValues _filters;
  bool _filtersExpanded = false;

  final GlobalKey<IdleMarketSearchFilterPanelState> _filterPanelKey =
  GlobalKey<IdleMarketSearchFilterPanelState>();

  @override
  void initState() {
    super.initState();
    _keyword = widget.keyword.trim();
    _filters = IdleMarketSearchFilterValues(
      categoryId: widget.categoryId,
      categoryLabel: widget.categoryLabel,
    );
    _keywordController = TextEditingController(text: widget.keyword);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.loaderOverlay.hide();
    });
  }

  @override
  void dispose() {
    _keywordController.dispose();
    super.dispose();
  }

  Future<void> _applySearch() async {
    final q = _keywordController.text.trim();
    if (q.isEmpty && _filters.categoryId == null) {
      return;
    }
    if (q.isNotEmpty) {
      await IdleMarketSearchHistory.addRecent(
        GetIt.instance.get<LocalStorage>(),
        q,
      );
    }
    if (!mounted) return;
    setState(() => _keyword = q);
  }

  void _openFilters() {
    setState(() => _filtersExpanded = true);
  }

  void _applyFilters(IdleMarketSearchFilterValues filters) {
    setState(() {
      _filters = filters;
      _filtersExpanded = false;
    });
  }

  void _confirmFilters() {
    _filterPanelKey.currentState?.confirm();
  }

  Widget _buildFilterBar(BuildContext context) {
    final l10n = L10n.of(context)!;
    final categoryLabel = _filters.categoryLabel;
    final hasFilters = _filters.hasActiveFilters;

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          InkWell(
            onTap: () {
              if (_filtersExpanded) {
                _confirmFilters();
              } else {
                _openFilters();
              }
            },
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.tune,
                    size: 20,
                    color: hasFilters || _filtersExpanded
                        ? AppColor.secondary
                        : AppColor.paragraph,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.filter,
                    style: TextStyle(
                      fontSize: 14,
                      color: hasFilters || _filtersExpanded
                          ? AppColor.secondary
                          : AppColor.paragraph,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (categoryLabel != null && categoryLabel.isNotEmpty)
            Expanded(
              child: Text(
                categoryLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColor.paragraph,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildSearchRow(BuildContext context) {
    final l10n = L10n.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 20),
            color: AppColor.title,
            onPressed: () => Navigator.of(context).pop(),
          ),
          Expanded(
            child: SizedBox(
              height: 40,
              child: KeywordBox(
                minListHeight: 40,
                maxListHeight: 160,
                textEditingController: _keywordController,
                hintText: l10n.searchItems,
                onSubmitted: (_) => _applySearch(),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: IconButton(
              padding: EdgeInsets.zero,
              constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
              onPressed: () => setState(() => _listView = !_listView),
              icon: Icon(
                _listView ? Symbols.grid_view : Symbols.format_list_bulleted,
                color: AppColor.primary,
                size: 25,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String get _filterCacheKey =>
      '${_filters.sortPrice.name}-${_filters.sortTime.name}'
          '-${_filters.categoryId}'
          '-${_filters.sellerKycVerified}'
          '-${_filters.conditions.join(',')}';

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;

    return Scaffold(
      backgroundColor: const Color(0xFFF9F9F9),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildSearchRow(context),
            _buildFilterBar(context),
            Expanded(
              child: Stack(
                children: [
                  IdleItemGridView(
                    key: ValueKey(
                      '$_keyword-${_filters.categoryId}-$_listView-$_filterCacheKey',
                    ),
                    fetchPage: (page) => ProductRepository.search(
                      page: page,
                      keywords: _keyword,
                      categoryId: _filters.categoryId,
                      sortPrice: _filters.sortPrice,
                      sortTime: _filters.sortTime,
                      sellerKycVerified: _filters.sellerKycVerified,
                      conditions: _filters.conditions,
                    ),
                    listView: _listView,
                    emptyMessage: l10n.idleMarketSearchEmpty,
                    onItemTap: (item) {
                      if (item.id <= 0) return;
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => IdleMarketProductDetailScreen(
                            productId: item.id,
                          ),
                        ),
                      );
                    },
                  ),
                  if (_filtersExpanded) ...[
                    Positioned.fill(
                      child: GestureDetector(
                        onTap: _confirmFilters,
                        behavior: HitTestBehavior.opaque,
                        child: ColoredBox(
                          color: Colors.black.withValues(alpha: 0.25),
                        ),
                      ),
                    ),
                    Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: IdleMarketSearchFilterPanel(
                        key: _filterPanelKey,
                        filters: _filters,
                        onConfirm: _applyFilters,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
