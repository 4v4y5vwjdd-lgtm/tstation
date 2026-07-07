import 'dart:async';
import 'dart:convert';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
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
import '../../exceptions/location_perm_exception.dart';
import '../../exceptions/no_internet_exception.dart';
import '../../l10n/l10n.dart';
import '../../models/mystery_deal.dart';
import '../../models/optional.dart';
import '../../models/order.dart';
import '../../models/partner.dart';
import '../../models/address.dart';
import '../../models/paginated_data.dart';
import '../../models/search_query.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/action_guard_mixin.dart';
import '../../utils/common.dart';
import '../../utils/deal.dart';
import '../../utils/dialog.dart';
import '../../utils/location.dart';
import '../../utils/network.dart';
import '../../utils/market_search_history.dart';
import '../../utils/order_route_helper.dart';
import '../../utils/toast.dart';
import '../../services/local_storage.dart';
import '../../widgets/mystery_grid_card.dart';
import '../../widgets/network_aware.dart';
import '../../widgets/screen/view_mystery_screen.dart';
import '../authentication/authentication_screen.dart';
import '../home/widgets/component/deal_grid.dart';
import '../home/widgets/component/deal_list.dart';
import '../../widgets/screen/view_order_screen.dart';

import '../order/apis/mystery_api.dart';
import '../order/apis/mystery_favorites_api.dart';
import '../user_profile/deal_record/partner_details_screen.dart';
import '../user_profile/deal_record/post_mystery_screen.dart';
import '../user_profile/widgets/mystery_deal_record.dart';
import 'enums/distance_filter_option.dart';
import 'enums/sorting_option.dart';
import 'search_result_map_screen.dart';
import 'enums/search_type.dart';
import 'widgets/search_filter_panel.dart';
import 'widgets/search_user_list_tile.dart';
import '../../widgets/keyword_box.dart';

GetIt _getIt = GetIt.instance;

class SearchResultScreen extends StatefulWidget {
  const SearchResultScreen({
    super.key,
    required this.query,
    this.onQueryChanged,
    this.onWillPop,
    this.onFilter,
    this.type = SearchType.deal,
    this.onTypeChanged,
    this.initialFiltersExpanded = false,
  });
  final SearchType type;
  final SearchQuery query;
  /// 进入页后自动展开筛选（如首页「搜索」按钮直达筛选）。
  final bool initialFiltersExpanded;
  final void Function(SortingOption option, SortingOrder ordering)?
  onQueryChanged;
  final void Function(SearchType type)?
  onTypeChanged;
  final void Function()? onWillPop;
  final void Function(SearchType searchType)? onFilter;

  @override
  State<SearchResultScreen> createState() => _SearchResultScreenState();
}

