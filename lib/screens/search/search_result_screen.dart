import 'dart:convert';
import 'dart:math';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../config/definition.dart';
import '../../enums/mystery_deal_status.dart';
import '../../enums/network_status.dart';
import '../../enums/sorting_order.dart';
import '../../exceptions/location_disabled_exception.dart';
import '../../exceptions/no_internet_exception.dart';
import '../../l10n/l10n.dart';
import '../../models/mystery_deal.dart';
import '../../models/optional.dart';
import '../../models/order.dart';
import '../../models/paginated_data.dart';
import '../../models/search_query.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/deal.dart';
import '../../utils/dialog.dart';
import '../../utils/location.dart';
import '../../utils/misc.dart';
import '../../utils/network.dart';
import '../../utils/package.dart';
import '../../utils/toast.dart';
import '../../widgets/colored_corner.dart';
import '../../widgets/network_aware.dart';
import '../../widgets/screen/view_mystery_screen.dart';
import '../authentication/authentication_screen.dart';
import '../home/widgets/component/deal_grid.dart';
import '../home/widgets/component/deal_list.dart';
import '../../widgets/screen/view_order_screen.dart';

import '../order/apis/mystery_api.dart';
import '../order/apis/mystery_favorites_api.dart';
import '../user_profile/deal_record/post_mystery_screen.dart';
import '../user_profile/widgets/mystery_deal_record.dart';
import '../user_profile/widgets/no_record.dart';
import 'enums/sorting_option.dart';
import 'search_screen.dart';
import 'widgets/sorting_button_group.dart';

GetIt _getIt = GetIt.instance;

class SearchResultScreen extends StatefulWidget {
  const SearchResultScreen({
    super.key,
    required this.query,
    this.onQueryChanged,
    this.onWillPop,
    this.onFilter,
    this.type = SearchType.deal,
    this.onTypeChanged
  });
  final SearchType type;
  final SearchQuery query;
  final void Function(SortingOption option, SortingOrder ordering)?
      onQueryChanged;
  final void Function(SearchType type)?
  onTypeChanged;
  final void Function()? onWillPop;
  final void Function(SearchType searchType)? onFilter;

  @override
  State<SearchResultScreen> createState() => _SearchResultScreenState();
}

class _SearchResultScreenState extends State<SearchResultScreen> {
  double? myLat;
  double? myLng;
  final User _user = _getIt.get<User>();
  Map<SortingOption, SortingOrder> get _filteredSortingOptions {
    final baseOptions = _query.sortingOptions!;

    // 只有“接任务”才显示距离排序
    if (_currentType == SearchType.deal) {
      return baseOptions;
    }

    // 服务和盲盒模式：排除距离，只保留“价格”和“最新”
    return Map.fromEntries(
        baseOptions.entries.where((e) => e.key != SortingOption.distance)
    );
  }
  int _page = 1;
  final List<dynamic> _orders = [];
  PaginatedData<List<dynamic>>? _response;
  late SearchQuery _query;
  bool _isFetching = false;
  late SearchType _currentType;
  final RefreshController _refreshController =
      RefreshController(initialRefresh: false);
  bool listView = false;
  final ScrollController _scrollController = ScrollController();
  bool canScroll = true;

  void _updateSortingOption(SortingOption option, SortingOrder ordering) {
    for (SortingOption key in _query.sortingOptions!.keys) {
      _query.sortingOptions![key] =
          option == key ? ordering : SortingOrder.none;
    }
  }

  int _filterCount() {
    var count = 0;
    if (_query.keyword != null && _query.keyword!.isNotEmpty) count += 1;
    if (_query.address != null && _query.address!.isNotEmpty) count += 1;
    if (_query.radius != null && _query.radius! > 0) count += 1;
    if (_query.priceRange != null) count += 1;
    if (_query.tags != null && _query.tags!.isNotEmpty) count += 1;
    return count;
  }

