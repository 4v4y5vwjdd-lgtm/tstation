import 'dart:convert';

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
import '../../models/address.dart';
import '../../models/paginated_data.dart';
import '../../models/search_query.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../styles/material_icon_assets.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/action_guard_mixin.dart';
import '../../utils/deal.dart';
import '../../utils/dialog.dart';
import '../../utils/location.dart';
import '../../utils/network.dart';
import '../../utils/package.dart';
import '../../utils/toast.dart';
import '../../widgets/mystery_grid_card.dart';
import '../../widgets/network_aware.dart';
import '../../widgets/screen/view_mystery_screen.dart';
import '../home/widgets/component/deal_grid.dart';
import '../home/widgets/component/deal_list.dart';
import '../../widgets/screen/view_order_screen.dart';

import '../order/apis/mystery_api.dart';
import '../order/apis/mystery_favorites_api.dart';
import '../user_profile/deal_record/post_mystery_screen.dart';
import '../user_profile/widgets/mystery_deal_record.dart';
import 'enums/sorting_option.dart';
import 'search_result_map_screen.dart';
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

class _SearchResultScreenState extends State<SearchResultScreen> with ActionGuardMixin {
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
  bool? _hasOrdersWithAddressInFullResult;

  void _updateSortingOption(SortingOption option, SortingOrder ordering) {
    for (SortingOption key in _query.sortingOptions!.keys) {
      _query.sortingOptions![key] =
      option == key ? ordering : SortingOrder.none;
    }
  }

