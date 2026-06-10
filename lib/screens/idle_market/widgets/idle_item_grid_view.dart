import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../models/paginated_data.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/product_repository.dart';
import 'idle_item_card.dart';
import 'idle_item_list_tile.dart';

typedef IdleItemPageFetcher = Future<PaginatedData<List<IdleMarketItem>>?> Function(int page);

/// 闲置物品列表（双列瀑布流 / 横排列表；分页由 [fetchPage] 提供）。
class IdleItemGridView extends StatefulWidget {
  const IdleItemGridView({
    super.key,
    this.fetchPage,
    this.items = const [],
    this.onItemTap,
    this.emptyMessage,
    this.listView = false,
  });

  /// 分页拉取；由调用方决定调首页流还是搜索等接口。
  final IdleItemPageFetcher? fetchPage;

  /// [fetchPage] 为空时使用；仅展示、下拉刷新同步 [items]。
  final List<IdleMarketItem> items;
  final void Function(IdleMarketItem item)? onItemTap;
  final String? emptyMessage;

  /// true：横排列表；false：双列瀑布流。
  final bool listView;

  @override
  State<IdleItemGridView> createState() => _IdleItemGridViewState();
}

class _IdleItemGridViewState extends State<IdleItemGridView> {
  /// 距列表底部多少像素时自动预加载下一页（与主搜索页一致）。
  static const double _bottomPreloadThreshold = 800;

  final RefreshController _refreshController = RefreshController(initialRefresh: false);
  final ScrollController _scrollController = ScrollController();
  late List<IdleMarketItem> _items;
  bool _isFetching = false;
  int _nextPage = 1;
  bool _hasMore = true;
  bool _ready = false;

  bool get _paged => widget.fetchPage != null;
  bool get _showListLoading => _paged && !_ready;
  bool get _isLoadingMore => _isFetching && _ready;

  @override
  void initState() {
    super.initState();
    _items = List<IdleMarketItem>.from(widget.items);
    if (_paged) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _loadFirstPage());
    }
    _scrollController.addListener(_handleScrollUpdate);
  }

  void _handleScrollUpdate() {
    _tryPreloadNextPage();
  }

  void _tryPreloadNextPage() {
    if (!_paged || _isFetching || !_hasMore) return;
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.maxScrollExtent <= 0) {
      unawaited(_loadNextPage());
      return;
    }
    if (position.pixels >=
        position.maxScrollExtent - _bottomPreloadThreshold) {
      unawaited(_loadNextPage());
    }
  }

  @override
  void didUpdateWidget(covariant IdleItemGridView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_paged && oldWidget.items != widget.items) {
      _items = List<IdleMarketItem>.from(widget.items);
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _refreshController.dispose();
    super.dispose();
  }

  Future<void> _loadFirstPage() async {
    final fetch = widget.fetchPage;
    if (fetch == null || _isFetching) return;
    _isFetching = true;
    try {
      final response = await fetch(1);
      if (!mounted) return;
      setState(() {
        _items = response?.data ?? [];
        _nextPage = 2;
        _hasMore = response?.hasNextPage() ?? false;
        _ready = true;
      });
      await Future.delayed(const Duration(milliseconds: 50));
      _handleScrollUpdate();
    } finally {
      if (mounted) setState(() => _isFetching = false);
    }
  }

  Future<void> _onRefresh() async {
    if (_paged) {
      Global.globalIdleProductSeed = DateTime.now().millisecondsSinceEpoch;
      await _loadFirstPage();
      if (!mounted) return;
      _refreshController.refreshCompleted(resetFooterState: true);
      return;
    }

    setState(() => _items = List<IdleMarketItem>.from(widget.items));
    _refreshController.refreshCompleted(resetFooterState: true);
  }

  Future<void> _loadNextPage() async {
    final fetch = widget.fetchPage;
    if (fetch == null || _isFetching || !_hasMore) return;

    _isFetching = true;
    if (_ready && mounted) setState(() {});
    try {
      final response = await fetch(_nextPage);
      if (!mounted) return;
      if (response != null) {
        setState(() {
          _items = [..._items, ...response.data];
          _nextPage++;
          _hasMore = response.hasNextPage();
        });
        await Future.delayed(const Duration(milliseconds: 50));
        _handleScrollUpdate();
      }
    } finally {
      if (mounted) setState(() => _isFetching = false);
    }
  }

  Widget _buildBottomLoadingIndicator() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 24),
      child: Center(
        child: SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
    );
  }

  List<Widget> _buildSlivers(String emptyText) {
    if (_items.isEmpty) {
      return [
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
        ),
      ];
    }
    if (widget.listView) {
      return [
        SliverPadding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          sliver: SliverList(
            delegate: SliverChildBuilderDelegate(
                  (context, index) {
                if (index >= _items.length) {
                  return _buildBottomLoadingIndicator();
                }
                final row = _items[index];
                return IdleItemListTile.fromItem(
                  row,
                  onTap: () => widget.onItemTap?.call(row),
                );
              },
              childCount: _items.length + (_isLoadingMore ? 1 : 0),
            ),
          ),
        ),
      ];
    }
    return [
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
            return IdleItemCard.fromItem(
              row,
              onTap: () => widget.onItemTap?.call(row),
            );
          },
        ),
      ),
      if (_isLoadingMore)
        SliverToBoxAdapter(child: _buildBottomLoadingIndicator()),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final emptyText =
        widget.emptyMessage ?? L10n.of(context)!.idleMarketSearchEmpty;

    // 首屏加载不用 SmartRefresher，避免全局水滴 header 与中间转圈叠成两个。
    if (_showListLoading) {
      return const ColoredBox(
        color: Colors.white,
        child: Center(
          child: SizedBox(
            width: 32,
            height: 32,
            child: CircularProgressIndicator(strokeWidth: 3),
          ),
        ),
      );
    }

    return ScrollConfiguration(
      behavior: DisableScrollGlow(),
      child: SmartRefresher(
        controller: _refreshController,
        enablePullDown: true,
        enablePullUp: false,
        onRefresh: _onRefresh,
        child: CustomScrollView(
          controller: _scrollController,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          slivers: _buildSlivers(emptyText),
        ),
      ),
    );
  }
}
