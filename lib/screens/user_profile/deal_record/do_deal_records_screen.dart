// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:flutter/material.dart';

import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:material_dialogs/shared/types.dart';
import 'package:provider/provider.dart';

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
import '../../../utils/network.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/navigation.dart';
import '../../../widgets/network_aware.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../widgets/deal_record.dart';
import '../widgets/no_record.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import 'reply_screen.dart';
import 'review_screen.dart';
import 'waiting_deal_screen.dart';

GetIt _getIt = GetIt.instance;

class DoDealRecordsScreen extends StatefulWidget {
  final int tabindex;
  const DoDealRecordsScreen({super.key, required this.tabindex});

  @override
  State<DoDealRecordsScreen> createState() => _DoDealRecordsScreenState();
}

class _DoDealRecordsScreenState extends State<DoDealRecordsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 5,
    vsync: this,
    initialIndex: widget.tabindex,
  );
  late final PageController _pageController = PageController(
    initialPage: widget.tabindex,
  );

  final Map<OrderStatus, List<dynamic>> _orders = {
    for (var status in OrderStatus.values) status: [],
  };

  final Map<OrderStatus, int> _page = Map.fromEntries(
    OrderStatus.doStatuses.map((status) => MapEntry(status, 1)),
  );

  OrderStatus _getStatusFromIndex(int index) {
    return OrderStatus.doStatuses[index.clamp(0, OrderStatus.doStatuses.length - 1)];
  }

  final Map<OrderStatus, ptr.RefreshController> _refreshController = Map.fromEntries(
    OrderStatus.doStatuses.map((status) => MapEntry(status, ptr.RefreshController(initialRefresh: false))),
  );

  bool _isFetching = false; // Scroll fetching loading

  late int _currentPage = widget.tabindex;
  User user = _getIt.get<User>();
  PaginatedData<List<Order>>? _response;

  late OrderStatus _currentPageStatus = _getStatusFromIndex(_currentPage);

  final TextEditingController _priceController = TextEditingController();

  Future<void> _fetch(OrderStatus status) async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<Order>>? response;
    try {
      if (context.mounted) {
        response = await User.fetchUserAcceptDealHistory(
          context,
          userId: user.id!,
          acceptStatus: status,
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
      // Handled by NetworkAware widget
    } catch (e) {
      if (context.mounted) AppToast.warn(L10n.of(context)!.noResult);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _orders[_currentPageStatus]!.clear();
      _isFetching = false;
      _page.update(
        _currentPageStatus,
        (value) => 1,
        ifAbsent: () => 1,
      );
    });
    _fetch(_currentPageStatus);
    _refreshController[_currentPageStatus]!.refreshCompleted(resetFooterState: true);
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      for (int i = 0; i < 5; i++) {
        await _fetch(_getStatusFromIndex(i));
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
    _priceController.dispose();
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
            L10n.of(context)!.doDeal,
            style: TextStyle(fontSize: 18.0, color: Colors.white),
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
                    controller: _tabController,
                    indicatorColor: AppColor.secondary,
                    tabAlignment: TabAlignment.fill,
                    onTap: (value) {
                      setState(() {
                        _currentPage = value;
                        _currentPageStatus = _getStatusFromIndex(_currentPage);
                        _pageController.animateToPage(
                          _currentPage,
                          duration: const Duration(milliseconds: 100),
                          curve: Curves.ease,
                        );
                      });
                    },
                    tabs: [
                      Tab(
                        child: Text(
                          L10n.of(context)!.applying,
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
                          L10n.of(context)!.inProgress,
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
                          L10n.of(context)!.waitingPayment,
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
                          builder: (context) => DoDealRecordsScreen(tabindex: _currentPage),
                        ),
                      );
                    },
                    onlineChild: ExpandablePageView(
                      pageSnapping: true,
                      onPageChanged: (value) {
                        // For page snapping -> avoid animate to 2 tabs away from current page on 1 swipe
                        setState(() {
                          _currentPage = value;
                          _currentPageStatus = _getStatusFromIndex(_currentPage);
                          _tabController.animateTo(
                            _currentPage,
                            duration: const Duration(
                              milliseconds: 300,
                            ),
                          );
                        });
                      },
                      scrollBehavior: DisableScrollGlow(),
                      estimatedPageSize: MediaQuery.of(context).size.height * 0.7,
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
                              _fetch(OrderStatus.doerApplying);
                            },
                            footer: buildCustomFooter(
                              hide: _orders[OrderStatus.doerApplying]!.isNotEmpty &&
                                  _orders[OrderStatus.doerApplying]!.length < 4,
                            ),
                            controller: _refreshController[OrderStatus.doerApplying]!,
                            child: _orders[OrderStatus.doerApplying]!.isEmpty
                                ? const NoRecord()
                                : ListView.builder(
                                    itemCount: _orders[OrderStatus.doerApplying]!.length,
                                    itemBuilder: (context, index) {
                                      return Column(
                                        children: [
                                          DealRecord(
                                            order: _orders[OrderStatus.doerApplying]![index],
                                            onTap: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(builder: (context) {
                                                  return ViewOrderScreen(
                                                    order: _orders[OrderStatus.doerApplying]![index],
                                                    floatingButtonText: Text(
                                                      L10n.of(context)!.cancelApply,
                                                      style: TextStyle(color: Colors.white),
                                                    ),
                                                    floatingButtonAction: () {
                                                      Dialogs.materialDialog(
                                                        context: context,
                                                        customViewPosition: CustomViewPosition.BEFORE_ACTION,
                                                        customView: Padding(
                                                            padding: const EdgeInsets.symmetric(horizontal: 20.0),
                                                            child: Column(
                                                              children: [
                                                                Text(
                                                                  L10n.of(context)!.cancelApply,
                                                                  style: TextStyle(
                                                                    color: AppColor.primary,
                                                                    fontSize: 20,
                                                                  ),
                                                                ),
                                                                Divider(
                                                                  color: AppColor.secondary,
                                                                  thickness: 2,
                                                                ),
                                                                SizedBox(
                                                                  height: 20,
                                                                ),
                                                                Text(
                                                                  L10n.of(context)!.sureCancelApply,
                                                                  style: TextStyle(color: AppColor.paragraph),
                                                                ),
                                                                SizedBox(
                                                                  height: 8,
                                                                ),
                                                                Text(
                                                                  '*${L10n.of(context)!.cancelApplyTip}',
                                                                  style: TextStyle(
                                                                    color: AppColor.paragraph.withOpacity(0.7),
                                                                    fontSize: 12,
                                                                    fontStyle: FontStyle.italic,
                                                                  ),
                                                                ),
                                                              ],
                                                            )),
                                                        actions: [
                                                          Row(
                                                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                            children: [
                                                              SizedBox(
                                                                width: MediaQuery.of(context).size.width * 0.32,
                                                                height: 35,
                                                                child: OutlinedButton(
                                                                  style: OutlinedButton.styleFrom(
                                                                    backgroundColor: Colors.transparent,
                                                                  ),
                                                                  onPressed: () {
                                                                    Navigator.of(context).pop();
                                                                  },
                                                                  child: Text(
                                                                    L10n.of(context)!.no,
                                                                    style: TextStyle(
                                                                      color: AppColor.paragraph,
                                                                      fontSize: 14,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                              SizedBox(
                                                                width: MediaQuery.of(context).size.width * 0.32,
                                                                height: 35,
                                                                child: ElevatedButton(
                                                                  style: ElevatedButton.styleFrom(
                                                                    elevation: 0,
                                                                    backgroundColor: AppColor.secondary,
                                                                  ),
                                                                  onPressed: () async {
                                                                    await Order.cancelApplication(context,
                                                                            id: _orders[OrderStatus.doerApplying]![
                                                                                    index]
                                                                                .id)
                                                                        .then((value) {
                                                                      Navigator.of(context).popUntil(
                                                                        (route) => route.isFirst,
                                                                      );
                                                                    });
                                                                  },
                                                                  child: Text(
                                                                    L10n.of(context)!.yes,
                                                                    style: TextStyle(
                                                                      color: AppColor.paragraph,
                                                                      fontSize: 14,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ],
                                                      );
                                                    },
                                                    floatingButtonColor: AppColor.primary,
                                                  );
                                                }),
                                              );
                                            },
                                          ),
                                          index != _orders[OrderStatus.doerApplying]!.length - 1 ||
                                                  _orders[OrderStatus.doerApplying]!.length < 4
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
                              _fetch(OrderStatus.doerProcessing);
                            },
                            footer: buildCustomFooter(
                              hide: _orders[OrderStatus.doerProcessing]!.isNotEmpty &&
                                  _orders[OrderStatus.doerProcessing]!.length < 4,
                            ),
                            controller: _refreshController[OrderStatus.doerProcessing]!,
                            child: _orders[OrderStatus.doerProcessing]!.isEmpty
                                ? const NoRecord()
                                : ListView.builder(
                                    itemCount: _orders[OrderStatus.doerProcessing]!.length,
                                    shrinkWrap: true,
                                    itemBuilder: (context, index) {
                                      Order order = _orders[OrderStatus.doerProcessing]![index];
                                      return Column(
                                        children: [
                                          DealRecord(
                                            order: order,
                                            onTap: () async {
                                              context.loaderOverlay.show();
                                              Payment? payment =
                                                  await Payment.fetchPaymentDetails(context, id: order.id);
                                              if (context.mounted) {
                                                Partner partner =
                                                    (await Order.fetchOwnerData(context, id: order.id))[0];
                                                if (context.mounted) {
                                                  context.loaderOverlay.hide();
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder: (context) {
                                                        return WaitingDealScreen(
                                                          order: order,
                                                          partner: partner,
                                                          replyDetails: null,
                                                          payment: payment,
                                                          isOwner: false,
                                                        );
                                                      },
                                                    ),
                                                  );
                                                }
                                              }
                                            },
                                          ),
                                          index != _orders[OrderStatus.doerProcessing]!.length - 1 ||
                                                  _orders[OrderStatus.doerProcessing]!.length < 4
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
                              _fetch(OrderStatus.doerPaying);
                            },
                            footer: buildCustomFooter(
                              hide: _orders[OrderStatus.doerPaying]!.isNotEmpty &&
                                  _orders[OrderStatus.doerPaying]!.length < 4,
                            ),
                            controller: _refreshController[OrderStatus.doerPaying]!,
                            child: _orders[OrderStatus.doerPaying]!.isEmpty
                                ? const NoRecord()
                                : ListView.builder(
                                    itemCount: _orders[OrderStatus.doerPaying]!.length,
                                    itemBuilder: (context, index) {
                                      Order order = _orders[OrderStatus.doerPaying]![index];
                                      return Column(
                                        children: [
                                          DealRecord(
                                            order: order,
                                            onTap: () async {
                                              context.loaderOverlay.show();
                                              Payment? payment =
                                                  await Payment.fetchPaymentDetails(context, id: order.id);
                                              if (context.mounted) {
                                                Partner partner =
                                                    (await Order.fetchOwnerData(context, id: order.id))[0];
                                                if (context.mounted) {
                                                  context.loaderOverlay.hide();
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder: (context) {
                                                        return WaitingDealScreen(
                                                          order: order,
                                                          partner: partner,
                                                          replyDetails: null,
                                                          payment: payment,
                                                          isOwner: false,
                                                          enableReminder: true,
                                                        );
                                                      },
                                                    ),
                                                  );
                                                }
                                              }
                                            },
                                          ),
                                          index != _orders[OrderStatus.doerPaying]!.length - 1 ||
                                                  _orders[OrderStatus.doerPaying]!.length < 4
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
                              _fetch(OrderStatus.doerRating);
                            },
                            footer: buildCustomFooter(
                              hide: _orders[OrderStatus.doerRating]!.isNotEmpty &&
                                  _orders[OrderStatus.doerRating]!.length < 4,
                            ),
                            controller: _refreshController[OrderStatus.doerRating]!,
                            child: _orders[OrderStatus.doerRating]!.isEmpty
                                ? const NoRecord()
                                : ListView.builder(
                                    itemCount: _orders[OrderStatus.doerRating]!.length,
                                    itemBuilder: (context, index) {
                                      Order order = _orders[OrderStatus.doerRating]![index];
                                      return Column(
                                        children: [
                                          DealRecord(
                                            order: order,
                                            onTap: () async {
                                              context.loaderOverlay.show();
                                              Partner partner = (await Order.fetchOwnerData(context, id: order.id))[0];
                                              if (context.mounted) {
                                                Payment? payment =
                                                    (await Payment.fetchPaymentDetails(context, id: order.id));
                                                if (context.mounted) {
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder: (context) {
                                                        return ReviewScreen(
                                                          order: order,
                                                          partner: partner,
                                                          isOwner: false,
                                                          payment: payment,
                                                        );
                                                      },
                                                    ),
                                                  );
                                                  context.loaderOverlay.hide();
                                                }
                                              }
                                            },
                                          ),
                                          index != _orders[OrderStatus.doerRating]!.length - 1 ||
                                                  _orders[OrderStatus.doerRating]!.length < 4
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
                              _fetch(OrderStatus.doerReplying);
                            },
                            footer: buildCustomFooter(
                              hide: _orders[OrderStatus.doerReplying]!.isNotEmpty &&
                                  _orders[OrderStatus.doerReplying]!.length < 4,
                            ),
                            controller: _refreshController[OrderStatus.doerReplying]!,
                            child: _orders[OrderStatus.doerReplying]!.isEmpty
                                ? const NoRecord()
                                : ListView.builder(
                                    itemCount: _orders[OrderStatus.doerReplying]!.length,
                                    itemBuilder: (context, index) {
                                      Order order = _orders[OrderStatus.doerReplying]![index];
                                      return Column(
                                        children: [
                                          DealRecord(
                                            order: order,
                                            onTap: () async {
                                              context.loaderOverlay.show();
                                              Map<String, dynamic>? replyDetails =
                                                  await Order.getDealReplyDetails(context, id: order.id);
                                              Payment? payment;
                                              Order? cancelledOrder;
                                              if (context.mounted) {
                                                if (replyDetails != null) {
                                                  payment = await Payment.fetchPaymentDetails(context,
                                                      id: replyDetails['deal_id']);
                                                  if (context.mounted) {
                                                    cancelledOrder = order.statusId == 19
                                                        ? (await Order.getDealById(context,
                                                            id: replyDetails['deal_id']))
                                                        : null;
                                                  }
                                                }
                                                if (context.mounted) {
                                                  Partner partner =
                                                      (await Order.fetchOwnerData(context, id: order.id))[0];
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
                                                            isOwner: false,
                                                          );
                                                        },
                                                      ),
                                                    );
                                                    context.loaderOverlay.hide();
                                                  }
                                                }
                                              }
                                            },
                                          ),
                                          index != _orders[OrderStatus.doerReplying]!.length - 1 ||
                                                  _orders[OrderStatus.doerReplying]!.length < 4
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
