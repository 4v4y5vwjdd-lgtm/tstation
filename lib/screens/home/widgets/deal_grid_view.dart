import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../config/definition.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../main.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../utils/action_guard_mixin.dart';
import '../../../utils/deal.dart';
import '../../../utils/dialog.dart';
import '../../../utils/package.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../../search/enums/sorting_option.dart';
import 'component/deal_grid.dart';

class DealGridView extends StatefulWidget {
  final SortingOption option;

  /// 首頁 [NestedScrollView] 內使用：頂部 [SliverOverlapInjector] + 主滾動交給協調器。
  final bool useHomeNestedScroll;

  /// 與 [useHomeNestedScroll] 同時使用：當前 Tab 選中時列表 [primary] 接入 Nested，專區才會隨列表收起。
  final TabController? homeMarketTabController;
  final int? homeMarketTabIndex;

  const DealGridView({
    super.key,
    this.option = SortingOption.time,
    this.useHomeNestedScroll = false,
    this.homeMarketTabController,
    this.homeMarketTabIndex,
  });

  @override
  State<DealGridView> createState() => _DealGridViewState();
}

class _DealGridViewState extends State<DealGridView> with AutomaticKeepAliveClientMixin, ActionGuardMixin {
  @override
  bool get wantKeepAlive => true;

  final RefreshController _refreshController = RefreshController(initialRefresh: false);
  bool _isFetching = false;
  final User _user = GetIt.instance.get<User>();

  int _page = 1;
  final List<Order> _orders = [];
  PaginatedData<List<Order>>? _response;
  final ScrollController _scrollController = ScrollController();

  /// 未選中時與 Nested 協調器斷開，避免兩 Tab 共用一條滾動；選中時 [primary]=true 專區才隨手勢收起。
  ScrollController? _inactiveHomeTabScrollController;

  // 用一个局部状态记录当前 Tab 是否被激活，避免滑动中频繁 Build 整个列表
  bool _isTabLinked = false;

  @override
  void initState() {
    super.initState();
    assert(
    !widget.useHomeNestedScroll ||
        (widget.homeMarketTabController != null && widget.homeMarketTabIndex != null),
    );

    if (widget.useHomeNestedScroll) {
      _inactiveHomeTabScrollController = ScrollController();
      // 初始化 Tab 激活状态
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

  /// 核心性能优化：精准拦截滑动中的高频更新，仅在 Tab 状态真正改变时 setState 刷新一次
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
    _scrollController.dispose();
    _inactiveHomeTabScrollController?.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    if (_isFetching) return;
    setState(() {
      _page = 1;
    });
    Global.globalDealSeed = DateTime.now().millisecondsSinceEpoch;
    final ok = await _fetchNewData(isRefresh: true);
    if (!mounted) return;
    if (ok) {
      _refreshController.refreshCompleted(resetFooterState: true);
    } else {
      _refreshController.refreshFailed();
    }
  }

  /// 规范化数据请求方法，支持刷新与加载
  Future<bool> _fetchNewData({required bool isRefresh}) async {
    _isFetching = true;
    try {
      final targetPage = isRefresh ? 1 : _page;
      final response = await Order.allPublished(targetPage);
      if (!mounted) return false;
      setState(() {
        if (isRefresh) {
          _orders.clear();
        }
        if (response != null) {
          _orders.addAll(response.data);
        }
        _response = response;

        if (isRefresh) {
          _page = 2;
        } else {
          _page++;
        }
      });
      // 在此处统一判断是否还有下一页
      if (response == null || !response.hasNextPage()) {
        _refreshController.loadNoData();
      } else {
        _refreshController.loadComplete();
      }

      return true;
    } on InternetConnectionException catch (_) {
      return false;
    } catch (e, s) {
      GetIt.instance.get<Logger>().e('Fetch Error: ${e.toString()}\n$s');
      return false;
    } finally {
      _isFetching = false;
      if (mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  /// 上拉加载下一页（支持预加载与常规上拉）
  Future<void> _onLoading() async {
    // 如果正在请求，或者已经没有更多数据了，直接拦截
    if (_isFetching || _response?.hasNextPage() == false) return;

    final ok = await _fetchNewData(isRefresh: false);
    if (!mounted) return;
    if (!ok) {
      _refreshController.loadFailed();
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final slivers = _buildSlivers(context);


    if (!widget.useHomeNestedScroll) {
      return SmartRefresher(
        controller: _refreshController,
        enablePullDown: true,
        enablePullUp: true,
        onRefresh: _onRefresh,
        onLoading: _onLoading,
        footer: customPreloadFooter(),
        child: CustomScrollView(
          controller: _scrollController,
          primary: false,
          physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
          slivers: slivers,
        ),
      );
    }

    return homeNestedRefreshConfig(
      child: RefreshConfiguration(

        footerTriggerDistance: 800.0,
        maxOverScrollExtent: 100.0,   // 限制最大越界距离
        maxUnderScrollExtent: 80.0, // 限制底部越界的弹性
        enableScrollWhenRefreshCompleted: true,
        enableLoadingWhenFailed: false,
        child: SmartRefresher(
          controller: _refreshController,
          enablePullDown: true,
          enablePullUp: true,
          onRefresh: _onRefresh,
          onLoading: _onLoading,
          header: customHeaderHomeNested(),
          footer: customPreloadFooter(),
          child: CustomScrollView(
            key: const PageStorageKey<String>('home_market_deal_grid'),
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
            Order order = _orders[index];
            bool isOwner = order.owner?.id == _user.id;
            bool apply = applied(
              order.applicantsId,
              _user.id,
            );
            bool cancelledDeal = cannotApply(
              order.cancelRecord,
              order.cancelApplicantsId,
              _user.id,
            );

            return DealGrid(
              order: order,
              onTap: isOwner
                  ? () async {
                await pagePresetByStatus(
                  context: context,
                  order: order,
                  user: _user,
                ).then((page) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => page,
                    ),
                  );
                });
              }
                  : () async {
                context.loaderOverlay.show();
                await Order.viewDeal(
                  order: order,
                  context: context,
                ).then((deal) {
                  if (deal != null) {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ViewOrderScreen(
                          enableShare: true,
                          order: deal,
                          floatingButtonColor:
                          apply || cancelledDeal ? AppColor.paragraph.withOpacity(0.2) : AppColor.primary,
                          reportable: true,
                          floatingButtonText: apply
                              ? Text(
                            L10n.of(context)!.applied,
                            style: TextStyle(
                              color: AppColor.paragraph.withOpacity(0.5),
                              fontSize: 14,
                            ),
                          )
                              : cancelledDeal
                              ? Text(
                            L10n.of(context)!.cannotApply,
                            style: TextStyle(
                              color: AppColor.paragraph.withOpacity(0.5),
                              fontSize: 14,
                            ),
                          )
                              : Text(
                            L10n.of(context)!.apply,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                          floatingButtonAction: apply || cancelledDeal
                              ? () {}
                              : () async {
                            guardApply(context, () async {
                              applyConfirmationDialog(
                                context: context,
                                order: order,
                              );
                            });
                          },
                          btnDescription: cancelledDeal ? '*${L10n.of(context)!.cannotApplyTip}' : null,
                        ),
                      ),
                    );
                  }
                  context.loaderOverlay.hide();
                });
              },
            );
          },
        ),
      ),
    ];
  }
}