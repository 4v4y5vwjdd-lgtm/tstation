import 'package:flutter/material.dart';

import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';
import 'package:ribbon_widget/ribbon_widget.dart';

import '../../config/definition.dart';
import '../../enums/network_status.dart';
import '../../enums/sorting_order.dart';
import '../../enums/supported_locale.dart';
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
import '../../utils/toast.dart';
import '../../widgets/network_aware.dart';
import '../authentication/authentication_screen.dart';
import '../home/widgets/deal_item.dart';
import '../../widgets/screen/view_order_screen.dart';

import 'enums/sorting_option.dart';
import 'widgets/sorting_button_group.dart';

GetIt _getIt = GetIt.instance;

class SearchResultScreen extends StatefulWidget {
  const SearchResultScreen({
    super.key,
    required this.query,
    this.onQueryChanged,
  });

  final SearchQuery query;
  final void Function(SortingOption option, SortingOrder ordering)? onQueryChanged;

  @override
  State<SearchResultScreen> createState() => _SearchResultScreenState();
}

class _SearchResultScreenState extends State<SearchResultScreen> {
  double? myLat;
  double? myLng;
  final _scrollController = ScrollController();
  final User _user = _getIt.get<User>();

  Future<double?> getLat() async {
    final position = await getCurrentPosition();
    return position?.latitude;
  }

  Future<double?> getLng() async {
    final position = await getCurrentPosition();
    return position?.longitude;
  }

  int _page = 1;
  List<Order> _orders = [];
  PaginatedData<List<Order>>? _response;
  late SearchQuery _query;

  int _filterCount() {
    var count = 0;
    if (_query.keyword != null && _query.keyword!.isNotEmpty) count += 1;
    if (_query.googleMapId != null && _query.googleMapId!.isNotEmpty) count += 1;
    if (_query.radius != null && _query.radius! > 0) count += 1;
    if (_query.priceRange != null) count += 1;
    if (_query.categories != null && _query.categories!.isNotEmpty) count += 1;
    return count;
  }

  Future<double> calculateDistance(double lat1, double lon1, double lat2, double lon2) async {
    double distanceInMeters = Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
    return double.parse((distanceInMeters / 1000).toStringAsFixed(3));
  }

  bool isApplying(List<Map<String, num>>? applicantsId, int? userId) {
    if (applicantsId == null) {
      return false;
    }

    return applicantsId.any((applicantId) => applicantId.containsValue(userId));
  }

  bool isCancelledDeal(List<Map<String, num>>? cancelapplicantsId, int? userId) {
    if (cancelapplicantsId == null) {
      return false;
    }

    int count = cancelapplicantsId
        .where((cancelapplicantId) => cancelapplicantId.containsKey('id') && cancelapplicantId['id'] == userId)
        .length;
    return count >= 2;
  }

  Future<PaginatedData<List<Order>>?> _search({int? page}) async {
    context.loaderOverlay.show();
    PaginatedData<List<Order>>? response;

    try {
      if (_query.sortingOptions![SortingOption.distance] != SortingOrder.none) {
        _query = _query.copyWith(position: Optional(await getCurrentPosition()));
      }

      print(
        _query.toQuery()
          ..addAll(
            {
              'limit': '5',
              'page': (page ?? _page).toString(),
              'country_code': AppLocalization.currentCountryCode,
            },
          ),
      );
      if (context.mounted) {
        response = await Order.search(
          context,
          query: _query.toQuery()
            ..addAll(
              {
                'limit': '5',
                'page': (page ?? _page).toString(),
                'country_code': AppLocalization.currentCountryCode,
              },
            ),
        );
      }
    } on InternetConnectionException catch (_) {
      if (context.mounted) {
        showNoInternetDialog(context: context);
      }
    } catch (e, s) {
      GetIt.instance.get<Logger>().e('Failed to search.', error: e, stackTrace: s);
      if (context.mounted) AppToast.warn(L10n.of(context)!.failedToSearch);
    } finally {
      if (mounted) context.loaderOverlay.hide();
    }

    return response;
  }

  Future<void> _refresh() async {
    setState(() {
      _orders.clear();
      _page = 0;
      _searchNextPage().then(
        (response) => setState(() {
          _response = response;

          if (_response != null) _orders = response!.data;
        }),
      );
    });
  }

  Future<PaginatedData<List<Order>>?> _searchNextPage() {
    _page++;
    return _search();
  }

  Future<PaginatedData<List<Order>>?> _searchFirstPage() {
    _page = 1;
    return _search();
  }

