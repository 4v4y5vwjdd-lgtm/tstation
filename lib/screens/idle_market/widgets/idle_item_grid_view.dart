import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../styles/color.dart';
import '../../../utils/package.dart';
import '../idle_market_preview_data.dart';
import 'idle_item_card.dart';

/// 闲置物品首页双列瀑布流（预览数据）。
class IdleItemGridView extends StatefulWidget {
  const IdleItemGridView({
    super.key,
    required this.items,
    this.onItemTap,
  });

  final List<IdleMarketPreviewRow> items;
  final void Function(IdleMarketPreviewRow item)? onItemTap;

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

  Future<void> _onRefresh() async {
    setState(() => _items = idleMarketPreviewRows());
    _refreshController.refreshCompleted(resetFooterState: true);
  }

  void _onLoading() {
    _refreshController.loadNoData();
  }

  @override
  Widget build(BuildContext context) {
    return SmartRefresher(
      controller: _refreshController,
      enablePullDown: true,
      enablePullUp: true,
      onRefresh: _onRefresh,
      onLoading: _onLoading,
      footer: customFooter(),
      child: CustomScrollView(
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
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
