import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';
import 'package:ribbon_widget/ribbon_widget.dart';

import '../../../utils/toast.dart';
import '../../config/definition.dart';
import '../../enums/network_status.dart';
import '../../enums/order_status.dart';
import '../../enums/sorting_order.dart';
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
import '../../widgets/category/category_selection_screen.dart';
import '../../widgets/navigation.dart';
import '../../widgets/network_aware.dart';
import '../authentication/authentication_screen.dart';
import '../../widgets/screen/view_order_screen.dart';

import '../search/enums/sorting_option.dart';
import '../search/search_result_screen.dart';
import 'widgets/deal_item.dart';
import 'widgets/search_area_screen.dart';

GetIt _getIt = GetIt.instance;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final Map<SortingOption, RefreshController> _refreshController = {
    SortingOption.time: RefreshController(initialRefresh: false),
    SortingOption.distance: RefreshController(initialRefresh: false),
  };
  late final TabController _tabController = TabController(
    length: 2,
    vsync: this,
    initialIndex: 0,
  );
  late final PageController _pageController = PageController(
    initialPage: 0,
  );
  final User _user = _getIt.get<User>();
  int _currentPage = 0;
  bool _isFetching = false; // to avoid duplicate attemps at fetching from api
  bool _isLoading = true; // for init loading display

  final Map<SortingOption, int> _page = {
    SortingOption.time: 1,
    SortingOption.distance: 1,
  };
  final Map<SortingOption, List<Order>> _orders = {
    SortingOption.time: [],
    SortingOption.distance: [],
  };
  PaginatedData<List<Order>>? _response;
  SortingOption currentPageSorting = SortingOption.time;

  Future<void> _refresh() async {
    setState(() {
      _orders[currentPageSorting]!.clear();
      _isFetching = false;
      _page.update(
        currentPageSorting,
        (value) => 1,
        ifAbsent: () => 1,
      );
    });
    _search(currentPageSorting);
    _refreshController[currentPageSorting]!.refreshCompleted(resetFooterState: true);
  }

  Future<void> _search(SortingOption option) async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<Order>>? response;
    try {
      Map<String, String> query = {
        'page': _page[option].toString(),
        'country_code': AppLocalization.currentCountryCode!,
      };
      if (option == SortingOption.distance) {
        query['sort_distance'] = 'ASC';
        Position? currentPosition = await getCurrentPosition().onError(
          (error, stackTrace) {
            context.loaderOverlay.hide();
            AppToast.info(error.toString());
            return;
          },
        );
        query['pos_lat'] = currentPosition!.latitude.toString();
        query['pos_lng'] = currentPosition.longitude.toString();
      } else if (option == SortingOption.time) {
        query['sort_time'] = 'DESC';
      }
      if (context.mounted) response = await Order.search(context, query: query);
      _response = response;
      if (_response != null) _orders[currentPageSorting]!.addAll(_response!.data);
      setState(() {
        _page.update(
          option,
          (value) => ++value,
          ifAbsent: () => 1,
        );
        _isFetching = false;
      });
      if (!_response!.hasNextPage()) {
        _refreshController[option]!.loadNoData();
      } else {
        _refreshController[option]!.loadComplete();
      }
    } on InternetConnectionException catch (_) {
    } catch (e) {
      if (context.mounted) AppToast.warn(L10n.of(context)!.noResult);
    } finally {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      await _search(SortingOption.time);
    });

    _tabController.addListener(() {
      if (_tabController.index != _currentPage) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 300),
          curve: Curves.ease,
        );
      }
    });
    _pageController.addListener(() {
      if (_pageController.page != _currentPage) {
        _tabController.animateTo(
          _currentPage,
          duration: const Duration(milliseconds: 300),
          curve: Curves.ease,
        );
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Expanded(
          child: _isLoading
              ? Container()
              : Container(
                  color: AppColor.primary.withOpacity(0.8),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) => DealAppLayout(
                                    index: 1,
                                    lastIndex: 0,
                                  ),
                                ),
                                (route) => false,
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              minimumSize: Size(MediaQuery.of(context).size.width * 0.3, 30),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/btn/search.png',
                                  height: 15,
                                ),
                                const SizedBox(
                                  width: 3,
                                ),
                                Text(
                                  L10n.of(context)!.search,
                                  style: TextStyle(
                                    color: AppColor.primary,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => CategorySelectionScreen(
                                    max: 5,
                                    title: L10n.of(context)!.searchCategory,
                                    onSubmitted: (selectedOptions) {
                                      SearchQuery query = SearchQuery(
                                        sortingOptions: Map.fromIterable(
                                          SortingOption.values,
                                          value: (e) => SortingOrder.none,
                                        ),
                                      );
                                      query = query.copyWith(
                                        categories: Optional(selectedOptions),
                                        searchCategory: Optional(true),
                                        status: Optional(OrderStatus.dealerApply),
                                      );
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) => SearchResultScreen(query: query),
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              minimumSize: Size(MediaQuery.of(context).size.width * 0.3, 30),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/btn/cat.png',
                                  height: 15,
                                ),
                                const SizedBox(
                                  width: 3,
                                ),
                                Text(
                                  L10n.of(context)!.category,
                                  style: TextStyle(
                                    color: AppColor.primary,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const SearchAreaScreen(),
                                ),
                              );
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              minimumSize: Size(MediaQuery.of(context).size.width * 0.3, 30),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/btn/area.png',
                                  height: 15,
                                ),
                                const SizedBox(
                                  width: 3,
                                ),
                                Text(
                                  L10n.of(context)!.area,
                                  style: TextStyle(
                                    color: AppColor.primary,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
        ),

        /// See above documentation
        _isLoading
            ? Container()
            : Container(
                height: 40,
                alignment: Alignment.center,
                color: Colors.grey.shade100,
                child: TabBar(
                  onTap: (value) async {
                    setState(() {
                      _currentPage = value;
                      currentPageSorting = _currentPage == 0 ? SortingOption.time : SortingOption.distance;
                      _pageController.animateToPage(
                        _currentPage,
                        duration: const Duration(milliseconds: 300),
                        curve: Curves.ease,
                      );
                    });
                    await _search(currentPageSorting);
                  },
                  controller: _tabController,
                  indicatorColor: AppColor.secondary,
                  tabAlignment: TabAlignment.fill,
                  tabs: [
                    Tab(
                      child: Text(
                        L10n.of(context)!.latest,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColor.paragraph,
                        ),
                        softWrap: false,
                        overflow: TextOverflow.fade,
                      ),
                    ),
                    Tab(
                      child: Text(
                        L10n.of(context)!.nearby,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColor.paragraph,
                        ),
                        softWrap: false,
                        overflow: TextOverflow.fade,
                      ),
                    ),
                  ],
                ),
              ),
        StreamProvider<NetworkStatus>(
          create: (context) => NetworkStatusService.instance.myStream,
          initialData: NetworkStatus.online,
          child: NetworkAware(
            action: () {
              // Call initState again -> refresh the page to fetch the data again when connected
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => DealAppLayout(index: 0),
                ),
                (route) => false,
              );
            },
            onlineChild: ScrollConfiguration(
              behavior: DisableScrollGlow(),
              child: ExpandablePageView(
                pageSnapping: true,
                controller: _pageController,
                onPageChanged: (value) async {
                  setState(() {
                    _currentPage = value;
                    currentPageSorting = _currentPage == 0 ? SortingOption.time : SortingOption.distance;
                  });
                  await _search(currentPageSorting);
                  _tabController.animateTo(
                    _currentPage,
                    duration: const Duration(
                      milliseconds: 300,
                    ),
                  );
                },
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7 - 10,
                    child: SmartRefresher(
                      controller: _refreshController[SortingOption.time]!,
                      enablePullDown: true,
                      enablePullUp: true,
                      onRefresh: _refresh,
                      onLoading: () {
                        _search(SortingOption.time);
                      },
                      footer: customFooter(
                        hide: _orders[SortingOption.time]!.isNotEmpty && _orders[SortingOption.time]!.length < 3,
                      ),
                      child: _isFetching
                          ? SizedBox(
                              height: MediaQuery.of(context).size.height * 0.7 - 3,
                              child: _isLoading
                                  ? null
                                  : const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              itemCount: _orders[SortingOption.time]!.length,
                              itemBuilder: (context, index) {
                                Order order = _orders[SortingOption.time]![index];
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
                                  child: DealItem(
                                    order: order,
                                    onTap: isOwner
                                        ? () async {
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
                                          }
                                        : () {
                                            Order.viewDeal(context, id: order.id);
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) => ViewOrderScreen(
                                                  order: order,
                                                  floatingButtonColor: !isOwner
                                                      ? apply || cancelledDeal
                                                          ? AppColor.paragraph.withOpacity(0.2)
                                                          : AppColor.primary
                                                      : null,
                                                  reportable: true,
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
                    ),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.7 - 10,
                    child: SmartRefresher(
                      controller: _refreshController[SortingOption.distance]!,
                      enablePullDown: true,
                      enablePullUp: true,
                      onRefresh: _refresh,
                      onLoading: () {
                        _search(SortingOption.distance);
                      },
                      footer: customFooter(
                        hide:
                            _orders[SortingOption.distance]!.isNotEmpty && _orders[SortingOption.distance]!.length < 4,
                      ),
                      child: _isFetching
                          ? SizedBox(
                              height: MediaQuery.of(context).size.height * 0.7 - 3,
                              child: _isLoading
                                  ? null
                                  : const Center(
                                      child: CircularProgressIndicator(),
                                    ),
                            )
                          : ListView.builder(
                              shrinkWrap: true,
                              itemCount: _orders[SortingOption.distance]!.length,
                              itemBuilder: (context, index) {
                                Order order = _orders[SortingOption.distance]![index];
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
                                  /// Small length to minimize Ribbon size to make it seems that it is not rendered,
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
                                    order: order,
                                    onTap: isOwner
                                        ? () async {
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
                                          }
                                        : () {
                                            Order.viewDeal(context, id: order.id);
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) => ViewOrderScreen(
                                                  order: order,
                                                  floatingButtonColor: !isOwner
                                                      ? apply || cancelledDeal
                                                          ? AppColor.paragraph.withOpacity(0.3)
                                                          : AppColor.primary
                                                      : null,
                                                  reportable: true,
                                                  floatingButtonText: !isOwner
                                                      ? apply
                                                          ? Text(
                                                              L10n.of(context)!.applied,
                                                              style: TextStyle(
                                                                color: AppColor.paragraph.withOpacity(0.7),
                                                                fontSize: 13,
                                                              ),
                                                            )
                                                          : cancelledDeal
                                                              ? Text(
                                                                  L10n.of(context)!.cannotApply,
                                                                  style: TextStyle(
                                                                    color: AppColor.paragraph.withOpacity(0.7),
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
                    ),
                  ),
                ],
              ),
            ),
            offlineChild: Container(),
          ),
        )
      ],
    );
  }
}