  @override
  void initState() {
    _query = widget.query;
    _searchFirstPage().then((response) => setState(() {
          _response = response;

          if (_response != null) _orders = response!.data;
        }));

    _scrollController.addListener(() {
      if (_response == null || (_response != null && !_response!.hasNextPage())) {
        return;
      }

      if (_scrollController.position.maxScrollExtent == _scrollController.offset) {
        _searchNextPage().then((response) {
          if (!mounted) return;
          setState(() {
            _response = response;

            if (_response != null) _orders.addAll(_response!.data);
          });
        });
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_outlined, color: Colors.white),
          onPressed: Navigator.of(context).pop,
        ),
        title: Text(
          L10n.of(context)!.searchResult,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
      ),
      body: _orders.isEmpty
          ? Center(
              child: Text(L10n.of(context)!.noResult),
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
                        style: const ButtonStyle(
                          side: MaterialStatePropertyAll(
                            BorderSide(
                              color: AppColor.primary,
                              width: 1.0,
                              style: BorderStyle.solid,
                            ),
                          ),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text(
                          '${L10n.of(context)!.filter} ${_filterCount()}',
                          style: TextStyle(
                            fontSize: AppLocalization.currentLocale == SupportedLocale.en ? 11 : 13,
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.65,
                      child: SortingToggleButton(
                        values: _query.sortingOptions!,
                        onChanged: (option, ordering) {
                          widget.onQueryChanged?.call(option, ordering);
                          for (SortingOption key in _query.sortingOptions!.keys) {
                            _query.sortingOptions![key] = option == key ? ordering : SortingOrder.none;
                          }

                          _searchFirstPage().then((response) {
                            _response = response;

                            if (!mounted) return;
                            if (_response == null) return;
                            setState(() {
                              _scrollController.jumpTo(_scrollController.position.minScrollExtent);
                              _orders = _response!.data;
                            });
                          });
                        },
                      ),
                    ),
                    const SizedBox(
                      width: 3,
                    ),
                  ],
                ),
                const Divider(
                  thickness: 1.1,
                ),
                Expanded(
                  child: Scrollbar(
                    controller: _scrollController,
                    interactive: true,
                    child: ScrollConfiguration(
                      behavior: DisableScrollGlow(),
                      child: RefreshIndicator(
                        onRefresh: _refresh,
                        child: StreamProvider<NetworkStatus>(
                          create: (context) => NetworkStatusService().networkStatusController.stream,
                          initialData: NetworkStatus.online,
                          child: NetworkAware(
                            onlineChild: ListView.builder(
                              controller: _scrollController,
                              itemCount: _orders.length,
                              itemBuilder: (context, index) {
                                int priceHistoryLength = _orders[index].priceHistory.length;
                                bool isPriceUpdated = priceHistoryLength > 1 &&
                                    _orders[index].priceHistory[priceHistoryLength - 2]['price']! <
                                        _orders[index].price;
                                bool isOwner = _orders[index].ownerId == _user.id;
                                bool apply = isApplying(
                                  _orders[index].applicantsId,
                                  _user.id,
                                );
                                bool cancelledDeal = isCancelledDeal(
                                  _orders[index].cancelApplicantsId,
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
                                  child: DealItem(
                                    order: _orders[index],
                                    isLast: _orders[index] == _orders.last,
                                    onTap: isOwner
                                        ? () async {
                                            await pagePresetByStatus(
                                              order: _orders[index],
                                              user: _user,
                                              isCreatedDeals: true,
                                              context: context,
                                            ).then((page) {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => page,
                                                ),
                                              );
                                            });
                                          }
                                        : () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) => ViewOrderScreen(
                                                  order: _orders[index],
                                                  floatingButtonColor: !isOwner
                                                      ? apply || cancelledDeal
                                                          ? AppColor.paragraph.withOpacity(0.3)
                                                          : AppColor.primary
                                                      : null,
                                                  floatingButtonText: !isOwner
                                                      ? apply
                                                          ? Text(
                                                              L10n.of(context)!.applied,
                                                              style: TextStyle(
                                                                color: AppColor.paragraph.withOpacity(0.7),
                                                              ),
                                                            )
                                                          : cancelledDeal
                                                              ? Text(
                                                                  L10n.of(context)!.cannotApply,
                                                                  style: TextStyle(
                                                                    color: AppColor.paragraph.withOpacity(0.7),
                                                                  ),
                                                                )
                                                              : Text(
                                                                  L10n.of(context)!.apply,
                                                                  style: const TextStyle(
                                                                    color: Colors.white,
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
                                                                order: _orders[index],
                                                              );
                                                            }
                                                      : null,
                                                  btnDescription:
                                                      cancelledDeal ? '*${L10n.of(context)!.cannotApplyTip}' : null,
                                                ),
                                              ),
                                            );
                                          },
                                  ),
                                );
                              },
                            ),
                            offlineChild: Container(),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
