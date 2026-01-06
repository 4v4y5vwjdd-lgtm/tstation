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
import '../../enums/network_status.dart';
import '../../enums/sorting_order.dart';
import '../../exceptions/location_disabled_exception.dart';
import '../../exceptions/no_internet_exception.dart';
import '../../l10n/l10n.dart';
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
import '../../utils/network.dart';
import '../../utils/package.dart';
import '../../utils/toast.dart';
import '../../widgets/network_aware.dart';
import '../authentication/authentication_screen.dart';
import '../home/widgets/component/deal_grid.dart';
import '../home/widgets/component/deal_list.dart';
import '../../widgets/screen/view_order_screen.dart';

import '../user_profile/widgets/no_record.dart';
import 'enums/sorting_option.dart';
import 'widgets/sorting_button_group.dart';

GetIt _getIt = GetIt.instance;

class SearchResultScreen extends StatefulWidget {
  const SearchResultScreen({
    super.key,
    required this.query,
    this.onQueryChanged,
    this.onWillPop,
    this.onFilter,
  });

  final SearchQuery query;
  final void Function(SortingOption option, SortingOrder ordering)?
      onQueryChanged;
  final void Function()? onWillPop;
  final void Function()? onFilter;

  @override
  State<SearchResultScreen> createState() => _SearchResultScreenState();
}

class _SearchResultScreenState extends State<SearchResultScreen> {
  double? myLat;
  double? myLng;
  final User _user = _getIt.get<User>();

  int _page = 1;
  final List<Order> _orders = [];
  PaginatedData<List<Order>>? _response;
  late SearchQuery _query;
  bool _isFetching = false;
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
    PaginatedData<List<Order>>? response;
    try {
      if (_query.sortingOptions![SortingOption.distance] != SortingOrder.none) {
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
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      onPressed: () => widget.onFilter != null
                          ? widget.onFilter!.call()
                          : Navigator.of(context).pop(),
                      child: Text(
                        '${L10n.of(context)!.filter} ${_filterCount()}',
                        style: const TextStyle(
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.61,
                  child: SortingToggleButton(
                    values: _query.sortingOptions!,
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
                      color: AppColor.primary,
                      size: 25,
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
}
