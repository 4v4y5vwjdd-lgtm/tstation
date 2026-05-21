import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../l10n/l10n.dart';
import '../../../styles/color.dart';
import '../../../utils/package.dart';
import '../idle_market_preview_data.dart';
import 'idle_item_card.dart';
import 'idle_item_list_tile.dart';

/// 闲置物品列表（双列瀑布流 / 横排列表，预览数据）。
class IdleItemGridView extends StatefulWidget {
  const IdleItemGridView({
    super.key,
    required this.items,
    this.onItemTap,
    this.searchKeyword,
    this.emptyMessage,
    this.listView = false,
  });

  final List<IdleMarketPreviewRow> items;
  final void Function(IdleMarketPreviewRow item)? onItemTap;

  /// 非空时：下拉刷新按关键字重新过滤预览数据。
  final String? searchKeyword;
  final String? emptyMessage;

  /// true：横排列表（对齐时间买卖搜寻结果）；false：双列瀑布流。
  final bool listView;

  @override
  State<IdleItemGridView> createState() => _IdleItemGridViewState();
}

class _IdleItemGridViewState extends State<IdleItemGridView> {
  final RefreshController _refreshController = RefreshController(initialRefresh: false);
  late List<IdleMarketPreviewRow> _items;

  @override
  void initState() {
    super.initState();
    _items = List<IdleMarketPreviewRow>.from(widget.items);
  }

  @override
  void didUpdateWidget(covariant IdleItemGridView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items != widget.items) {
      _items = List<IdleMarketPreviewRow>.from(widget.items);
    }
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  List<IdleMarketPreviewRow> _loadItems() {
    final kw = widget.searchKeyword;
    if (kw != null) {
      return filterIdleMarketPreviewRows(kw);
    }
    return idleMarketPreviewRows();
  }

  Future<void> _onRefresh() async {
    setState(() => _items = _loadItems());
    _refreshController.refreshCompleted(resetFooterState: true);
  }

  void _onLoading() {
    _refreshController.loadNoData();
  }

  @override
  Widget build(BuildContext context) {
    final emptyText =
        widget.emptyMessage ?? L10n.of(context)!.idleMarketSearchEmpty;

    return SmartRefresher(
      controller: _refreshController,
      enablePullDown: true,
      enablePullUp: _items.isNotEmpty,
      onRefresh: _onRefresh,
      onLoading: _onLoading,
      footer: customFooter(),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          if (_items.isEmpty)
            SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: Text(
                    emptyText,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColor.paragraph,
                    ),
                  ),
                ),
              ),
            )
          else if (widget.listView)
            SliverPadding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    final row = _items[index];
                    return IdleItemListTile.fromPreview(
                      row,
                      onTap: () => widget.onItemTap?.call(row),
                    );
                  },
                  childCount: _items.length,
                ),
              ),
            )
          else
            SliverPadding(
              padding: const EdgeInsets.symmetric(
                horizontal: kIdleMarketGridHorizontalPadding,
                vertical: 10,
              ),
              sliver: SliverMasonryGrid.count(
                crossAxisCount: 2,
                mainAxisSpacing: 0,
                crossAxisSpacing: 0,
                childCount: _items.length,
                itemBuilder: (context, index) {
                  final row = _items[index];
                  return IdleItemCard.fromPreview(
                    row,
                    onTap: () => widget.onItemTap?.call(row),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}
