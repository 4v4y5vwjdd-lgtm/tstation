import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../enums/sorting_order.dart';
import '../../l10n/l10n.dart';
import '../../services/local_storage.dart';
import '../../styles/color.dart';
import '../../utils/toast.dart';
import '../../widgets/keyword_box.dart';
import '../../widgets/sorting_option_button.dart';
import '../../utils/product_repository.dart';
import 'idle_market_product_detail_screen.dart';
import 'idle_market_search_history.dart';
import 'widgets/idle_item_grid_view.dart';

/// 闲置物品搜寻结果（顶栏：返回 + 搜索框 + 横排/双列切换）。
class IdleMarketSearchResultScreen extends StatefulWidget {
  const IdleMarketSearchResultScreen({
    super.key,
    required this.keyword,
  });

  final String keyword;

  @override
  State<IdleMarketSearchResultScreen> createState() =>
      _IdleMarketSearchResultScreenState();
}

class _IdleMarketSearchResultScreenState
    extends State<IdleMarketSearchResultScreen> {
  late final TextEditingController _keywordController;
  late String _keyword;
  bool _listView = false;
  SortingOrder _sortPrice = SortingOrder.none;
  SortingOrder _sortTime = SortingOrder.none;

  @override
  void initState() {
    super.initState();
    _keyword = widget.keyword.trim();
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
    if (q.isEmpty) return;
    await IdleMarketSearchHistory.addRecent(
      GetIt.instance.get<LocalStorage>(),
      q,
    );
    if (!mounted) return;
    setState(() => _keyword = q);
  }

  void _onSortPrice(SortingOrder order) {
    setState(() {
      _sortPrice = order;
      if (order != SortingOrder.none) {
        _sortTime = SortingOrder.none;
      }
    });
  }

  void _onSortTime(SortingOrder order) {
    setState(() {
      _sortTime = order;
      if (order != SortingOrder.none) {
        _sortPrice = SortingOrder.none;
      }
    });
  }

  Widget _buildSortRow(BuildContext context) {
    final l10n = L10n.of(context)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 1,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 12, 6),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              l10n.sorting,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: AppColor.title,
              ),
            ),
            const SizedBox(width: 8),
            SortingOptionButton(
              text: l10n.idleMarketSortItemPrice,
              value: _sortPrice,
              onPressed: _onSortPrice,
              minWidth: 92,
              horizontalPadding: 10,
            ),
            const SizedBox(width: 8),
            SortingOptionButton(
              text: l10n.idleMarketSortPublishTime,
              value: _sortTime,
              onPressed: _onSortTime,
              minWidth: 92,
              horizontalPadding: 10,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchRow(BuildContext context) {
    final l10n = L10n.of(context)!;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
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
                hintText: l10n.idleMarketTabSearch,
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
            _buildSortRow(context),
            Expanded(
              child: IdleItemGridView(
                key: ValueKey(
                  '$_keyword-$_listView-$_sortPrice-$_sortTime',
                ),
                fetchPage: (page) => ProductRepository.search(
                  page: page,
                  keywords: _keyword,
                  sortPrice: _sortPrice,
                  sortTime: _sortTime,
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
            ),
          ],
        ),
      ),
    );
  }
}
