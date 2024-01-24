import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';

import '../../../enums/network_status.dart';
import '../../../enums/order_status.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/partner.dart';
import '../../../models/payment.dart';
import '../../../models/review.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/network.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/network_aware.dart';
import '../widgets/deal_record.dart';
import '../widgets/no_record.dart';
import 'static_records/cancelled_deal_screen.dart';
import 'static_records/completed_deal_screen.dart';
import 'static_records/failed_deal_screen.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

class PartnerDoDealScreen extends StatefulWidget {
  final int tabIndex;
  final int partnerId;
  const PartnerDoDealScreen({
    super.key,
    required this.tabIndex,
    required this.partnerId,
  });

  @override
  State<PartnerDoDealScreen> createState() => _PartnerDoDealScreenState();
}

class _PartnerDoDealScreenState extends State<PartnerDoDealScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 3,
    vsync: this,
    initialIndex: widget.tabIndex,
  );
  late final PageController _pageController = PageController(
    initialPage: widget.tabIndex,
  );

  final Map<OrderStatus, List<dynamic>> _orders = {
    for (var status in OrderStatus.values) status: [],
  };

  final Map<OrderStatus, int> _page = Map.fromEntries(
    OrderStatus.partnerDoStatuses.map((status) => MapEntry(status, 1)),
  );

  OrderStatus _getStatusFromIndex(int index) {
    return OrderStatus.partnerDoStatuses[index.clamp(0, OrderStatus.partnerDoStatuses.length - 1)];
  }

  final Map<OrderStatus, ptr.RefreshController> _refreshController = Map.fromEntries(
    OrderStatus.partnerDoStatuses.map((status) => MapEntry(status, ptr.RefreshController(initialRefresh: false))),
  );
  bool _isFetching = false; // Scroll fetching loading

  late int _currentPage = widget.tabIndex;
  late OrderStatus _currentPageStatus = _getStatusFromIndex(_currentPage);
  PaginatedData<List<Order>>? _response;
  final GlobalKey formKey = GlobalKey<FormState>();

  Future<void> _fetch(OrderStatus status) async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<Order>>? response;
    try {
      if (context.mounted) {
        response = await User.fetchUserAcceptDealHistory(
          context,
          userId: widget.partnerId,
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
      for (int i = 0; i < 3; i++) {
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
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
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
                      _currentPageStatus = _getStatusFromIndex(_currentPage);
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
                        L10n.of(context)!.completedDeal.split(RegExp(r' '))[0],
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColor.paragraph,
                        ),
                      ),
                    ),
                    Tab(
                      child: Text(
                        L10n.of(context)!.failedDeal.split(RegExp(r' '))[0],
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColor.paragraph,
                        ),
                      ),
                    ),
                    Tab(
                      child: Text(
                        L10n.of(context)!.cancelDeal.split(RegExp(r' '))[0],
                        style: TextStyle(
                          color: AppColor.paragraph,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              StreamProvider<NetworkStatus>(
                create: (context) => NetworkStatusService.instance.networkStream,
                initialData: NetworkStatus.online,
                child: NetworkAware(
                  action: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => PartnerDoDealScreen(tabIndex: _currentPage, partnerId: widget.partnerId),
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
                            _fetch(OrderStatus.doerDone);
                          },
                          footer: customFooter(
                            hide:
                                _orders[OrderStatus.doerDone]!.isNotEmpty && _orders[OrderStatus.doerDone]!.length < 4,
                          ),
                          controller: _refreshController[OrderStatus.doerDone]!,
                          child: _orders[OrderStatus.doerDone]!.isEmpty
                              ? const NoRecord()
                              : ListView.builder(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  itemCount: _orders[OrderStatus.doerDone]!.length,
                                  itemBuilder: (context, index) {
                                    Order order = _orders[OrderStatus.doerDone]![index];
                                    return DealRecord(
                                      order: order,
                                      showBorder: true,
                                      onTap: () async {
                                        context.loaderOverlay.show();
                                        Payment? payment = await Payment.fetchPaymentDetails(context, id: order.id);
                                        if (!context.mounted) return;
                                        Partner partner =
                                            (await Order.fetchApplicantsData(context, id: order.id))[0][0];
                                        if (!context.mounted) return;
                                        Partner redirectTarget = (await Order.fetchOwnerData(context, id: order.id))[0];
                                        if (!context.mounted) return;
                                        Review? review =
                                            await Order.getReview(context, userId: partner.id, dealId: order.id);
                                        if (!context.mounted) return;
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) => CompletedDealScreen(
                                              order: order,
                                              partner: partner,
                                              redirectTarget: redirectTarget,
                                              review: review,
                                              payment: payment,
                                              enablePaymentDetails: false,
                                              isOwner: false,
                                            ),
                                          ),
                                        );
                                        context.loaderOverlay.hide();
                                      },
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
                            _fetch(OrderStatus.doerFail);
                          },
                          footer: customFooter(
                            hide:
                                _orders[OrderStatus.doerFail]!.isNotEmpty && _orders[OrderStatus.doerFail]!.length < 4,
                          ),
                          controller: _refreshController[OrderStatus.doerFail]!,
                          child: _orders[OrderStatus.doerFail]!.isEmpty
                              ? const NoRecord()
                              : ListView.builder(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  itemCount: _orders[OrderStatus.doerFail]!.length,
                                  itemBuilder: (context, index) {
                                    Order order = _orders[OrderStatus.doerFail]![index];
                                    return DealRecord(
                                      order: order,
                                      showBorder: true,
                                      onTap: () async {
                                        context.loaderOverlay.show();
                                        Payment? payment = await Payment.fetchPaymentDetails(context, id: order.id);
                                        if (!context.mounted) return;
                                        Map<String, dynamic>? replyDetails =
                                            await Order.getDealReplyDetails(context, id: order.id);
                                        if (!context.mounted) return;
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) => FailedDealScreen(
                                              order: order,
                                              payment: payment,
                                              replyDetails: replyDetails ?? {},
                                              isOwner: false,
                                            ),
                                          ),
                                        );
                                        context.loaderOverlay.hide();
                                      },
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
                            _fetch(OrderStatus.doerCancelDealing);
                          },
                          footer: customFooter(
                            hide: _orders[OrderStatus.doerCancelDealing]!.isNotEmpty &&
                                _orders[OrderStatus.doerCancelDealing]!.length < 4,
                          ),
                          controller: _refreshController[OrderStatus.doerCancelDealing]!,
                          child: _orders[OrderStatus.doerCancelDealing]!.isEmpty
                              ? const NoRecord()
                              : ListView.builder(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  itemCount: _orders[OrderStatus.doerCancelDealing]!.length,
                                  itemBuilder: (context, index) {
                                    Order order = _orders[OrderStatus.doerCancelDealing]![index];
                                    return DealRecord(
                                      order: order,
                                      showBorder: true,
                                      onTap: () async {
                                        context.loaderOverlay.show();
                                        Payment? payment = await Payment.fetchPaymentDetails(context, id: order.id);
                                        if (!context.mounted) return;
                                        Map<String, dynamic>? replyDetails =
                                            await Order.getDealReplyDetails(context, id: order.id);
                                        if (!context.mounted) return;
                                        Partner dealer = (await Order.fetchOwnerData(context, id: order.id))[0];
                                        if (!context.mounted) return;
                                        Partner doer = (await Order.fetchApplicantsData(context, id: order.id))[0][0];
                                        if (!context.mounted) return;
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) => CancelledDealScreen(
                                              order: order,
                                              payment: payment,
                                              replyDetails: replyDetails ?? {},
                                              dealer: dealer,
                                              doer: doer,
                                              enablePaymentDetails: false,
                                            ),
                                          ),
                                        );
                                        context.loaderOverlay.hide();
                                      },
                                    );
                                  },
                                ),
                        ),
                      )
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
                      for (int i = 0; i < 3; i++)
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
    );
  }
}
