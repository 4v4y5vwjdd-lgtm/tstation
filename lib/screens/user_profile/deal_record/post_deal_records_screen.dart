import 'package:flutter/material.dart';

import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import '../../../config/definition.dart';
import '../../../enums/network_status.dart';
import '../../../enums/order_status.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/partner.dart';
import '../../../models/payment.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../utils/network.dart';
import '../../../utils/toast.dart';
import '../../../widgets/navigation.dart';
import '../../../widgets/network_aware.dart';
import '../../order/order_screen.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../widgets/deal_record.dart';
import '../widgets/no_record.dart';

import 'reply_screen.dart';
import 'review_screen.dart';
import 'waiting_deal_screen.dart';

GetIt _getIt = GetIt.instance;

class PostDealRecordsScreen extends StatefulWidget {
  final int tabIndex;
  const PostDealRecordsScreen({super.key, required this.tabIndex});

  @override
  State<PostDealRecordsScreen> createState() => _PostDealRecordsScreenState();
}

class _PostDealRecordsScreenState extends State<PostDealRecordsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 5,
    vsync: this,
    initialIndex: widget.tabIndex,
  );
  late final PageController _pageController = PageController(
    initialPage: widget.tabIndex,
  );

  User user = _getIt.get<User>();

  final Map<OrderStatus, List<dynamic>> _orders = {
    for (var status in OrderStatus.values) status: [],
  };

  final Map<OrderStatus, int> _page = Map.fromEntries(
    OrderStatus.postStatuses.map((status) => MapEntry(status, 1)),
  );

  OrderStatus _getStatusFromIndex(int index) {
    return OrderStatus.postStatuses[index.clamp(0, OrderStatus.postStatuses.length - 1)];
  }

  bool _isFetching = false; // Scroll fetching loading
  final Map<OrderStatus, ptr.RefreshController> _refreshController = Map.fromEntries(
    OrderStatus.postStatuses.map((status) => MapEntry(status, ptr.RefreshController(initialRefresh: false))),
  );

  late int _currentPage = widget.tabIndex;
  late OrderStatus currentPageStatus = _getStatusFromIndex(_currentPage);

  PaginatedData<List<Order>>? _response;
  final GlobalKey formKey = GlobalKey<FormState>();

  Future<void> _search(OrderStatus status) async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<Order>>? response;
    try {
      if (context.mounted) {
        response = await User.fetchUserDealHistory(
          context,
          userId: user.id!,
          status: status,
          page: _page[status]!,
        );
      }
      _response = response;
      if (_response != null) _orders[status]!.addAll(_response!.data);
      setState(() {
        _page.update(
          status,
          (value) => ++value,
          ifAbsent: () => 1,
        );
        _isFetching = false;
      });
      if (!_response!.hasNextPage()) {
        _refreshController[status]!.loadNoData();
      } else {
        _refreshController[status]!.loadComplete();
      }
    } on InternetConnectionException catch (_) {
    } catch (e) {
      if (context.mounted) AppToast.warn(L10n.of(context)!.noResult);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _orders[currentPageStatus]!.clear();
      _isFetching = false;
      _page.update(
        currentPageStatus,
        (value) => 1,
        ifAbsent: () => 1,
      );
    });
    _search(currentPageStatus);
    _refreshController[currentPageStatus]!.refreshCompleted(resetFooterState: true);
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      for (int i = 0; i < 5; i++) {
        await _search(_getStatusFromIndex(i));
      }
      if (context.mounted) context.loaderOverlay.hide();
    });
    // Expandable Page View controls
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
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => DealAppLayout(index: 4),
          ),
          (route) => false,
        );
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => DealAppLayout(index: 4),
                ),
                (route) => false,
              );
            },
          ),
          title: Text(
            L10n.of(context)!.postDeal,
            style: const TextStyle(fontSize: 18.0, color: Colors.white),
          ),
          centerTitle: true,
        ),
        body: ScrollConfiguration(
          behavior: DisableScrollGlow(),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  width: MediaQuery.of(context).size.width,
                  height: 40,
                  alignment: Alignment.center,
                  color: Colors.grey.shade100,
                  child: TabBar(
                    onTap: (value) async {
                      setState(() {
                        _currentPage = value;
                        currentPageStatus = _getStatusFromIndex(_currentPage);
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
                          L10n.of(context)!.pPost,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColor.paragraph,
                          ),
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.pApply,
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColor.paragraph,
                          ),
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.pComplete,
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 13,
                          ),
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.pRate,
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 13,
                          ),
                          softWrap: false,
                          overflow: TextOverflow.fade,
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.pReply,
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 13,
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
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => PostDealRecordsScreen(tabIndex: _currentPage),
                        ),
                      );
                    },
                    onlineChild: ExpandablePageView(
                      pageSnapping: true,
                      onPageChanged: (value) {
                        // For page snapping -> avoid animate to 2 tabs away from current page on 1 swipe
                        setState(() {
                          _currentPage = value;
                          currentPageStatus = _getStatusFromIndex(_currentPage);
                          _tabController.animateTo(
                            _currentPage,
                            duration: const Duration(
                              milliseconds: 300,
                            ),
                          );
                        });
                      },
                      scrollBehavior: DisableScrollGlow(),
                      controller: _pageController,
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.9 - 40,
                          width: MediaQuery.of(context).size.width,
                          child: ptr.SmartRefresher(
                            enablePullDown: true,
                            enablePullUp: true,
                            onRefresh: _refresh,
                            onLoading: () {
                              _search(OrderStatus.dealerPost);
                            },
                            controller: _refreshController[OrderStatus.dealerPost]!,
                            child: ListView.builder(
                              itemCount: _orders[OrderStatus.dealerPost]!.length,
                              itemBuilder: (context, index) {
                                return Column(
                                  children: [
                                    DealRecord(
                                      order: _orders[OrderStatus.dealerPost]![index],
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(builder: (context) {
                                            return ViewOrderScreen(
                                              order: _orders[OrderStatus.dealerPost]![index],
                                              deletable: true,
                                              floatingButtonText: Text(
                                                L10n.of(context)!.edit,
                                                style: TextStyle(
                                                  color: AppColor.paragraph,
                                                ),
                                              ),
                                              floatingButtonColor: AppColor.secondary.withOpacity(0.7),
                                              floatingButtonAction: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (context) => OrderScreen(
                                                      order: _orders[OrderStatus.dealerPost]![index],
                                                    ),
                                                  ),
                                                );
                                              },
                                              secondaryButtonText: Text(
                                                L10n.of(context)!.publish,
                                                style: const TextStyle(color: Colors.white),
                                              ),
                                              secondaryButtonColor: AppColor.primary.withOpacity(0.7),
                                              secondaryButtonAction: () async {
                                                await Order.publishDeal(context,
                                                    id: _orders[OrderStatus.dealerPost]![index].id);
                                                if (context.mounted) {
                                                  Navigator.of(context).pushReplacement(
                                                    MaterialPageRoute(
                                                      builder: (context) => const PostDealRecordsScreen(tabIndex: 1),
                                                    ),
                                                  );
                                                }
                                              },
                                            );
                                          }),
                                        );
                                      },
                                    ),
                                    index != _orders[OrderStatus.dealerPost]!.length - 1 ||
                                            _orders[OrderStatus.dealerPost]!.length < 4
                                        ? const Divider(
                                            thickness: 1.1,
                                            height: 0,
                                            indent: 0,
                                          )
                                        : Container(),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.9 - 40,
                          width: MediaQuery.of(context).size.width,
                          child: ptr.SmartRefresher(
                            enablePullDown: true,
                            enablePullUp: true,
                            onRefresh: _refresh,
                            onLoading: () {
                              _search(OrderStatus.dealerApply);
                            },
                            controller: _refreshController[OrderStatus.dealerApply]!,
                            child: ListView.builder(
                              itemCount: _orders[OrderStatus.dealerApply]!.length,
                              itemBuilder: (context, index) {
                                Order order = _orders[OrderStatus.dealerApply]![index];
                                bool applied = order.applicantsId != null && order.applicantsId!.isNotEmpty;
                                return Column(
                                  children: [
                                    DealRecord(
                                      order: order,
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) {
                                              return ViewOrderScreen(
                                                order: order,
                                                floatingButtonText: Text(
                                                  applied
                                                      ? L10n.of(context)!.userCloseDeal
                                                      : L10n.of(context)!.unpublish,
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                floatingButtonColor: AppColor.error.withOpacity(0.9),
                                                floatingButtonAction: () async {
                                                  if (applied) {
                                                    final TextEditingController controller = TextEditingController();
                                                    closeDealDialog(
                                                      context: context,
                                                      controller: controller,
                                                      formKey: formKey as GlobalKey<FormState>,
                                                      order: order,
                                                    );
                                                  } else {
                                                    await Order.unpublishDeal(context, id: order.id);
                                                    if (context.mounted) {
                                                      Navigator.of(context).pushReplacement(
                                                        MaterialPageRoute(
                                                          builder: (context) =>
                                                              const PostDealRecordsScreen(tabIndex: 0),
                                                        ),
                                                      );
                                                    }
                                                  }
                                                },
                                                secondaryButtonText: applied
                                                    ? Text(
                                                        '${L10n.of(context)!.view}${L10n.of(context)!.application((order.applicantsId?.length ?? 0) + (order.cancelApplicantsId?.length ?? 0))}',
                                                        style: TextStyle(color: AppColor.paragraph),
                                                      )
                                                    : Text(
                                                        L10n.of(context)!.extraFee,
                                                        style: const TextStyle(color: Colors.white),
                                                      ),
                                                secondaryButtonAction: applied
                                                    ? () {
                                                        viewApplicationDialog(
                                                          order: order,
                                                          context: context,
                                                        );
                                                      }
                                                    : () {
                                                        // Apply page bottom modal
                                                        showPriceUpdateModal(
                                                          order: order,
                                                          originalPrice: order.price,
                                                          formKey: formKey as GlobalKey<FormState>,
                                                          context: context,
                                                        );
                                                      },
                                                secondaryButtonColor: applied
                                                    ? AppColor.secondary.withOpacity(0.7)
                                                    : AppColor.primary.withOpacity(0.7),
                                                reversePopup: true,
                                              );
                                            },
                                          ),
                                        );
                                      },
                                      enableApplicantCount: applied,
                                    ),
                                    index != _orders[OrderStatus.dealerApply]!.length - 1 ||
                                            _orders[OrderStatus.dealerApply]!.length < 4
                                        ? const Divider(
                                            thickness: 1.1,
                                            height: 0,
                                            indent: 0,
                                          )
                                        : Container(),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.9 - 40,
                          width: MediaQuery.of(context).size.width,
                          child: ptr.SmartRefresher(
                            enablePullDown: true,
                            enablePullUp: true,
                            onRefresh: _refresh,
                            onLoading: () {
                              _search(OrderStatus.dealerWaiting);
                            },
                            controller: _refreshController[OrderStatus.dealerWaiting]!,
                            child: ListView.builder(
                              itemCount: _orders[OrderStatus.dealerWaiting]!.length,
                              itemBuilder: (context, index) {
                                Order order = _orders[OrderStatus.dealerWaiting]![index];
                                return Column(
                                  children: [
                                    DealRecord(
                                      order: order,
                                      enableReminder: true,
                                      onTap: () async {
                                        context.loaderOverlay.show();
                                        Payment? payment = await Payment.fetchPaymentDetails(context, id: order.id);
                                        if (context.mounted) {
                                          Map<String, dynamic>? replyDetails =
                                              await Order.getDealReplyDetails(context, id: order.id);
                                          if (context.mounted) {
                                            Partner partner =
                                                (await Order.fetchApplicantsData(context, id: order.id))[0][0];
                                            if (context.mounted) {
                                              context.loaderOverlay.hide();
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) {
                                                    return WaitingDealScreen(
                                                      order: order,
                                                      payment: payment,
                                                      replyDetails: replyDetails,
                                                      partner: partner,
                                                      isOwner: true,
                                                    );
                                                  },
                                                ),
                                              );
                                            }
                                          }
                                        }
                                      },
                                    ),
                                    index != _orders[OrderStatus.dealerWaiting]!.length - 1 ||
                                            _orders[OrderStatus.dealerWaiting]!.length < 4
                                        ? const Divider(
                                            thickness: 1.1,
                                            height: 0,
                                            indent: 0,
                                          )
                                        : Container(),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.9 - 40,
                          width: MediaQuery.of(context).size.width,
                          child: ptr.SmartRefresher(
                            enablePullDown: true,
                            enablePullUp: true,
                            onRefresh: _refresh,
                            onLoading: () {
                              _search(OrderStatus.dealerRate);
                            },
                            controller: _refreshController[OrderStatus.dealerRate]!,
                            child: ListView.builder(
                              itemCount: _orders[OrderStatus.dealerRate]!.length,
                              itemBuilder: (context, index) {
                                Order order = _orders[OrderStatus.dealerRate]![index];
                                return Column(
                                  children: [
                                    DealRecord(
                                      order: order,
                                      onTap: () async {
                                        context.loaderOverlay.show();
                                        Payment? payment = (await Payment.fetchPaymentDetails(context, id: order.id));
                                        if (context.mounted) {
                                          Partner partner =
                                              (await Order.fetchApplicantsData(context, id: order.id))[0][0];
                                          if (context.mounted) {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) {
                                                  return ReviewScreen(
                                                    order: order,
                                                    partner: partner,
                                                    payment: payment,
                                                    isOwner: true,
                                                  );
                                                },
                                              ),
                                            );
                                            context.loaderOverlay.hide();
                                          }
                                        }
                                      },
                                    ),
                                    index != _orders[OrderStatus.dealerRate]!.length - 1 ||
                                            _orders[OrderStatus.dealerRate]!.length < 4
                                        ? const Divider(
                                            thickness: 1.1,
                                            height: 0,
                                            indent: 0,
                                          )
                                        : Container(),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.9 - 40,
                          width: MediaQuery.of(context).size.width,
                          child: ptr.SmartRefresher(
                            enablePullDown: true,
                            enablePullUp: true,
                            onRefresh: _refresh,
                            onLoading: () {
                              _search(OrderStatus.dealerReply);
                            },
                            controller: _refreshController[OrderStatus.dealerReply]!,
                            child: ListView.builder(
                              itemCount: _orders[OrderStatus.dealerReply]!.length,
                              itemBuilder: (context, index) {
                                Order order = _orders[OrderStatus.dealerReply]![index];
                                return Column(
                                  children: [
                                    DealRecord(
                                      order: _orders[OrderStatus.dealerReply]![index],
                                      onTap: () async {
                                        context.loaderOverlay.show();
                                        Map<String, dynamic>? replyDetails =
                                            await Order.getDealReplyDetails(context, id: order.id);
                                        Payment? payment;
                                        Order? cancelledOrder;
                                        if (replyDetails != null) {
                                          if (context.mounted) {
                                            payment =
                                                await Payment.fetchPaymentDetails(context, id: replyDetails['deal_id']);
                                            if (context.mounted) {
                                              cancelledOrder =
                                                  (await Order.getDealById(context, id: replyDetails['deal_id']));
                                            }
                                            if (context.mounted) {
                                              Partner partner =
                                                  (await Order.fetchApplicantsData(context, id: order.id))[0][0];
                                              if (context.mounted) {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (context) {
                                                      return ReplyScreen(
                                                        order: order,
                                                        partner: partner,
                                                        payment: payment,
                                                        replyDetails: replyDetails,
                                                        cancelledOrder: cancelledOrder,
                                                        isOwner: true,
                                                      );
                                                    },
                                                  ),
                                                );
                                                context.loaderOverlay.hide();
                                              }
                                            }
                                          }
                                        }
                                      },
                                    ),
                                    index != _orders[OrderStatus.dealerReply]!.length - 1 ||
                                            _orders[OrderStatus.dealerReply]!.length < 4
                                        ? const Divider(
                                            thickness: 1.1,
                                            height: 0,
                                            indent: 0,
                                          )
                                        : Container(),
                                  ],
                                );
                              },
                            ),
                          ),
                        ),
                      ],
                    ),
                    offlineChild: ExpandablePageView(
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
                      controller: _pageController,
                      children: [
                        for (int i = 0; i < 5; i++)
                          RefreshIndicator(
                            onRefresh: _refresh,
                            child: const NoRecord(),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
