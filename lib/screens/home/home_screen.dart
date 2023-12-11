import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:ribbon_widget/ribbon_widget.dart';

import '../../../utils/toast.dart';
import '../../config/definition.dart';
import '../../enums/network_status.dart';
import '../../exceptions/no_internet_exception.dart';
import '../../l10n/l10n.dart';
import '../../models/order.dart';
import '../../models/paginated_data.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../styles/text.dart';
import '../../utils/deal.dart';
import '../../utils/dialog.dart';
import '../../utils/network.dart';
import '../../widgets/icon_text_button.dart';
import '../../widgets/navigation.dart';
import '../../widgets/network_aware.dart';
import '../authentication/authentication_screen.dart';
import '../../widgets/screen/view_order_screen.dart';

import '../search/enums/sorting_option.dart';
import 'widgets/deal_item.dart';

GetIt _getIt = GetIt.instance;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  final _scrollController = ScrollController();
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

  int _page = 0;
  List<Order> _orders = [];
  PaginatedData<List<Order>>? _response;

  Future<void> _refresh() async {
    setState(() {
      _orders.clear();
      _page = 0;
      _searchNextPage(SortingOption.time).then(
        (response) => setState(() {
          _response = response;

          if (_response != null) _orders = response!.data;
        }),
      );
    });
  }

  Future<PaginatedData<List<Order>>?> _searchNextPage(SortingOption option) async {
    _page++;
    PaginatedData<List<Order>>? response;
    try {
      Map<String, String> query = {
        'limit': '10',
        'page': _page.toString(),
        'country_code': AppLocalization.currentCountryCode ?? '1',
      };
      if (option == SortingOption.distance) {
        query['sort_distance'] = 'ASC';
      } else if (option == SortingOption.time) {
        query['sort_time'] = 'DESC';
      }
      response = await Order.search(context, query: query);
    } on InternetConnectionException catch (_) {
    } catch (e) {
      if (context.mounted) AppToast.warn(L10n.of(context)!.noResult);
    } finally {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    }
    return response;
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

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      _searchNextPage(SortingOption.time).then(
        (response) => setState(() {
          _response = response;

          if (_response != null) _orders = response!.data;
        }),
      );
      AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
    });

    // Controller for fetching on scroll
    _scrollController.addListener(() {
      if (_response == null || (_response != null && !_response!.hasNextPage())) {
        return;
      }

      if (_scrollController.position.maxScrollExtent == _scrollController.offset) {
        context.loaderOverlay.show();
        _searchNextPage(SortingOption.time).then((response) {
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
    return ScrollConfiguration(
      behavior: DisableScrollGlow(),
      child: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              color: AppColor.primary,
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 5.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        ElevatedButton(
                          onPressed: () {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) => DealAppLayout(index: 1),
                              ),
                              (route) => false,
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            fixedSize: Size(MediaQuery.of(context).size.width * 0.3, 30),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/images/btn/search.png',
                                height: 25,
                              ),
                              const Text(
                                '搜尋',
                                style: TextStyle(
                                  color: AppColor.primary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            fixedSize: Size(MediaQuery.of(context).size.width * 0.3, 30),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/images/btn/cat.png',
                                height: 25,
                              ),
                              const Text(
                                '類別',
                                style: TextStyle(color: AppColor.primary),
                              ),
                            ],
                          ),
                        ),
                        ElevatedButton(
                          onPressed: () {},
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            fixedSize: Size(MediaQuery.of(context).size.width * 0.3, 30),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Image.asset(
                                'assets/images/btn/area.png',
                                height: 25,
                              ),
                              const Text(
                                '區域',
                                style: TextStyle(color: AppColor.primary),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: MediaQuery.of(context).size.width,
              height: 40,
              alignment: Alignment.center,
              color: Colors.grey.shade100,
              child: TabBar(
                onTap: (value) async {
                  setState(() {
                    _currentPage = value;
                    _pageController.animateToPage(
                      _currentPage,
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.ease,
                    );
                  });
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
              create: (context) => NetworkStatusService().networkStatusController.stream,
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
                onlineChild: ExpandablePageView(
                  pageSnapping: true,
                  onPageChanged: (value) {
                    // For page snapping -> avoid animate to 2 tabs away from current page on 1 swipe
                    setState(() {
                      _currentPage = value;
                      _tabController.animateTo(
                        _currentPage,
                        duration: const Duration(
                          milliseconds: 300,
                        ),
                      );
                    });
                  },
                  scrollBehavior: DisableScrollGlow(),
                  children: [
                    RefreshIndicator(
                      onRefresh: _refresh,
                      child: SizedBox(
                        height: MediaQuery.of(context).size.height * 0.76 - 40,
                        width: MediaQuery.of(context).size.width,
                        child: ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          controller: _scrollController,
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
                                isLast: order == _orders.last,
                                onTap: isOwner
                                    ? () async {
                                        await pagePresetByStatus(
                                          order: order,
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
                offlineChild: Container(),
              ),
            )
          ],
        ),
      ),
    );
  }
}