  /// 无 [SearchResultScreen.onFilter] 时，「筛选」打开 [SearchScreen]（避免仅 pop 回到首页）。
  void _openDefaultSearchFilter() {
    PresetAddress? filterAddress;
    final rawAddress = _query.address;
    if (rawAddress != null && rawAddress.isNotEmpty) {
      try {
        filterAddress =
            PresetAddress.fromJson(Map<String, dynamic>.from(rawAddress));
      } catch (_) {
        filterAddress = null;
      }
    }
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SearchScreen(
          tags: _query.tags,
          address: filterAddress,
          radius: _query.radius,
          keyword: _query.keyword,
          sortingOptions: _query.sortingOptions != null
              ? Map<SortingOption, SortingOrder>.from(_query.sortingOptions!)
              : null,
          type: _currentType,
          initialDealCategoryId: _query.dealCategoryId,
          initialPriceRange: _query.priceRange,
          initialPublisherTitleId: _query.publisherTitleId,
          initialPublisherAgeRange: _query.publisherAgeRange,
        ),
      ),
    );
  }

  /// 顶栏类型切换与无结果空态「切换至其他类别」按钮共用。
  void _switchSearchType(SearchType newValue) {
    if (newValue == _currentType) return;
    widget.onTypeChanged?.call(_currentType);
    setState(() {
      _currentType = newValue;
      _orders.clear();
      _page = 1;
    });
    context.loaderOverlay.show();
    _search();
  }

  /// 当前搜索类型无结果：提示并引导切换至另外两类（与顶栏类型菜单一致）。
  Widget _buildEmptySearchTryOtherTypes() {
    final l10n = L10n.of(context)!;
    final btnStyle = FilledButton.styleFrom(
      minimumSize: const Size(100, 40),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      backgroundColor: AppColor.primary,
      foregroundColor: Colors.white,
      elevation: 0,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
    );
    const labelStyle = TextStyle(fontSize: 14, color: Colors.white);

    List<Widget> typeButtons() {
      switch (_currentType) {
        case SearchType.deal:
          return [
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.service),
              child: Text(l10n.searchScreenOrderTypeBuy, style: labelStyle),
            ),
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.mystery),
              child: Text(l10n.playMystery, style: labelStyle),
            ),
          ];
        case SearchType.service:
          return [
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.deal),
              child: Text(l10n.searchScreenOrderTypeSell, style: labelStyle),
            ),
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.mystery),
              child: Text(l10n.playMystery, style: labelStyle),
            ),
          ];
        case SearchType.mystery:
          return [
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.deal),
              child: Text(l10n.searchScreenOrderTypeSell, style: labelStyle),
            ),
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.service),
              child: Text(l10n.searchScreenOrderTypeBuy, style: labelStyle),
            ),
          ];
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            l10n.searchResultEmptyTryOtherTypes,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppColor.paragraph,
              fontSize: 15,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 20),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 12,
            runSpacing: 10,
            children: typeButtons(),
          ),
        ],
      ),
    );
  }

  int _filterCount() {
    var count = 0;
    if (_query.keyword != null && _query.keyword!.isNotEmpty) count += 1;
    if (_query.address != null && _query.address!.isNotEmpty) count += 1;
    if (_query.radius != null && _query.radius! > 0) count += 1;
    if (_query.priceRange != null) count += 1;
    if (_query.tags != null && _query.tags!.isNotEmpty) count += 1;
    if (_query.publisherTitleId != null) count += 1;
    if (_query.publisherAgeRange != null) count += 1;
    if (_query.dealCategoryId != null) count += 1;
    return count;
  }

  /// 当前结果为任务订单且至少有一个订单有地址时，才显示「用地圖顯示」按钮
  List<Order> get _ordersWithAddress {
    if (_currentType != SearchType.deal) return [];
    return _orders
        .whereType<Order>()
        .where((o) =>
    o.address?.latitude != null && o.address?.longitude != null)
        .toList();
  }

  bool get _showMapButton =>
      _currentType == SearchType.deal &&
          (_ordersWithAddress.isNotEmpty || _hasOrdersWithAddressInFullResult == true);

  /// 用當前搜尋條件拉取所有分頁，篩出帶地址的任務訂單，供地圖顯示
  Future<List<Order>> _fetchAllOrdersForMap() async {
    if (_currentType != SearchType.deal) return [];
    Map<String, String?> query;
    try {
      if (_query.sortingOptions![SortingOption.distance] != SortingOrder.none) {
        final pos = await getCurrentPosition();
        if (pos == null) return _ordersWithAddress;
        query = _query.copyWith(position: Optional(pos)).toQuery();
      } else {
        query = _query.toQuery();
      }
    } catch (_) {
      query = _query.toQuery();
    }
    if (AppLocalization.locationMap != null &&
        (query['address'] == null || query['address']!.isEmpty)) {
      final q = <String, String>{
        'province_code':
        AppLocalization.locationMap!['province_code'].toString(),
      };
      if (AppLocalization.locationMap?['city_code'] != null) {
        q['city_code'] = AppLocalization.locationMap!['city_code'].toString();
      }
      if (AppLocalization.locationMap?['area_code'] != null) {
        q['area_code'] = AppLocalization.locationMap!['area_code'].toString();
      }
      if (AppLocalization.locationMap?['street_code'] != null) {
        q['street_code'] = AppLocalization.locationMap!['street_code'].toString();
      }
      query['address'] = jsonEncode(q);
    }
    if (_user.isLoggedIn) query['user_id'] = _user.id!.toString();
    query['filter_post'] = '0';
    query['show_any'] = '1';

    try {
      final list = await Order.searchForMap(query: query);
      return list.isNotEmpty ? list : _ordersWithAddress;
    } catch (_) {
      return _ordersWithAddress;
    }
  }

  Future<void> _search() async {
    if (_isFetching) return;
    _isFetching = true;
    if (_page == 1) _hasOrdersWithAddressInFullResult = null;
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
        if (_currentType == SearchType.deal &&
            _page == 1 &&
            response != null) {
          _hasOrdersWithAddressInFullResult = response.hasOrdersWithAddress;
        }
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
              /*await _user.updateUserStatus();
                    if (!context.mounted) return;
                    if (!_user.isLoggedIn) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const AuthenticationScreen(),
                        ),
                      );
                      return;
                    }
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
                    }*/
              guardApply(context, ()async{
                applyConfirmationDialog(
                  context: context,
                  order: order,
                  query: _query,
                );
              });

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
            if (_showMapButton)
              IconButton(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
                icon: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      MaterialIconAssets.searchResultPinDropWhite,
                      width: 22,
                      height: 22,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => const Icon(
                        Icons.pin_drop_outlined,
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      L10n.of(context)!.mapView,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        height: 1.05,
                      ),
                    ),
                  ],
                ),
                onPressed: () async {
                  context.loaderOverlay.show();
                  final orders = await _fetchAllOrdersForMap();
                  if (!context.mounted) return;
                  context.loaderOverlay.hide();
                  Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (context) => SearchResultMapScreen(
                        orders: orders,
                        query: _query,
                      ),
                    ),
                  );
                },
              ),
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
                child: listView
                    ? Icon(
                  Symbols.grid_view,
                  color: Colors.white,
                  size: 25,
                )
                    : Image.asset(
                  MaterialIconAssets.searchResultFormatListBulletedWhite,
                  width: 25,
                  height: 25,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Icon(
                    Symbols.format_list_bulleted,
                    color: Colors.white,
                    size: 25,
                  ),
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
        body: SafeArea(child: Column(
          children: [
            const SizedBox(
              height: 10,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: SizedBox(
                    width: (MediaQuery.sizeOf(context).width * 0.2).clamp(72.0, 96.0),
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
                          const Size(56, 35),
                        ),
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: WidgetStateProperty.all(
                          EdgeInsets.zero,
                        ),
                      ),
                      onPressed: widget.onFilter != null
                          ? () {
                        widget.onFilter!.call(_currentType);
                        GetIt.instance
                            .get<Logger>()
                            .i('onFilter $_currentType');
                      }
                          : _openDefaultSearchFilter,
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
                  Flexible(
                    flex: 1,
                    fit: FlexFit.loose,
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: Builder(
                        builder: (context) {
                          final onSecondary =
                          ThemeData.estimateBrightnessForColor(AppColor.secondary) ==
                              Brightness.dark
                              ? Colors.white
                              : Colors.black87;
                          return Theme(
                            data: Theme.of(context).copyWith(
                              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: PopupMenuButton<SearchType>(
                              offset: const Offset(0, 40),
                              initialValue: _currentType,
                              padding: EdgeInsets.zero,
                              child: SizedBox(
                                height: 35,
                                child: Material(
                                  color: AppColor.secondary,
                                  borderRadius: BorderRadius.circular(5),
                                  clipBehavior: Clip.antiAlias,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 3),
                                    child: Center(
                                      child: FittedBox(
                                        fit: BoxFit.scaleDown,
                                        alignment: Alignment.center,
                                        child: Row(
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment: CrossAxisAlignment.center,
                                          children: [
                                            Text(
                                              _currentType == SearchType.deal
                                                  ? L10n.of(context)!.searchScreenOrderTypeSell
                                                  : (_currentType == SearchType.service
                                                  ? L10n.of(context)!.searchScreenOrderTypeBuy
                                                  : L10n.of(context)!.playMystery),
                                              style: TextStyle(
                                                fontSize: 13,
                                                height: 1.0,
                                                color: onSecondary,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              maxLines: 1,
                                            ),
                                            const SizedBox(width: 2),
                                            Icon(
                                              Icons.keyboard_arrow_down,
                                              size: 16,
                                              color: onSecondary,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              onSelected: (SearchType newValue) {
                                _switchSearchType(newValue);
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: SearchType.deal,
                                  child: Text(
                                    L10n.of(context)!.searchScreenOrderTypeSell,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                                const PopupMenuDivider(),
                                PopupMenuItem(
                                  value: SearchType.service,
                                  child: Text(
                                    L10n.of(context)!.searchScreenOrderTypeBuy,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                                const PopupMenuDivider(),
                                PopupMenuItem(
                                  value: SearchType.mystery,
                                  child: Text(
                                    L10n.of(context)!.playMystery,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                  ),

                if (widget.query.address == null) const SizedBox(width: 3),

                Expanded(
                  flex: 3,
                  child: Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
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
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const Divider(
              thickness: 1.1,
            ),
            _orders.isEmpty && !_isFetching
                ? Expanded(
              child: _buildEmptySearchTryOtherTypes(),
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
                              onTap: ()=>_mysteryOnTap(item), showBorder: true,);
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
                                try{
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
                                  });
                                }finally{
                                  if(context.mounted) {
                                    context.loaderOverlay.hide();
                                  }
                                }
                              },
                            );
                          }
                          else {
                            return MysteryGridCard(deal: item);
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
        )),
      ),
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
              msg: L10n.of(context)!.itemInactive);
        }
      }
    } finally {
      if (mounted) context.loaderOverlay.hide();
    }
  }
}
