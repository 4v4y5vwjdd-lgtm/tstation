import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;
import 'package:ribbon_widget/ribbon_widget.dart';

import '../../enums/network_status.dart';
import '../../enums/sorting_order.dart';
import '../../exceptions/location_service_exception.dart';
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
  });

  final SearchQuery query;
  final void Function(SortingOption option, SortingOrder ordering)? onQueryChanged;
  final void Function()? onWillPop;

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
  final ptr.RefreshController _refreshController = ptr.RefreshController(initialRefresh: false);
  bool listView = true;

  int _filterCount() {
    var count = 0;
    if (_query.keyword != null && _query.keyword!.isNotEmpty) count += 1;
    if (_query.googleMapId != null && _query.googleMapId!.isNotEmpty) count += 1;
    if (_query.address != null && _query.address!.isNotEmpty) count += 1;
    if (_query.radius != null && _query.radius! > 0) count += 1;
    if (_query.priceRange != null) count += 1;
    if (_query.categories != null && _query.categories!.isNotEmpty) count += 1;
    return count;
  }

  Future<void> _search({int? page}) async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<Order>>? response;
    try {
      if (_query.sortingOptions![SortingOption.distance] != SortingOrder.none) {
        _query = _query.copyWith(position: Optional(await getCurrentPosition()));
      }
      if (context.mounted) {
        response = await Order.search(
          context,
          query: _query.toQuery()
            ..addAll(
              {
                'page': (page ?? _page).toString(),
              },
            ),
        );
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
    } on InternetConnectionException catch (_) {
      // Handled by NetworkAware
    } on LocationServiceException catch (e) {
      if (context.mounted) AppToast.warn(e.msg);
    } catch (e, s) {
      GetIt.instance.get<Logger>().e('Failed to search.', error: e, stackTrace: s);
      if (context.mounted) AppToast.warn(L10n.of(context)!.failedToSearch);
    } finally {
      if (context.mounted) context.loaderOverlay.hide();
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _orders.clear();
      _page = 1;
    });
    _search();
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
        isCreatedDeals: true,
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
            floatingButtonColor: !isOwner
                ? apply || cancelledDeal
                    ? AppColor.paragraph.withOpacity(0.2)
                    : AppColor.primary
                : null,
            floatingButtonText: !isOwner
                ? apply
                    ? Text(
                        L10n.of(context)!.applied,
                        style: TextStyle(
                          color: AppColor.paragraph.withOpacity(0.5),
                          fontSize: 13,
                        ),
                      )
                    : cancelledDeal
                        ? Text(
                            L10n.of(context)!.cannotApply,
                            style: TextStyle(
                              color: AppColor.paragraph.withOpacity(0.5),
                              fontSize: 13,
                            ),
                          )
                        : Text(
                            L10n.of(context)!.apply,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 13,
                            ),
                          )
                : null,
            floatingButtonAction: !isOwner
                ? apply || cancelledDeal
                    ? null
                    : () async {
                        if (!_user.isLoggedIn) {
                          AppToast.warn(L10n.of(context)!.notLoggedIn);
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
                        );
                      }
                : null,
            btnDescription: cancelledDeal ? '*${L10n.of(context)!.cannotApplyTip}' : null,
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
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_outlined, color: Colors.white),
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
        body: _orders.isEmpty && !_isFetching
            ? NoRecord(
                customText: L10n.of(context)!.noResult,
              )
            : Column(
                children: [
                  const SizedBox(
                    height: 10,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const SizedBox(
                        width: 3,
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.2,
                        child: OutlinedButton(
                          style: ButtonStyle(
                            side: MaterialStatePropertyAll(
                              BorderSide(
                                color: AppColor.primary,
                                width: 1.0,
                                style: BorderStyle.solid,
                              ),
                            ),
                            minimumSize: MaterialStateProperty.all(
                              const Size(75, 35),
                            ),
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            padding: MaterialStateProperty.all(
                              EdgeInsets.zero,
                            ),
                          ),
                          onPressed: () => Navigator.of(context).pop(),
                          child: Text(
                            '${L10n.of(context)!.filter} ${_filterCount()}',
                            style: const TextStyle(
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.62,
                        child: SortingToggleButton(
                          values: _query.sortingOptions!,
                          onChanged: (option, ordering) {
                            widget.onQueryChanged?.call(option, ordering);
                            for (SortingOption key in _query.sortingOptions!.keys) {
                              _query.sortingOptions![key] = option == key ? ordering : SortingOrder.none;
                            }
                            setState(() {
                              _page = 1;
                            });
                            context.loaderOverlay.show();
                            _orders.clear();
                            _search();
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
                            listView ? Icons.grid_view_outlined : Icons.format_list_bulleted,
                            color: AppColor.paragraph.withOpacity(0.8),
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const Divider(
                    thickness: 1.1,
                  ),
                  Expanded(
                    child: ScrollConfiguration(
                      behavior: DisableScrollGlow(),
                      child: StreamProvider<NetworkStatus>(
                        create: (context) => NetworkStatusService.instance.myStream,
                        initialData: NetworkStatus.online,
                        child: NetworkAware(
                          onlineChild: ptr.SmartRefresher(
                            enablePullDown: true,
                            enablePullUp: true,
                            onRefresh: _refresh,
                            onLoading: _search,
                            controller: _refreshController,
                            footer: customFooter(
                              hide: (_orders.isNotEmpty && _orders.length < 4) || _isFetching,
                            ),
                            child: listView
                                ? ListView.builder(
                                    itemCount: _orders.length,
                                    itemBuilder: (context, index) {
                                      Order order = _orders[index];
                                      int priceHistoryLength = order.priceHistory.length;
                                      bool isPriceUpdated = priceHistoryLength > 1 &&
                                          order.priceHistory[priceHistoryLength - 2]['price']! < order.price;
                                      bool isOwner = order.ownerId == _user.id;
                                      bool apply = isApplying(
                                        order.applicantsId,
                                        _user.id,
                                      );
                                      bool cancelledDeal = isCancelledDeal(
                                        order.cancelApplicantsId,
                                        _user.id,
                                      );
                                      return Ribbon(
                                        /// Small length to minimize Ribbon size to make it seems like it is not rendered,
                                        /// as the plugin does not include option to hide itself
                                        farLength: isPriceUpdated ? 48 : 0.1,
                                        nearLength: 0,
                                        title: isPriceUpdated ? L10n.of(context)!.extra : '',
                                        titleStyle: TextStyle(
                                          fontSize: 12,
                                          color: AppColor.paragraph,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        color: AppColor.secondary,
                                        child: DealList(
                                          order: order,
                                          onTap: () {
                                            _itemAction(
                                              isOwner: isOwner,
                                              order: order,
                                              apply: apply,
                                              cancelledDeal: cancelledDeal,
                                            );
                                          },
                                        ),
                                      );
                                    },
                                  )
                                : GridView.builder(
                                    itemCount: _orders.length,
                                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                      crossAxisCount: 2,
                                      crossAxisSpacing: 0,
                                      mainAxisSpacing: 0,
                                      childAspectRatio: 0.48,
                                    ),
                                    itemBuilder: (context, index) {
                                      Order order = _orders[index];
                                      int priceHistoryLength = order.priceHistory.length;
                                      bool isPriceUpdated = priceHistoryLength > 1 &&
                                          order.priceHistory[priceHistoryLength - 2]['price']! < order.price;
                                      bool isOwner = order.ownerId == _user.id;
                                      bool apply = isApplying(
                                        order.applicantsId,
                                        _user.id,
                                      );
                                      bool cancelledDeal = isCancelledDeal(
                                        order.cancelApplicantsId,
                                        _user.id,
                                      );

                                      return Ribbon(
                                        /// Small length to minimize Ribbon size to make it appears that it is not rendered,
                                        /// as the plugin does not include option to hide itself
                                        farLength: isPriceUpdated ? 48 : 0.1,
                                        nearLength: 0,
                                        title: isPriceUpdated ? L10n.of(context)!.extra : '',
                                        titleStyle: TextStyle(
                                          fontSize: 12,
                                          color: AppColor.paragraph,
                                          fontWeight: FontWeight.bold,
                                        ),
                                        color: AppColor.secondary,
                                        child: DealGrid(
                                          // For drawing border
                                          index: index,
                                          length: _orders.length,
                                          order: order,
                                          onTap: () {
                                            _itemAction(
                                              isOwner: isOwner,
                                              order: order,
                                              apply: apply,
                                              cancelledDeal: cancelledDeal,
                                            );
                                          },
                                        ),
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