class _SearchResultScreenState extends State<SearchResultScreen>
    with ActionGuardMixin, SingleTickerProviderStateMixin {

  static const double _bottomPreloadThreshold = 800;

  static const _categoryPageTypes = <SearchType>[
    SearchType.all,
    SearchType.service,
    SearchType.deal,
    SearchType.mystery,
    SearchType.speed,
    SearchType.user,
  ];

  double? myLat;
  double? myLng;
  final User _user = _getIt.get<User>();
  TabController? _categoryTabController;
  int _page = 1;
  int _searchEpoch = 0;
  final List<dynamic> _orders = [];
  final List<SearchUserResult> _searchUsers = [];
  PaginatedData<List<dynamic>>? _response;
  late SearchQuery _query;
  bool _isFetching = false;
  late SearchType _currentType;
  final Map<SearchType, RefreshController> _refreshControllers = {};
  final Map<SearchType, ScrollController> _scrollControllers = {};
  bool listView = false;

  RefreshController _refreshFor(SearchType type) =>
      _refreshControllers.putIfAbsent(
        type,
            () => RefreshController(initialRefresh: false),
      );

  ScrollController _scrollFor(SearchType type) =>
      _scrollControllers.putIfAbsent(type, () {
        final controller = ScrollController();
        controller.addListener(() => _handleScrollUpdate(type));
        return controller;
      });

  bool canScroll = true;
  bool? _hasOrdersWithAddressInFullResult;
  late final TextEditingController _keywordController;
  final FocusNode _keywordFocusNode = FocusNode();
  bool _filtersExpanded = false;
  /// 展开筛选时记下查询签名，收起时仅在有改动才重新请求。
  String? _filterQuerySignatureAtOpen;
  bool _filterTabChangedWhileOpen = false;
  final GlobalKey<SearchFilterPanelState> _filterPanelKey =
  GlobalKey<SearchFilterPanelState>();

  TabController get _tabs {
    _ensureCategoryTabController();
    return _categoryTabController!;
  }

  void _ensureCategoryTabController() {
    if (_categoryTabController != null &&
        _categoryTabController!.length == _categoryPageTypes.length) {
      return;
    }
    _categoryTabController?.removeListener(_onCategoryTabControllerChanged);
    _categoryTabController?.dispose();
    final initialPage = _categoryPageTypes.indexOf(_currentType);
    _categoryTabController = TabController(
      length: _categoryPageTypes.length,
      vsync: this,
      initialIndex: initialPage >= 0 ? initialPage : 0,
    );
    _categoryTabController!.addListener(_onCategoryTabControllerChanged);
  }

  String _searchQuerySignature(SearchQuery q) {
    final merged = _currentType == SearchType.user
        ? _freshQueryForUserTab()
        : q.copyWith(keyword: Optional(_keywordController.text.trim()));
    final map = merged.toQuery();
    final keys = map.keys.toList()..sort();
    return keys.map((k) => '$k=${map[k]}').join('&');
  }

  void _openFilters() {
    _filterQuerySignatureAtOpen = _searchQuerySignature(_query);
    _filterTabChangedWhileOpen = false;
    setState(() => _filtersExpanded = true);
  }

  /// 收起筛选：未改条件则不重新加载列表。
  void _collapseFilters() {
    _filterPanelKey.currentState?.commitToParent();
    final signatureAtOpen = _filterQuerySignatureAtOpen;
    final changed = signatureAtOpen != null &&
        _searchQuerySignature(_query) != signatureAtOpen;
    final tabChanged = _filterTabChangedWhileOpen;
    setState(() {
      _filtersExpanded = false;
      _filterQuerySignatureAtOpen = null;
      _filterTabChangedWhileOpen = false;
    });
    if (changed || tabChanged) {
      _refreshResults();
    }
  }

  void _bumpRandomSeedForSearch() {
    if (_currentType == SearchType.user) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    if (_currentType == SearchType.mystery ||
        _currentType == SearchType.service) {
      Global.globalSeed = now;
    } else {
      Global.globalDealSeed = now;
    }
  }

  int _randomSeedForSearchType(SearchType type) {
    if (type == SearchType.mystery || type == SearchType.service) {
      return Global.globalSeed;
    }
    return Global.globalDealSeed;
  }

  Future<void> _refreshResults() async {
    final keyword = _keywordController.text.trim();
    if (keyword.isNotEmpty) {
      await MarketSearchHistory.addRecent(
        GetIt.instance.get<LocalStorage>(),
        keyword,
      );
    }
    if (!mounted) return;
    if (_currentType == SearchType.user) {
      _query = _freshQueryForUserTab();
    } else {
      _query = _query.copyWith(
        keyword: Optional(keyword),
      );
    }
    _searchEpoch++;
    setState(() {
      _orders.clear();
      _searchUsers.clear();
      _page = 1;
      _isFetching = false;
    });
    _bumpRandomSeedForSearch();
    context.loaderOverlay.show();
    _search();
  }

  void _clearDistanceSortIfUnsupported(SearchType type) {
    if (type == SearchType.deal ||
        type == SearchType.all ||
        type == SearchType.speed) {
      return;
    }
    if (!_query.needsUserPosition) {
      return;
    }
    for (final key in _query.sortingOptions!.keys) {
      _query.sortingOptions![key] = SortingOrder.none;
    }
    _query = _query.copyWith(
      position: Optional(null),
      distanceFilter: Optional(DistanceFilterOption.none),
    );
  }

  /// 用户 Tab 仅按顶栏关键字搜用户，不沿用订单类筛选条件。
  SearchQuery _freshQueryForUserTab() {
    final kw = _keywordController.text.trim();
    return SearchQuery(
      radius: 0,
      sortingOptions: Map.fromIterable(
        SortingOption.values,
        value: (_) => SortingOrder.none,
      ),
      keyword: kw.isEmpty ? null : kw,
    );
  }

  void _applyTabSpecificQuery(SearchType type) {
    final prev = _currentType;
    if (type == SearchType.user) {
      _query = _freshQueryForUserTab();
      return;
    }
    if (type == SearchType.speed) {
      _query = _query.copyWith(
        speedOnly: Optional(false),
        promoteOnly: Optional(true),
      );
      return;
    }
    if (type == SearchType.service || type == SearchType.mystery) {
      _query = _query.copyWith(
        speedOnly: Optional(false),
        promoteOnly: Optional(false),
        radius: Optional(0.0),
      );
      return;
    }
    if ((type == SearchType.deal || type == SearchType.all) &&
        prev == SearchType.speed) {
      _query = _query.copyWith(
        speedOnly: Optional(false),
        promoteOnly: Optional(false),
      );
    }
  }

  void _stripDealOnlySearchParams(Map<String, String?> query) {
    query.remove('sort_distance');
    query.remove('pos_lat');
    query.remove('pos_lng');
    query.remove('radius');
    query.remove('speed');
  }

  bool _needsPositionForSearch() {
    if (_query.needsUserPosition) return true;
    return (_query.sortingOptions?[SortingOption.distance] ?? SortingOrder.none) !=
        SortingOrder.none;
  }

  /// 未选地区时带 show_any（全香港范围 + 任何位置）；筛选里主动选区域则不带。
  bool get _includeShowAnyLocation =>
      _query.address == null || _query.address!.isEmpty;

  bool _applySearchResults({
    required int epoch,
    required SearchType type,
    required PaginatedData<List<dynamic>> response,
    required List<dynamic> items,
  }) {
    if (!mounted || epoch != _searchEpoch || type != _currentType) {
      return false;
    }
    _response = response;
    _orders.addAll(items);
    return true;
  }

  PaginatedData<List<dynamic>> _mysteryResponseAsDynamic(
      PaginatedData<List<MysteryDeal>> source,
      ) {
    return PaginatedData<List<dynamic>>(
      data: source.data,
      firstPageUrl: source.firstPageUrl,
      lastPageUrl: source.lastPageUrl,
      prevPageUrl: source.prevPageUrl,
      nextPageUrl: source.nextPageUrl,
      from: source.from,
      to: source.to,
      total: source.total,
      currentPage: source.currentPage,
      lastPage: source.lastPage,
      hasOrdersWithAddress: source.hasOrdersWithAddress,
    );
  }

  void _selectCategoryTab(SearchType type, {bool fromSwipe = false}) {
    if (type == _currentType && !_filtersExpanded) return;
    final tabChangedWhileFilterOpen =
        _filtersExpanded && type != _currentType;
    final pageIndex = _categoryPageTypes.indexOf(type);
    if (!fromSwipe && pageIndex >= 0 && _tabs.index != pageIndex) {
      _tabs.animateTo(pageIndex);
    }
    _clearDistanceSortIfUnsupported(type);
    _applyTabSpecificQuery(type);
    _searchEpoch++;
    setState(() {
      _filtersExpanded = type == SearchType.user ? false : _filtersExpanded;
      if (tabChangedWhileFilterOpen) {
        _filterTabChangedWhileOpen = true;
      }
      _currentType = type;
      _orders.clear();
      _searchUsers.clear();
      _page = 1;
    });
    if (_filtersExpanded) {
      _filterPanelKey.currentState?.onSearchTypeChanged(type);
    }
    if (pageIndex >= 0) {
      _scrollCategoryTabIntoView(pageIndex);
    }
    widget.onTypeChanged?.call(type);
    context.loaderOverlay.show();
    _search();
  }

  void _onCategoryTabControllerChanged() {
    final controller = _categoryTabController;
    if (controller == null || controller.indexIsChanging) return;
    final type = _categoryPageTypes[controller.index];
    if (type == _currentType && !_filtersExpanded) return;
    _selectCategoryTab(type, fromSwipe: true);
  }

  void _scrollCategoryTabIntoView(int tabBarIndex) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final key = _categoryTabKeys[tabBarIndex];
      final ctx = key.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(
          ctx,
          alignment: 0.5,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
        );
      }
    });
  }

  final List<GlobalKey> _categoryTabKeys =
  List<GlobalKey>.generate(6, (_) => GlobalKey());

  void _onAllTabTap() {
    _selectCategoryTab(SearchType.all);
  }

  void _onFilterTap() {
    if (_currentType == SearchType.user) return;
    if (_filtersExpanded) {
      _collapseFilters();
    } else {
      _openFilters();
    }
  }

  PresetAddress? _filterAddressFromQuery() {
    final rawAddress = _query.address;
    if (rawAddress == null || rawAddress.isEmpty) return null;
    try {
      return PresetAddress.fromJson(Map<String, dynamic>.from(rawAddress));
    } catch (_) {
      return null;
    }
  }

  /// 顶栏类型切换与无结果空态「切换至其他类别」按钮共用。
  void _switchSearchType(SearchType newValue) {
    _selectCategoryTab(newValue);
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
        case SearchType.mystery:
          return [
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.deal),
              child: Text(l10n.searchTypeAcceptTime, style: labelStyle),
            ),
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.service),
              child: Text(l10n.buyTime2, style: labelStyle),
            ),
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.speed),
              child: Text(l10n.searchTabSpeed, style: labelStyle),
            ),
          ];
        case SearchType.speed:
          return [
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.deal),
              child: Text(l10n.searchTypeAcceptTime, style: labelStyle),
            ),
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.service),
              child: Text(l10n.buyTime2, style: labelStyle),
            ),
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.mystery),
              child: Text(l10n.playMystery, style: labelStyle),
            ),
          ];
        case SearchType.all:
          return [
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.deal),
              child: Text(l10n.searchTypeAcceptTime, style: labelStyle),
            ),
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.service),
              child: Text(l10n.buyTime2, style: labelStyle),
            ),
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.mystery),
              child: Text(l10n.playMystery, style: labelStyle),
            ),
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.speed),
              child: Text(l10n.searchTabSpeed, style: labelStyle),
            ),
          ];
        case SearchType.deal:
          return [
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.service),
              child: Text(l10n.buyTime2, style: labelStyle),
            ),
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.mystery),
              child: Text(l10n.playMystery, style: labelStyle),
            ),
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.speed),
              child: Text(l10n.searchTabSpeed, style: labelStyle),
            ),
          ];
        case SearchType.service:
          return [
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.deal),
              child: Text(l10n.searchTypeAcceptTime, style: labelStyle),
            ),
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.mystery),
              child: Text(l10n.playMystery, style: labelStyle),
            ),
            FilledButton(
              style: btnStyle,
              onPressed: () => _switchSearchType(SearchType.speed),
              child: Text(l10n.searchTabSpeed, style: labelStyle),
            ),
          ];
        case SearchType.user:
          return const [];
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
    if (_currentType == SearchType.user) return 0;
    var count = 0;
    if (_query.keyword != null && _query.keyword!.isNotEmpty) count += 1;
    if (_query.address != null && _query.address!.isNotEmpty) count += 1;
    if ((_currentType == SearchType.deal ||
        _currentType == SearchType.all ||
        _currentType == SearchType.speed) &&
        _query.radius != null &&
        _query.radius! > 0) {
      count += 1;
    }
    if ((_currentType == SearchType.deal ||
        _currentType == SearchType.all ||
        _currentType == SearchType.speed) &&
        _query.distanceFilter != DistanceFilterOption.none) {
      count += 1;
    }
    if (_query.priceRange != null) count += 1;
    if (_query.tags != null && _query.tags!.isNotEmpty) count += 1;
    if (_query.publisherTitleId != null) count += 1;
    if (_query.publisherAgeRange != null) count += 1;
    if (_query.dealCategoryId != null) count += 1;
    if (_query.speedOnly) count += 1;
    if (_query.promoteOnly && _currentType != SearchType.speed) count += 1;
    return count;
  }

  /// 当前页任务单里带经纬度的条目（全部 Tab 也可能含 Order，用于地图按钮）
  List<Order> get _ordersWithAddress {
    if (_currentType != SearchType.deal &&
        _currentType != SearchType.all &&
        _currentType != SearchType.speed) {
      return [];
    }
    return _orders
        .whereType<Order>()
        .where((o) =>
    o.address?.latitude != null && o.address?.longitude != null)
        .toList();
  }

  bool get _showMapButton =>
      (_currentType == SearchType.deal ||
          _currentType == SearchType.all ||
          _currentType == SearchType.speed) &&
          (_ordersWithAddress.isNotEmpty ||
              _hasOrdersWithAddressInFullResult == true);

  /// 用當前搜尋條件拉取所有分頁，篩出帶地址的任務訂單，供地圖顯示
  Future<List<Order>> _fetchAllOrdersForMap() async {
    if (_currentType != SearchType.deal &&
        _currentType != SearchType.all &&
        _currentType != SearchType.speed) {
      return [];
    }
    Map<String, String?> query;
    try {
      if (_needsPositionForSearch()) {
        final pos = await getCurrentPosition();
        if (pos == null) return _ordersWithAddress;
        query = _query.copyWith(position: Optional(pos)).toQuery();
      } else {
        query = _query.toQuery();
      }
    } catch (_) {
      query = _query.toQuery();
    }
    if (_user.isLoggedIn) query['user_id'] = _user.id!.toString();
    query['filter_post'] = '0';
    if (_includeShowAnyLocation) {
      query['show_any'] = '1';
    }

    try {
      final list = await Order.searchForMap(query: query);
      return list.isNotEmpty ? list : _ordersWithAddress;
    } catch (_) {
      return _ordersWithAddress;
    }
  }

  Future<Map<String, String?>> _buildSearchQueryMap({
    bool applyDealDistanceSort = false,
  }) async {
    var queryModel = _query;
    if (applyDealDistanceSort && _needsPositionForSearch()) {
      queryModel =
          queryModel.copyWith(position: Optional(await getCurrentPosition()));
    }
    Map<String, String?> query = queryModel.toQuery();
    if (_user.isLoggedIn) {
      query['user_id'] = _user.id!.toString();
    }
    return query;
  }

  Future<void> _search() async {
    if (_isFetching) return;
    final epoch = _searchEpoch;
    final searchType = _currentType;
    if (_currentType == SearchType.user) {
      final keyword = _keywordController.text.trim();
      if (keyword.isEmpty) {
        setState(() {
          _isFetching = false;
          _searchUsers.clear();
          _response = null;
          _page = 1;
        });
        context.loaderOverlay.hide();
        _refreshFor(SearchType.user).refreshCompleted(resetFooterState: true);
        return;
      }
      _isFetching = true;
      if (_page > 1 && mounted) setState(() {});
      try {
        final query = <String, String?>{
          'keywords': keyword,
          'page': _page.toString(),
        };
        final response = await User.searchUsers(query: query);
        _response = response;
        if (response != null) {
          _searchUsers.addAll(response.data);
        }
        setState(() => _page++);
        final refresh = _refreshFor(SearchType.user);
        if (_response == null || !_response!.hasNextPage()) {
          refresh.loadNoData();
        } else {
          refresh.loadComplete();
        }
        await Future.delayed(const Duration(milliseconds: 50));
        if (epoch == _searchEpoch && searchType == _currentType) {
          _handleScrollUpdate(searchType);
        }
      } on InternetConnectionException catch (_) {
        // Handled by NetworkAware
      } catch (e, s) {
        GetIt.instance
            .get<Logger>()
            .e('Failed to search users.', error: e, stackTrace: s);
        if (mounted) AppToast.warn(L10n.of(context)!.failedToSearch);
      } finally {
        if (mounted) {
          context.loaderOverlay.hide();
          setState(() => _isFetching = false);
        }
      }
      return;
    }
    _isFetching = true;
    if (_page > 1 && mounted) setState(() {});
    if (_page == 1) _hasOrdersWithAddressInFullResult = null;
    PaginatedData<List<dynamic>>? response;
    try {
      final query = await _buildSearchQueryMap(
        applyDealDistanceSort: searchType == SearchType.deal ||
            searchType == SearchType.all ||
            searchType == SearchType.speed,
      );
      query['random_seed'] = _randomSeedForSearchType(searchType).toString();
      if (kDebugMode) {
        GetIt.instance.get<Logger>().d('Search query ($searchType): $query');
      }
      if (epoch != _searchEpoch || searchType != _currentType) return;
      final paging = <String, String>{
        'page': _page.toString(),
        'filter_post': '0',
      };
      if (_includeShowAnyLocation) {
        paging['show_any'] = '1';
      }

      if (searchType == SearchType.all || searchType == SearchType.speed) {
        // 王牌区与全部：合并接任务 + 买服务 + 盲盒（promote_only 由 SearchQuery 带上）
        final allResponse = await Order.searchAll(
          query: Map<String, String?>.from(query)..addAll(paging),
        );
        if (epoch != _searchEpoch || searchType != _currentType) return;
        if (allResponse != null) {
          _applySearchResults(
            epoch: epoch,
            type: searchType,
            response: allResponse,
            items: allResponse.data,
          );
          if (_page == 1) {
            _hasOrdersWithAddressInFullResult = allResponse.hasOrdersWithAddress;
          }
        }
      } else if (searchType == SearchType.deal) {
        final dealQuery = Map<String, String?>.from(query)..addAll(paging);
        response = await Order.search(query: dealQuery);
        if (epoch != _searchEpoch || searchType != _currentType) return;
        if (response != null) {
          _applySearchResults(
            epoch: epoch,
            type: searchType,
            response: response,
            items: response.data,
          );
          if (_page == 1) {
            _hasOrdersWithAddressInFullResult = response.hasOrdersWithAddress;
          }
        }
      } else {
        final mysteryQuery = Map<String, String?>.from(query)..addAll(paging);
        _stripDealOnlySearchParams(mysteryQuery);
        mysteryQuery['is_mystery'] = searchType == SearchType.mystery ? '1' : '0';
        final mysteryResponse = await MysteryApi.search(query: mysteryQuery);
        if (epoch != _searchEpoch || searchType != _currentType) return;
        if (mysteryResponse != null) {
          _applySearchResults(
            epoch: epoch,
            type: searchType,
            response: _mysteryResponseAsDynamic(mysteryResponse),
            items: mysteryResponse.data,
          );
        }
      }

      if (epoch != _searchEpoch || searchType != _currentType) return;
      setState(() {
        _page++;
        _isFetching = false;
      });
      final refresh = _refreshFor(searchType);
      if (_response == null || !_response!.hasNextPage()) {
        refresh.loadNoData();
      } else {
        refresh.loadComplete();
      }
      // Wait for scroll controller to get the max extent of the page
      await Future.delayed(const Duration(milliseconds: 50));
      if (epoch == _searchEpoch && searchType == _currentType) {
        _handleScrollUpdate(searchType);
      }
    } on InternetConnectionException catch (_) {
      // Handled by NetworkAware
    } on LocationDisabledException {
      if (mounted) locationServiceDisabledDialog(context);
    } on LocationPermException {
      if (mounted) AppToast.alert(L10n.of(context)!.locationDenied);
    } on TimeoutException {
      if (mounted) AppToast.warn(L10n.of(context)!.failedToSearch);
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
    _bumpRandomSeedForSearch();
    _searchEpoch++;
    setState(() {
      _orders.clear();
      _searchUsers.clear();
      _page = 1;
      _isFetching = false;
    });
    await _search();
    _refreshFor(_currentType).refreshCompleted(resetFooterState: true);
  }

  @override
  void initState() {
    super.initState();
    _currentType = widget.type;
    _query = widget.query;
    _applyTabSpecificQuery(_currentType);
    final initialPage = _categoryPageTypes.indexOf(_currentType);
    _ensureCategoryTabController();
    _keywordController =
        TextEditingController(text: widget.query.keyword ?? '');
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (initialPage >= 0) {
        _scrollCategoryTabIntoView(initialPage);
      }
      context.loaderOverlay.show();
      await _search();
      if (!mounted) return;
      if (widget.initialFiltersExpanded && _currentType != SearchType.user) {
        _openFilters();
      }
    });
  }

  @override
  void dispose() {
    _categoryTabController?.removeListener(_onCategoryTabControllerChanged);
    _categoryTabController?.dispose();
    for (final c in _refreshControllers.values) {
      c.dispose();
    }
    for (final c in _scrollControllers.values) {
      c.dispose();
    }
    _keywordController.dispose();
    _keywordFocusNode.dispose();
    super.dispose();
  }

  bool get _hasMorePages => _response?.hasNextPage() ?? false;

  bool get _isLoadingMore => _isFetching && _page > 1;

  void _handleScrollUpdate(SearchType type) {
    final scroll = _scrollFor(type);
    final nextCanScroll =
        scroll.hasClients && scroll.position.maxScrollExtent > 0;
    if (nextCanScroll != canScroll && type == _currentType) {
      setState(() => canScroll = nextCanScroll);
    } else if (type != _currentType) {
      canScroll = nextCanScroll;
    }
    _tryPreloadNextPage(type);
  }

  void _tryPreloadNextPage(SearchType type) {
    if (type != _currentType || _isFetching || !_hasMorePages) return;
    final scroll = _scrollControllers[type];
    if (scroll == null || !scroll.hasClients) return;
    final position = scroll.position;
    // 内容未铺满一屏时继续加载，避免短列表无法触发触底
    if (position.maxScrollExtent <= 0) {
      unawaited(_search());
      return;
    }
    if (position.pixels >=
        position.maxScrollExtent - _bottomPreloadThreshold) {
      unawaited(_search());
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

  Future<void> _openMapView() async {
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
  }

  Widget _buildMapViewAction() {
    final l10n = L10n.of(context)!;
    return IconButton(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
      onPressed: _openMapView,
      icon: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.pin_drop_outlined, color: AppColor.title, size: 22),
          const SizedBox(height: 2),
          Text(
            l10n.mapView,
            style: TextStyle(
              color: AppColor.title,
              fontSize: 10,
              fontWeight: FontWeight.w500,
              height: 1.05,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildViewModeAction() {
    return Padding(
      padding: const EdgeInsets.only(right: 4),
      child: IconButton(
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
        onPressed: () => setState(() => listView = !listView),
        icon: Icon(
          listView ? Symbols.grid_view : Symbols.format_list_bulleted,
          color: AppColor.primary,
          size: 25,
        ),
      ),
    );
  }

  Widget _buildXhsSearchRow() {
    final l10n = L10n.of(context)!;
    final showOrderActions = _currentType != SearchType.user;
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, size: 20),
            color: AppColor.title,
            onPressed: () {
              widget.onWillPop?.call();
              Navigator.of(context).pop();
            },
          ),
          Expanded(
            child: SizedBox(
              height: 40,
              child: KeywordBox(
                minListHeight: 40,
                maxListHeight: 160,
                textEditingController: _keywordController,
                focusNode: _keywordFocusNode,
                hintText: l10n.findSomeGoodStuff,
                enableRecentSearch: true,
                onSubmitted: (_) => _refreshResults(),
              ),
            ),
          ),
          if (showOrderActions) ...[
            if (_showMapButton) _buildMapViewAction(),
            _buildViewModeAction(),
          ],
        ],
      ),
    );
  }

  Widget _categoryTab({
    required String label,
    required bool selected,
    VoidCallback? onTap,
    Key? tabKey,
  }) {
    return GestureDetector(
      key: tabKey,
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(10, _categoryTabTextTop, 10, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              height: _categoryTabTextLineHeight,
              child: Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 15,
                    height: 1.2,
                    fontWeight:
                    selected ? FontWeight.w600 : FontWeight.normal,
                    color:
                    selected ? AppColor.secondary : AppColor.paragraph,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Container(
              height: 2,
              width: selected ? 24 : 0,
              decoration: BoxDecoration(
                color: AppColor.secondary,
                borderRadius: BorderRadius.circular(1),
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const double _categoryTabTextTop = 10;
  static const double _categoryTabTextLineHeight = 18;

  Widget _buildFilterAction() {
    final hasFilters = _filterCount() > 0;
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: _onFilterTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, _categoryTabTextTop, 6, 0),
          child: SizedBox(
            height: _categoryTabTextLineHeight,
            child: Icon(
              Icons.tune,
              size: 20,
              color: hasFilters ? AppColor.secondary : AppColor.paragraph,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryTabs() {
    final l10n = L10n.of(context)!;
    final showFilter = _currentType != SearchType.user;
    final tabs = <Widget>[
      _categoryTab(
        tabKey: _categoryTabKeys[0],
        label: l10n.all,
        selected: _currentType == SearchType.all,
        onTap: _onAllTabTap,
      ),
      _categoryTab(
        tabKey: _categoryTabKeys[1],
        label: l10n.buyTime2,
        selected: _currentType == SearchType.service,
        onTap: () => _selectCategoryTab(SearchType.service),
      ),
      _categoryTab(
        tabKey: _categoryTabKeys[2],
        label: l10n.searchTypeAcceptTime,
        selected: _currentType == SearchType.deal,
        onTap: () => _selectCategoryTab(SearchType.deal),
      ),
      _categoryTab(
        tabKey: _categoryTabKeys[3],
        label: l10n.playMystery,
        selected: _currentType == SearchType.mystery,
        onTap: () => _selectCategoryTab(SearchType.mystery),
      ),
      _categoryTab(
        tabKey: _categoryTabKeys[4],
        label: l10n.searchTabSpeed,
        selected: _currentType == SearchType.speed,
        onTap: () => _selectCategoryTab(SearchType.speed),
      ),
      _categoryTab(
        tabKey: _categoryTabKeys[5],
        label: l10n.searchUser,
        selected: _currentType == SearchType.user,
        onTap: () => _selectCategoryTab(SearchType.user),
      ),
    ];

    return Container(
      color: Colors.white,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showFilter) _buildFilterAction(),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.only(right: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: tabs,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryPage(SearchType type) {
    if (type != _currentType) {
      return const ColoredBox(color: Color(0xFFF7F7F7));
    }
    return _buildResultsBody();
  }

  Future<void> _openUserProfile(SearchUserResult user) async {
    if(!_user.isMembership){
      await OrderRouteHelper.navigateToTimeTradingRegistration(context);
      return;
    }
    if(!_user.isLoggedIn){
      await pushScreen(context, AuthenticationScreen());
      return;
    }
    context.loaderOverlay.show();
    try {
      final partner = await Partner.fetchPartnerById(user.id);
      if (!mounted || partner == null) return;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (context) => PartnerDetailsScreen(
            partner: partner,
            isUser: _user.id != null && partner.id == _user.id,
          ),
        ),
      );
    } finally {
      if (mounted) context.loaderOverlay.hide();
    }
  }

  /// 空态垂直居中；不受键盘顶起（见 [Scaffold.resizeToAvoidBottomInset]）。
  Widget _buildCenteredEmptyState({required Widget child}) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return SingleChildScrollView(
          physics: const ClampingScrollPhysics(),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: child,
              ),
            ),
          ),
        );
      },
    );
  }

  TextStyle get _emptyStateTextStyle => TextStyle(
    color: AppColor.paragraph,
    fontSize: 15,
    height: 1.45,
  );

  Widget _buildKeywordSearchEmpty({
    required String keyword,
    required IconData icon,
    required String message,
  }) {
    return _buildCenteredEmptyState(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 56,
            color: AppColor.paragraph.withValues(alpha: 0.35),
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: _emptyStateTextStyle,
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSearchEmpty() {
    final l10n = L10n.of(context)!;
    final keyword = _keywordController.text.trim();

    if (_currentType == SearchType.all) {
      if (keyword.isEmpty) {
        return _buildCenteredEmptyState(
          child: Text(
            l10n.noResult,
            textAlign: TextAlign.center,
            style: _emptyStateTextStyle,
          ),
        );
      }
      return _buildKeywordSearchEmpty(
        keyword: keyword,
        icon: Icons.search_off_outlined,
        message: l10n.searchResultEmptyForKeyword(keyword),
      );
    }

    return _buildCenteredEmptyState(child: _buildEmptySearchTryOtherTypes());
  }

  Widget _buildUserSearchEmpty() {
    final l10n = L10n.of(context)!;
    final keyword = _keywordController.text.trim();
    return _buildKeywordSearchEmpty(
      keyword: keyword,
      icon: Icons.person_search_outlined,
      message: l10n.searchUserEmptyForKeyword(keyword),
    );
  }

  Widget _buildUserSearchBody() {
    final l10n = L10n.of(context)!;
    final keyword = _keywordController.text.trim();
    if (keyword.isEmpty && !_isFetching) {
      return _buildCenteredEmptyState(
        child: Text(
          l10n.keywordEmpty,
          textAlign: TextAlign.center,
          style: _emptyStateTextStyle,
        ),
      );
    }
    if (_searchUsers.isEmpty && !_isFetching) {
      return _buildUserSearchEmpty();
    }
    return ScrollConfiguration(
      behavior: DisableScrollGlow(),
      child: StreamProvider<NetworkStatus>(
        create: (context) => NetworkStatusService.instance.networkStream,
        initialData: NetworkStatus.online,
        child: NetworkAware(
          onlineChild: SmartRefresher(
            enablePullDown: true,
            enablePullUp: false,
            onRefresh: _refresh,
            controller: _refreshFor(SearchType.user),
            child: ListView.separated(
              controller: _scrollFor(SearchType.user),
              itemCount: _searchUsers.length + (_isLoadingMore ? 1 : 0),
              separatorBuilder: (_, __) => Divider(
                height: 1,
                thickness: 1,
                color: AppColor.paragraph.withValues(alpha: 0.12),
                indent: 68,
              ),
              itemBuilder: (context, index) {
                if (index >= _searchUsers.length) {
                  return _buildBottomLoadingIndicator();
                }
                final user = _searchUsers[index];
                return SearchUserListTile(
                  user: user,
                  onTap: () => _openUserProfile(user),
                );
              },
            ),
          ),
          offlineChild: Container(),
        ),
      ),
    );
  }

  Widget _buildResultsBody() {
    if (_currentType == SearchType.user) {
      return _buildUserSearchBody();
    }
    if (_orders.isEmpty && !_isFetching) {
      return _buildOrderSearchEmpty();
    }
    return ScrollConfiguration(
      behavior: DisableScrollGlow(),
      child: StreamProvider<NetworkStatus>(
        create: (context) => NetworkStatusService.instance.networkStream,
        initialData: NetworkStatus.online,
        child: NetworkAware(
          onlineChild: SmartRefresher(
            enablePullDown: true,
            enablePullUp: false,
            onRefresh: _refresh,
            controller: _refreshFor(_currentType),
            child: listView
                ? _buildListView(_currentType)
                : _buildGridView(_currentType),
          ),
          offlineChild: Container(),
        ),
      ),
    );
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

  Widget _buildListView(SearchType type) {
    final showBottomLoader = type == _currentType && _isLoadingMore;
    return ListView.builder(
      controller: _scrollFor(type),
      itemCount: _orders.length + (showBottomLoader ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= _orders.length) {
          return _buildBottomLoadingIndicator();
        }
        return _buildOrderItem(index);
      },
    );
  }

  Widget _buildGridView(SearchType type) {
    final showBottomLoader = type == _currentType && _isLoadingMore;
    return CustomScrollView(
      controller: _scrollFor(type),
      slivers: [
        SliverMasonryGrid.count(
          crossAxisCount: 2,
          childCount: _orders.length,
          itemBuilder: (context, index) => _buildOrderItem(index),
        ),
        if (showBottomLoader)
          SliverToBoxAdapter(child: _buildBottomLoadingIndicator()),
      ],
    );
  }

  Widget _buildOrderItem(int index) {
    final item = _orders[index];
    if (item is Order) {
      final order = item;
      final isOwner = order.owner?.id == _user.id;
      final apply = applied(order.applicantsId, _user.id);
      final cancelledDeal = cannotApply(
        order.cancelRecord,
        order.cancelApplicantsId,
        _user.id,
      );
      final onTap = () async {
        try {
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
        } finally {
          if (context.mounted) context.loaderOverlay.hide();
        }
      };
      if (listView) {
        return DealList(order: order, onTap: onTap);
      }
      return DealGrid(order: order, onTap: onTap);
    }
    final mystery = item as MysteryDeal;
    if (listView) {
      return MysteryDealRecord(
        deal: mystery,
        onTap: () => _mysteryOnTap(mystery),
        showBorder: true,
      );
    }
    return MysteryGridCard(
      deal: mystery,
      onTap: () => _mysteryOnTap(mystery),
    );
  }

  @override
  Widget build(BuildContext context) {
    _ensureCategoryTabController();
    return CustomWillPopScope(
      onWillPop: () async {
        widget.onWillPop?.call();
        return true;
      },
      child: Scaffold(
        resizeToAvoidBottomInset: false,
        backgroundColor: const Color(0xFFF7F7F7),
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildXhsSearchRow(),
              _buildCategoryTabs(),
              Expanded(
                child: Stack(
                  children: [
                    TabBarView(
                      controller: _tabs,
                      physics: _filtersExpanded
                          ? const NeverScrollableScrollPhysics()
                          : const PageScrollPhysics(),
                      children: _categoryPageTypes
                          .map(_buildCategoryPage)
                          .toList(),
                    ),
                    if (_filtersExpanded) ...[
                      Positioned.fill(
                        child: GestureDetector(
                          onTap: _collapseFilters,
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
                        child: Material(
                          elevation: 8,
                          color: Colors.white,
                          child: SearchFilterPanel(
                            key: _filterPanelKey,
                            query: _query,
                            searchType: _currentType,
                            initialTags: _query.tags,
                            initialAddress: _filterAddressFromQuery(),
                            onQueryChanged: (q) {
                              setState(() => _query = q);
                            },
                            onCollapse: _collapseFilters,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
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
