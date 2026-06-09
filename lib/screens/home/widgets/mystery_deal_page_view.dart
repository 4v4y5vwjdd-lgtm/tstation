import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../main.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../utils/package.dart';
import '../../../widgets/mystery_grid_card.dart';
import '../../order/apis/mystery_api.dart';
import 'component/deal_grid.dart' show kHomeMasonryHorizontalPadding;

final _logger = GetIt.instance.get<Logger>();

class MysteryDealPageView extends StatefulWidget {
  final bool useHomeNestedScroll;
  final TabController? homeMarketTabController;
  final int? homeMarketTabIndex;

  const MysteryDealPageView({
    super.key,
    this.useHomeNestedScroll = false,
    this.homeMarketTabController,
    this.homeMarketTabIndex,
  });

  @override
  State<MysteryDealPageView> createState() => _MysteryDealPageViewState();
}

class _MysteryDealPageViewState extends State<MysteryDealPageView> with AutomaticKeepAliveClientMixin {
  final RefreshController _refreshController = RefreshController(initialRefresh: false);
  bool _isFetching = false;
  int _pageSize = 1;
  final List<MysteryDeal> _orders = [];
  ScrollController? _inactiveHomeTabScrollController;

  bool _isTabLinked = false;

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    assert(
    !widget.useHomeNestedScroll ||
        (widget.homeMarketTabController != null && widget.homeMarketTabIndex != null),
    );

    if (widget.useHomeNestedScroll) {
      _inactiveHomeTabScrollController = ScrollController();
      // 初始化状态
      _isTabLinked = widget.homeMarketTabController!.index == widget.homeMarketTabIndex;
      // 监听 Tab 切换事件
      widget.homeMarketTabController!.addListener(_handleTabChange);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      context.loaderOverlay.show();
      await _onRefresh();
    });
  }

  void _handleTabChange() {
    if (!mounted) return;
    final currentLinked = widget.homeMarketTabController!.index == widget.homeMarketTabIndex;
    if (_isTabLinked != currentLinked) {
      setState(() {
        _isTabLinked = currentLinked;
      });
    }
  }

  @override
  void dispose() {
    widget.homeMarketTabController?.removeListener(_handleTabChange);
    _refreshController.dispose();
    _inactiveHomeTabScrollController?.dispose();
    super.dispose();
  }

  // 下拉刷新
  Future<void> _onRefresh() async {
    if (_isFetching) return;
    setState(() {
      _pageSize = 1;
      Global.globalSeed = DateTime.now().millisecondsSinceEpoch;
    });
    final start = DateTime.now().millisecondsSinceEpoch;
    final success = await _fetchNewData(isRefresh: true);
    _logger.d('Fetch data time: ${DateTime.now().millisecondsSinceEpoch - start}ms');
    if (!mounted) return;
    if (success) {
      _refreshController.refreshCompleted(resetFooterState: true);
    } else {
      _refreshController.refreshFailed();
    }
  }

  // 上拉加载
  // 上拉加载
  Future<void> _onLoading() async {
    // ⭐ 拦截：如果正在请求，或者已经没有更多数据了，直接返回
    if (_isFetching) return;

    final success = await _fetchNewData(isRefresh: false);
    if (!mounted) return;
    if (!success) {
      _refreshController.loadFailed();
    }
  }

  // 数据请求
  Future<bool> _fetchNewData({required bool isRefresh}) async {
    _isFetching = true;
    try {
      final targetPage = isRefresh ? 1 : _pageSize;
      var response = await MysteryApi.getAllPublished(page: targetPage);

      if (!mounted) return false;

      if (response != null) {
        setState(() {
          if (isRefresh) _orders.clear();
          _orders.addAll(response.data);

          if (isRefresh) {
            _pageSize = 2;
          } else {
            _pageSize++;
          }
        });

        if (!response.hasNextPage()) {
          _refreshController.loadNoData();
        } else {
          _refreshController.loadComplete();
        }
        return true;
      }
      return false;
    } catch (e, s) {
      _logger.e("Fetch data error: $e\n$s");
      return false;
    } finally {
      _isFetching = false;
      if (mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final slivers = _buildSlivers(context);

    // 💡 封装统一的状态安全拦截器
    Future<void> handleLoading() async {
      if (_isFetching) {
        _refreshController.loadComplete();
        return;
      }
      await _onLoading();
    }

    if (!widget.useHomeNestedScroll) {
      return RefreshConfiguration(
        footerTriggerDistance: 800.0,
        maxOverScrollExtent: 100.0,
        maxUnderScrollExtent: 60.0,
        enableScrollWhenRefreshCompleted: true,
        child: SmartRefresher(
          controller: _refreshController,
          enablePullDown: true,
          enablePullUp: true,
          onRefresh: _onRefresh,
          onLoading: handleLoading,
          footer: customPreloadFooter(),
          child: CustomScrollView(
            primary: false,
            physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
            slivers: slivers,
          ),
        ),
      );
    }

    return homeNestedRefreshConfig(
      child: RefreshConfiguration(
        footerTriggerDistance: 800.0,
        maxOverScrollExtent: 100.0,
        maxUnderScrollExtent: 60.0,
        enableScrollWhenRefreshCompleted: true,
        enableLoadingWhenFailed: false,
        child: SmartRefresher(
          controller: _refreshController,
          enablePullDown: true,
          enablePullUp: true,
          onRefresh: _onRefresh,
          onLoading: handleLoading,
          header: customHeaderHomeNested(),
          footer: customPreloadFooter(), // ⭐ 绑定原版视觉的预加载 Footer
          child: CustomScrollView(
            key: const PageStorageKey<String>('home_market_mystery'),
            primary: _isTabLinked,
            controller: _isTabLinked ? null : _inactiveHomeTabScrollController,
            physics: _isTabLinked
                ? const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics())
                : const NeverScrollableScrollPhysics(),
            slivers: slivers,
          ),
        ),
      ),
    );
  }
  Widget customPreloadFooter({bool hide = false}) {

    return ClassicFooter(
      loadStyle: LoadStyle.ShowWhenLoading,

      canLoadingText: L10n.of(navigatorKey.currentContext!)!.pullToLoadMore,
      noDataText: hide ? '' : L10n.of(navigatorKey.currentContext!)!.noMore,
      loadingText: L10n.of(navigatorKey.currentContext!)!.loading,
      idleText: L10n.of(navigatorKey.currentContext!)!.pullToLoadMore,
      noMoreIcon: Icon(
        Icons.clear,
        color: hide ? Colors.transparent : AppColor.paragraph,
      ),
    );
  }

  List<Widget> _buildSlivers(BuildContext context) {
    return <Widget>[
      if (widget.useHomeNestedScroll)
        SliverOverlapInjector(
          handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
        ),
      SliverPadding(
        padding: const EdgeInsets.symmetric(
          horizontal: kHomeMasonryHorizontalPadding,
          vertical: 10,
        ),
        sliver: SliverMasonryGrid.count(
          crossAxisCount: 2,
          mainAxisSpacing: 0,
          crossAxisSpacing: 0,
          childCount: _orders.length,
          itemBuilder: (context, index) {
            return MysteryGridCard(deal: _orders[index]);
          },
        ),
      ),
    ];
  }
}