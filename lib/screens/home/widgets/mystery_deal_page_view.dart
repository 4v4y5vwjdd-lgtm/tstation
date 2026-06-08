import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../config/definition.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../utils/package.dart';
import '../../../widgets/mystery_grid_card.dart';
import '../../order/apis/mystery_api.dart';
import 'component/deal_grid.dart' show kHomeMasonryHorizontalPadding;


final _logger = GetIt.instance.get<Logger>();
/// 玩盲盒页面
class MysteryDealPageView extends StatefulWidget {
  /// 首頁 [NestedScrollView] 內使用：頂部 [SliverOverlapInjector] + 主滾動交給協調器。
  final bool useHomeNestedScroll;

  /// 與 [useHomeNestedScroll] 同時使用：當前 Tab 選中時列表 [primary] 接入 Nested，專區才會隨列表收起。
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

class _MysteryDealPageViewState extends State<MysteryDealPageView> with AutomaticKeepAliveClientMixin{
  final RefreshController _refreshController = RefreshController(initialRefresh: false);
  bool _isFetching = false;
  // final ScrollController _scrollController = ScrollController();
  bool canScroll = true;
  final User _user = GetIt.instance.get<User>();
  int _pageSize = 1;
  final List<MysteryDeal> _orders = [];
  PaginatedData<List<MysteryDeal>>? _response;

  /// 未選中時與 Nested 協調器斷開；選中時 [primary]=true 專區隨手勢收起。
  ScrollController? _inactiveHomeTabScrollController;

  bool get _controlsLoaderOverlay =>
      !widget.useHomeNestedScroll ||
          widget.homeMarketTabController!.index == widget.homeMarketTabIndex;

  @override
  bool get wantKeepAlive => true;

  /*void _scrollListener() {
    if (_scrollController.hasClients && _scrollController.position.maxScrollExtent > 0) {
      canScroll = true;
    } else {
      canScroll = false;
    }
  }*/

  // 下拉刷新逻辑
  Future<void> _onRefresh() async{
    setState(() {
      // _orders.clear();
      _isFetching = false;
      _pageSize = 1;
      Global.globalSeed = DateTime.now().millisecondsSinceEpoch;
    });
    await _fetchNewData();
    if (!mounted) return;
    _refreshController.refreshCompleted(resetFooterState: true);
  }
  Future<void> _fetchNewData() async {
    if (_isFetching) return;
    _isFetching = true;

    try {
      // 假设我们刷新永远拿第一页
      var response = await MysteryApi.getAllPublished(page: 1);

      if (!mounted) return;

      setState(() {
        // 拿到数据后再统一更新，这样列表不会经历“从有到无再到有”的瞬间消失
        _orders.clear();
        if (response != null) {
          _orders.addAll(response.data);
        }
        _pageSize = 2; // 下一次加载从第二页开始
        _isFetching = false;
      });
    } catch (e, s) {
      _logger.e(e.toString());
      if (mounted) {
        _refreshController.refreshFailed();
        setState(() => _isFetching = false);
      }
    }
  }
  // 上拉加载逻辑
  Future<void> _onLoading() async{
    if(_isFetching) return;
    _isFetching = true;
    PaginatedData<List<MysteryDeal>>? response;
    try{
      response = await MysteryApi.getAllPublished(page: _pageSize);
      _response = response;
      if(_response != null) _orders.addAll(_response!.data);
      if(!mounted) return;
      setState(() {
        _pageSize++;
        _isFetching = false;
      });
      if(!_response!.hasNextPage()){
        _refreshController.loadNoData();
      }else{
        _refreshController.loadComplete();
      }
      await Future.delayed(const Duration(milliseconds: 50));
      // _scrollListener();
    }catch(e, s){
      _logger.e(e.toString());
      _logger.e(s.toString());
    }finally{
      if (mounted && _controlsLoaderOverlay) {
        context.loaderOverlay.hide();
      }
    }
  }


  @override
  void initState() {
    super.initState();
    assert(
    !widget.useHomeNestedScroll ||
        (widget.homeMarketTabController != null && widget.homeMarketTabIndex != null),
    );
    if (widget.useHomeNestedScroll) {
      _inactiveHomeTabScrollController = ScrollController();
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final showOverlay = !widget.useHomeNestedScroll ||
          widget.homeMarketTabController!.index == widget.homeMarketTabIndex;
      if (!showOverlay) {
        await _onRefresh();
        return;
      }
      context.loaderOverlay.show();
      try {
        await _onRefresh();
      } finally {
        if (mounted && _controlsLoaderOverlay) {
          context.loaderOverlay.hide();
        }
      }
    });
  }

  @override
  void dispose() {
    _refreshController.dispose();
    _inactiveHomeTabScrollController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final slivers = _buildSlivers(context);
    // 同 DealGridView：SmartRefresher 的直接 child 须为 CustomScrollView，否则会嵌套双滚动、Nested 专区不联动。
    final Widget scrollChild = widget.useHomeNestedScroll
        ? ListenableBuilder(
      listenable: widget.homeMarketTabController!,
      builder: (context, _) {
        final linked =
            widget.homeMarketTabController!.index == widget.homeMarketTabIndex;
        return homeNestedRefreshConfig(
          child: SmartRefresher(
            controller: _refreshController,
            enablePullDown: true,
            enablePullUp: true,
            onRefresh: _onRefresh,
            onLoading: _onLoading,
            header: customHeaderHomeNested(),
            footer: customFooter(
            ),
            child: CustomScrollView(
              key: const PageStorageKey<String>('home_market_mystery'),
              primary: linked,
              controller: linked ? null : _inactiveHomeTabScrollController,
              physics: linked
                  ? const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics())
                  : const NeverScrollableScrollPhysics(),
              slivers: slivers,
            ),
          ),
        );
      },
    )
        : SmartRefresher(
      controller: _refreshController,
      enablePullDown: true,
      enablePullUp: true,
      onRefresh: _onRefresh,
      onLoading: _onLoading,
      footer: customFooter(
      ),
      child: CustomScrollView(
        primary: false,
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: slivers,
      ),
    );

    return scrollChild;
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