  Future<void> _search() async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<dynamic>>? response;
    try {
      if (_currentType == SearchType.deal &&
          _query.sortingOptions![SortingOption.distance] != SortingOrder.none) {
        _query =
            _query.copyWith(position: Optional(await getCurrentPosition()));
      }
      GetIt.instance.get<Logger>().d(_query.toQuery().toString());
      Map<String, String?> query = _query.toQuery();
      if (AppLocalization.locationMap != null &&
          (_query.address == null || _query.address!.isEmpty)) {
        Map<String, String> query_ = {
          'province_code':
              AppLocalization.locationMap!['province_code'].toString(),
        };
        if (AppLocalization.locationMap?['city_code'] != null) {
          query_['city_code'] =
              AppLocalization.locationMap!['city_code'].toString();
        }
        if (AppLocalization.locationMap?['area_code'] != null) {
          query_['area_code'] =
              AppLocalization.locationMap!['area_code'].toString();
        }
        if (AppLocalization.locationMap?['street_code'] != null) {
          query_['street_code'] =
              AppLocalization.locationMap!['street_code'].toString();
        }
        query['address'] = jsonEncode(query_);
      }
      if (_user.isLoggedIn) {
        query['user_id'] = _user.id!.toString();
      }
      if(_currentType == SearchType.deal){
        response = await Order.search(
          query: query
            ..addAll(
              {
                'page': _page.toString(),
                'filter_post': '0',
                'show_any': '1',
              },
            ),
        );
      }else{
        query['is_mystery'] = _currentType == SearchType.mystery ? '1' : '0';
        query.addAll(
          {
            'page': _page.toString(),
            'filter_post': '0',
            'show_any': '1',
          },
        );
        response = await MysteryApi.search(query: query);
      }
      _response = response;
      if (_response != null) _orders.addAll(_response!.data);
      setState(() {
        _page++;
        _isFetching = false;
      });
      if (!_response!.hasNextPage()) {
        _refreshController.loadNoData();
      } else {
        _refreshController.loadComplete();
      }
      // Wait for scroll controller to get the max extent of the page
      await Future.delayed(const Duration(milliseconds: 50));
      _scrollListener();
    } on InternetConnectionException catch (_) {
      // Handled by NetworkAware
    } on LocationDisabledException {
      if (mounted) locationServiceDisabledDialog(context);
    } catch (e, s) {
      GetIt.instance
          .get<Logger>()
          .e('Failed to search.', error: e, stackTrace: s);
      if (mounted) AppToast.warn(L10n.of(context)!.failedToSearch);
    } finally {
      if (mounted) context.loaderOverlay.hide();
      setState(() {
        _isFetching = false;
      });
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _orders.clear();
      _page = 1;
    });
    await _search();
    _refreshController.refreshCompleted(resetFooterState: true);
  }

  @override
  void initState() {
    _currentType = widget.type;
    _query = widget.query;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      await _search();
    });
    super.initState();
  }

  void _scrollListener() {
    if (_scrollController.hasClients &&
        _scrollController.position.maxScrollExtent > 0) {
      canScroll = true;
    } else {
      canScroll = false;
    }
  }

  Future<void> _itemAction({
    required bool isOwner,
    required Order order,
    required bool apply,
    required bool cancelledDeal,
  }) async {
    if (isOwner) {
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
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => ViewOrderScreen(
            order: order,
            enableShare: true,
            reportable: true,
            floatingButtonColor: apply || cancelledDeal
                ? AppColor.paragraph.withOpacity(0.2)
                : AppColor.primary,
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
                    await _user.updateUserStatus();
                    if (!context.mounted) return;
                    if (!_user.active) {
                      genericDialog(
                        context: context,
                        title: L10n.of(context)!.cannotApply2,
                        msg: L10n.of(context)!.inactiveUser,
                      );
                      return;
                    }
                    if (!_user.canApply) {
                      genericDialog(
                          context: context,
                          title: L10n.of(context)!.cantApplyTitle,
                          msg: L10n.of(context)!.cantApplyTip);
                      return;
                    }
                    if (!_user.isLoggedIn) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const AuthenticationScreen(),
                        ),
                      );
                      return;
                    }
                    applyConfirmationDialog(
                      context: context,
                      order: order,
                      query: _query,
                    );
                  },
            btnDescription:
                cancelledDeal ? '*${L10n.of(context)!.cannotApplyTip}' : null,
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      onWillPop: () async {
        widget.onWillPop?.call();
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primary,
          elevation: 0.0,
          leading: IconButton(
            icon:
                const Icon(Icons.arrow_back_ios_outlined, color: Colors.white),
            onPressed: () {
              widget.onWillPop?.call();
              Navigator.of(context).pop();
            },
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 10.0),
              child: TextButton(
                onPressed: () {
                  setState(() {
                    listView = !listView;
                  });
                },
                style: TextButton.styleFrom(
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  minimumSize: const Size(0, 0),
                  padding: EdgeInsets.zero,
                  splashFactory: NoSplash.splashFactory,
                ),
                child: Icon(
                  listView
                      ? Symbols.grid_view
                      : Symbols.format_list_bulleted,
                  color: Colors.white,
                  size: 25,
                ),
              ),
            ),
          ],
          title: Text(
            L10n.of(context)!.searchResult,
            style: const TextStyle(fontSize: 18.0, color: Colors.white),
          ),
          centerTitle: true,
        ),
        body: Column(
          children: [
            const SizedBox(
              height: 10,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.2,
                    child: OutlinedButton(
                      style: ButtonStyle(
                        side: WidgetStatePropertyAll(
                          BorderSide(
                            color: AppColor.primary,
                            width: 1.0,
                            style: BorderStyle.solid,
                          ),
                        ),
                        minimumSize: WidgetStateProperty.all(
                          const Size(80, 35),
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: WidgetStateProperty.all(
                          EdgeInsets.zero,
                        ),
                      ),
                      onPressed:  widget.onFilter != null
                          ? (){widget.onFilter!.call(_currentType); GetIt.instance.get<Logger>().i('onFilter $_currentType');}
                          : (){Navigator.of(context).pop();},
                      child: Text(
                        '${L10n.of(context)!.filter} ${_filterCount()}',
                        style: const TextStyle(
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 2,),
                if(widget.query.address == null)
                  Expanded(
                    flex: 1,
                    child: PopupMenuButton<SearchType>(
                      // 1. 强制向下弹出，并向下偏移一点避免挡住文字
                      offset: const Offset(0, 40),
                      initialValue: _currentType,
                      padding: EdgeInsets.zero,
                      // 2. 这是你在页面上看到的“按钮”部分，你可以完全自定义
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              _currentType == SearchType.deal
                                  ? L10n.of(context)!.doDeal
                                  : (_currentType == SearchType.service
                                  ? L10n.of(context)!.buyService
                                  : L10n.of(context)!.playMystery),
                              style: TextStyle(
                                  fontSize: 13,
                                  color: AppColor.primary,
                                  fontWeight: FontWeight.bold
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Icon(Icons.keyboard_arrow_down, size: 16, color: Colors.black),
                        ],
                      ),
                      onSelected: (SearchType newValue) {
                        if (newValue != _currentType) {
                          widget.onTypeChanged?.call(_currentType);
                          setState(() {
                            _currentType = newValue;
                            _orders.clear();
                            _page = 1;
                          });
                          context.loaderOverlay.show();
                          _search();
                        }
                      },
                      // 3. 弹出菜单的样式
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: SearchType.deal,
                          child: Text(L10n.of(context)!.doDeal, style: const TextStyle(fontSize: 13)),
                        ),
                        const PopupMenuDivider(), // 顺便帮你加上了你想要的分割线
                        PopupMenuItem(
                          value: SearchType.service,
                          child: Text(L10n.of(context)!.buyService, style: const TextStyle(fontSize: 13)),
                        ),
                        const PopupMenuDivider(),
                        PopupMenuItem(
                          value: SearchType.mystery,
                          child: Text(L10n.of(context)!.playMystery, style: const TextStyle(fontSize: 13)),
                        ),
                      ],
                    ),
                  ),

                Expanded(
                  flex: 3,
                    child: SortingToggleButton(
                  values: _filteredSortingOptions,
                  onChanged: (option, ordering) async {
                    if (option == SortingOption.distance &&
                        !(await Geolocator.isLocationServiceEnabled())) {
                      if (!context.mounted) return;
                      locationServiceDisabledDialog(context);
                    } else {
                      _updateSortingOption(option, ordering);
                      widget.onQueryChanged?.call(option, ordering);
                      for (SortingOption key in _query.sortingOptions!.keys) {
                        _query.sortingOptions![key] =
                        option == key ? ordering : SortingOrder.none;
                      }
                      setState(() {
                        _page = 1;
                      });
                      if (!context.mounted) return;
                      context.loaderOverlay.show();
                      _orders.clear();
                      _search();
                    }
                  },
                ))

              ],
            ),
            const Divider(
              thickness: 1.1,
            ),
            _orders.isEmpty && !_isFetching
                ? Expanded(
                    child: NoRecord(
                      customText: L10n.of(context)!.noResult,
                    ),
                  )
                : Expanded(
                    child: ScrollConfiguration(
                      behavior: DisableScrollGlow(),
                      child: StreamProvider<NetworkStatus>(
                        create: (context) =>
                            NetworkStatusService.instance.networkStream,
                        initialData: NetworkStatus.online,
                        child: NetworkAware(
                          onlineChild: SmartRefresher(
                            enablePullDown: true,
                            enablePullUp: true,
                            onRefresh: _refresh,
                            onLoading: _search,
                            controller: _refreshController,
                            footer: customFooter(
                              hide: !canScroll || _isFetching,
                            ),
                            child: listView
                                ? ListView.builder(
                                    controller: _scrollController,
                                    itemCount: _orders.length,
                                    itemBuilder: (context, index) {
                                      final item = _orders[index];
                                      if(item is Order){
                                        Order order = _orders[index];
                                        bool isOwner =
                                            order.owner?.id == _user.id;
                                        bool apply = applied(
                                          order.applicantsId,
                                          _user.id,
                                        );
                                        bool cancelledDeal = cannotApply(
                                          order.cancelRecord,
                                          order.cancelApplicantsId,
                                          _user.id,
                                        );
                                        return DealList(
                                          order: order,
                                          onTap: () async {
                                            context.loaderOverlay.show();
                                            await Order.viewDeal(
                                              context: context,
                                              order: order,
                                              query: _query,
                                            ).then((deal) {
                                              if (deal != null) {
                                                _itemAction(
                                                  isOwner: isOwner,
                                                  order: deal,
                                                  apply: apply,
                                                  cancelledDeal: cancelledDeal,
                                                );
                                              }
                                              context.loaderOverlay.hide();
                                            });
                                          },
                                        );
                                      }
                                      else{
                                        return MysteryDealRecord(deal: item,
                                        onTap: ()=>_mysteryOnTap(item),);
                                      }
                                    },
                                  )
                                : MasonryGridView.builder(
                                    controller: _scrollController,
                                    itemCount: _orders.length,
                                    gridDelegate:
                                        const SliverSimpleGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                    ),
                                    itemBuilder: (context, index) {
                                      final item = _orders[index];
                                      if(item is Order){
                                        Order order = _orders[index];
                                        bool isOwner =
                                            order.owner?.id == _user.id;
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
                                          onTap: () async {
                                            context.loaderOverlay.show();
                                            await Order.viewDeal(
                                              context: context,
                                              order: order,
                                              query: _query,
                                            ).then((deal) {
                                              if (deal != null) {
                                                _itemAction(
                                                  isOwner: isOwner,
                                                  order: deal,
                                                  apply: apply,
                                                  cancelledDeal: cancelledDeal,
                                                );
                                              }
                                              context.loaderOverlay.hide();
                                            });
                                          },
                                        );
                                      }
                                      else {
                                        return _buildMysteryBoxCard(item);
                                      }
                                    },
                                  ),
                          ),
                          offlineChild: Container(),
                        ),
                      ),
                    ),
                  ),
          ],
        ),
      ),
    );
  }

  Widget _buildMysteryBoxCard(MysteryDeal deal) {
    final width = MediaQuery.of(context).size.width * 0.42;

    // 2. 判断是否有图
    final bool noImage = deal.thumbUrls.isEmpty && deal.imageUrls.isEmpty;

    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(3),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: ColoredCorner(
        // Minimize size to make it appears that it is not rendered
        size: deal.isMystery ? 45 : 0,
        content: Text.rich(
          TextSpan(
            text: deal.isMystery ? L10n.of(context)!.mystery : '',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        color: AppColor.secondary,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(3),
            onTap: () async {
              /*if (!_user.isLoggedIn) {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const AuthenticationScreen()),
              );
              return;
            }*/
              if (deal.owner!.id == _user.id) {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const PostMysteryScreen(tabIndex: 1)),
                );
                return;
              }
              try {
                context.loaderOverlay.show();
                final newDealFuture = MysteryApi.getMysteryDetails(id: deal.id);
                bool favorite = false;
                if(_user.isLoggedIn){
                  final favoriteFuture = MysteryFavoritesApi.checkFavorites(mysteryId: deal.id);
                  favorite = await favoriteFuture;
                }
                final newDeal = await newDealFuture;
                if (newDeal != null && mounted ) {
                  context.loaderOverlay.hide();
                  if(newDeal.statusId == MysteryDealStatus.post.id) {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => ViewMysteryScreen(deal: newDeal, initFavorite: favorite, reportable: true,)),
                    );
                  }else{
                    genericDialog(context: context, title: L10n.of(context)!.failedDeal2, msg: L10n.of(context)!.itemRemoved);
                  }
                }
              } finally {
                if (mounted) context.loaderOverlay.hide();
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 上半部分：图片/标题/详情
                  Column(
                    children: [
                      // A. 图片区域
                      if (!noImage)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              height: width, // 正方形图片
                              width: width,
                              margin: const EdgeInsets.only(top: 8),
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  image: NetworkImage(
                                    deal.thumbUrls.isEmpty
                                        ? deal.imageUrls[0].toString()
                                        : deal.thumbUrls[0].toString(),
                                  ),
                                  fit: BoxFit.cover,
                                ),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: AppColor.paragraph.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              // 盲盒标签
                              child: null,
                            ),
                          ],
                        ),

                      const SizedBox(height: 8),

                      // B. 时间 (发布时间)
                      Container(
                        padding: EdgeInsets.zero,
                        width: width,
                        child: Text(
                          timeAgoDisplay(deal.updateTime),
                          style: const TextStyle(fontSize: 10),
                          textAlign: TextAlign.end,
                        ),
                      ),
                      const SizedBox(height: 5),

                      // C. 标题
                      SizedBox(
                        width: width,
                        child: Text(
                          deal.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: noImage ? 20 : 17,
                          ),
                          maxLines: noImage ? 3 : 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 5),

                      // D. 详情 (仅在无图时显示)
                      /*if (deal.details != null && noImage) ...[
                      SizedBox(
                        width: width,
                        child: Text(
                          deal.details!,
                          style: TextStyle(fontSize: 12, color: AppColor.paragraph),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],*/
                    ],
                  ),

                  // 下半部分：底部信息 (用户信息、时长/人数、价格)
                  SizedBox(
                    width: width,
                    child: Column(
                      children: [
                        if(!deal.isMystery)...[
                          //显示“时长”或“人数”
                          Row(
                            // 1. 关键属性：让子元素在水平方向两端对齐
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // 左侧：时长
                              Flexible( // 使用 Flexible 防止文字过长导致溢出
                                child: Text(
                                  '${deal.minServiceDuration}h',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColor.paragraph,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),

                              // 添加一点间距，防止两个文字紧贴在一起
                              const SizedBox(width: 4),

                              // 右侧：人数
                              Flexible(
                                child: Text(
                                  deal.maxParticipants == null ? L10n.of(context)!.noLimit1 : L10n.of(context)!.peopleCap(deal.maxParticipants!),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColor.paragraph,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.right, // 2. 确保文字靠右对齐（如果是多行或非满宽时有用）
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 5),
                        ],

                        // F. 用户名 和 价格
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // 用户名
                            Row(
                              children: [
                                Icon(
                                  Icons.person_sharp,
                                  color: AppColor.paragraph,
                                  size: 16,
                                ),
                                SizedBox(
                                  width: width / 2.7,
                                  child: Text(
                                    deal.owner?.username ?? '',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColor.paragraph,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: false,
                                  ),
                                ),
                              ],
                            ),

                            // 价格
                            Text(
                              priceFormat(
                                context: context,
                                price: deal.price * deal.minServiceDuration,
                                locale: AppLocalization.currentLocale!,
                              ),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColor.secondary, // 使用主题色
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ),),
    );

  }

  Future<void> _mysteryOnTap(MysteryDeal deal) async{
    if (deal.owner!.id == _user.id) {
      Navigator.of(context).push(
        MaterialPageRoute(
            builder: (context) => const PostMysteryScreen(tabIndex: 1)),
      );
      return;
    }
    try {
      context.loaderOverlay.show();
      final newDealFuture = MysteryApi.getMysteryDetails(id: deal.id);
      bool favorite = false;
      if (_user.isLoggedIn) {
        final favoriteFuture =
            MysteryFavoritesApi.checkFavorites(mysteryId: deal.id);
        favorite = await favoriteFuture;
      }
      final newDeal = await newDealFuture;
      if (newDeal != null && mounted) {
        context.loaderOverlay.hide();
        if (newDeal.statusId == MysteryDealStatus.post.id) {
          Navigator.of(context).push(
            MaterialPageRoute(
                builder: (context) => ViewMysteryScreen(
                      deal: newDeal,
                      initFavorite: favorite,
                      reportable: true,
                    )),
          );
        } else {
          genericDialog(
              context: context,
              title: L10n.of(context)!.failedDeal2,
              msg: L10n.of(context)!.itemRemoved);
        }
      }
    } finally {
      if (mounted) context.loaderOverlay.hide();
    }
  }
}
