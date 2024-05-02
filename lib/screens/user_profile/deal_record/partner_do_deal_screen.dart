import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';

import '../../../config/definition.dart';
import '../../../enums/network_status.dart';
import '../../../enums/order_status.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/cancellation.dart';
import '../../../models/not_completed.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/partner.dart';
import '../../../models/payment.dart';
import '../../../models/review.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../utils/network.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/network_aware.dart';
import '../widgets/cancel_record.dart';
import '../widgets/deal_record.dart';
import '../widgets/no_record.dart';
import 'review_screen.dart';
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

  final Map<OrderStatus, List<dynamic>> _records = {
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
  final Map<OrderStatus, bool> _isFetching = Map.fromEntries(
    OrderStatus.partnerDoStatuses.map((status) => MapEntry(status, false)),
  );

  late int _currentPage = widget.tabIndex;
  late OrderStatus _currentPageStatus = _getStatusFromIndex(_currentPage);
  PaginatedData<List<dynamic>>? _response;
  final GlobalKey formKey = GlobalKey<FormState>();
  final List<bool> _canScroll = List.filled(3, false);
  final List<ScrollController> _scrollController = List.generate(3, (_) => ScrollController());

  final User user = GetIt.instance.get<User>();
  Partner? partner;

  Future<void> _fetch(OrderStatus status) async {
    if (_isFetching[status]!) return;
    _isFetching[status] = true;
    PaginatedData<List<dynamic>>? response;
    try {
      if (context.mounted) {
        response = status == OrderStatus.doerCancelDealing
            ? await User.fetchCancellationHistory(
                context,
                isPost: false,
                userId: widget.partnerId,
                page: _page[status]!,
              )
            : await User.fetchUserAcceptDealHistory(
                context,
                userId: widget.partnerId,
                acceptStatus: status,
                page: _page[status]!,
                sort: status == OrderStatus.doerDone ? 'review' : null,
              );
      }
      _response = response;
      if (_response != null) _records[status]!.addAll(_response!.data);
      setState(() {
        _page.update(
          status,
          (value) => ++value,
          ifAbsent: () => 1,
        );
        _isFetching[status] = false;
      });
      if (!_response!.hasNextPage()) {
        _refreshController[status]!.loadNoData();
      } else {
        _refreshController[status]!.loadComplete();
      }
      // Wait for scroll controller to get the max extent of the page
      await Future.delayed(const Duration(milliseconds: 50));
      _scrollListener();
    } on InternetConnectionException catch (_) {
      // Handled by NetworkAware widget
    } catch (e) {
      if (mounted) AppToast.warn(L10n.of(context)!.noResult);
    } finally {}
  }

  Future<void> _refresh() async {
    setState(() {
      _records[_currentPageStatus]!.clear();
      _isFetching[_currentPageStatus] = false;
      _page.update(
        _currentPageStatus,
        (value) => 1,
        ifAbsent: () => 1,
      );
    });
    await _fetch(_currentPageStatus);
    _refreshController[_currentPageStatus]!.refreshCompleted(resetFooterState: true);
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      for (int i = 0; i < 3; i++) {
        await _fetch(_getStatusFromIndex(i));
      }
      partner = await Partner.fetchPartnerById(widget.partnerId);
      setState(() {});
      if (mounted) context.loaderOverlay.hide();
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

  void _scrollListener() {
    if (_scrollController[_currentPage].hasClients && _scrollController[_currentPage].position.maxScrollExtent > 0) {
      _canScroll[_currentPage] = true;
    } else {
      _canScroll[_currentPage] = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          L10n.of(context)!.doDeal,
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
                child: Theme(
                  data: ThemeData(
                    textTheme: GoogleFonts.getTextTheme(Global.settings['google_font_family']).merge(
                      const TextTheme(
                        bodySmall: TextStyle(letterSpacing: -0.3),
                        bodyMedium: TextStyle(letterSpacing: -0.3),
                        bodyLarge: TextStyle(letterSpacing: -0.3),
                      ),
                    ),
                  ),
                  child: TabBar(
                    onTap: (value) async {
                      setState(() {
                        _currentPage = value;
                        _scrollListener();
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
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelPadding: EdgeInsets.zero,
                    tabs: [
                      Tab(
                        child: Text(
                          L10n.of(context)!.completedDeal.split(RegExp(r' '))[0],
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.failedDeal.split(RegExp(r' '))[0],
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.cancelDeal.split(RegExp(r' '))[0],
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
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
                        _scrollListener();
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
                            hide: !_canScroll[0],
                          ),
                          controller: _refreshController[OrderStatus.doerDone]!,
                          child: _isFetching[OrderStatus.doerDone]!
                              ? Container()
                              : _records[OrderStatus.doerDone]!.isEmpty
                                  ? const NoRecord()
                                  : ListView.builder(
                                      controller: _scrollController[0],
                                      physics: const AlwaysScrollableScrollPhysics(),
                                      itemCount: _records[OrderStatus.doerDone]!.length,
                                      itemBuilder: (context, index) {
                                        Order order = _records[OrderStatus.doerDone]![index];
                                        return DealRecord(
                                          order: order,
                                          showBorder: true,
                                          customTime: order.reviews
                                                  .where((e) => e.recipientId == widget.partnerId)
                                                  .firstOrNull
                                                  ?.createTime ??
                                              DateTime(1980, 1, 1),
                                          onTap: () async {
                                            context.loaderOverlay.show();
                                            Partner doer = order.finalApplicant!;
                                            Review? review =
                                                await Order.getReview(recipientId: doer.id, dealId: order.id);
                                            if ((review?.published ?? true) ||
                                                user.id == review?.reviewerId ||
                                                (user.id != review?.reviewerId && user.id != review?.recipientId)) {
                                              if (!context.mounted) return;
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => CompletedDealScreen(
                                                    order: order,
                                                    review: review,
                                                    doRecord: true,
                                                  ),
                                                ),
                                              );
                                            } else {
                                              if (!context.mounted) return;
                                              genericDialog(
                                                context: context,
                                                title: L10n.of(context)!.reviewFirst,
                                                msg: L10n.of(context)!.checkAfterReview,
                                                buttonText: L10n.of(context)!.goToReview,
                                                onDismissed: () {
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder: (context) => ReviewScreen(
                                                        order: order,
                                                        partner: order.owner!,
                                                        payment: order.payment,
                                                        isOwner: user.id == order.owner!.id,
                                                      ),
                                                    ),
                                                  );
                                                },
                                              );
                                            }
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
                            hide: !_canScroll[1],
                          ),
                          controller: _refreshController[OrderStatus.doerFail]!,
                          child: _isFetching[OrderStatus.doerFail]!
                              ? Container()
                              : _records[OrderStatus.doerFail]!.isEmpty
                                  ? const NoRecord()
                                  : ListView.builder(
                                      controller: _scrollController[1],
                                      physics: const AlwaysScrollableScrollPhysics(),
                                      itemCount: _records[OrderStatus.doerFail]!.length,
                                      itemBuilder: (context, index) {
                                        Order order = _records[OrderStatus.doerFail]![index];
                                        return DealRecord(
                                          order: order,
                                          showBorder: true,
                                          onTap: () async {
                                            context.loaderOverlay.show();
                                            Payment? payment = await Payment.fetchPaymentDetails(
                                              dealId: order.id,
                                              doerId: order.finalApplicant!.id,
                                            );
                                            NotCompleted? notCompleted = await Order.fetchNotCompleted(id: order.id);
                                            if (!context.mounted) return;
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) => FailedDealScreen(
                                                  order: order,
                                                  payment: payment,
                                                  notCompleted: notCompleted!,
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
                            hide: !_canScroll[2],
                          ),
                          controller: _refreshController[OrderStatus.doerCancelDealing]!,
                          child: _isFetching[OrderStatus.doerCancelDealing]!
                              ? Container()
                              : _records[OrderStatus.doerCancelDealing]!.isEmpty
                                  ? const NoRecord()
                                  : ListView.builder(
                                      controller: _scrollController[2],
                                      physics: const AlwaysScrollableScrollPhysics(),
                                      itemCount: _records[OrderStatus.doerCancelDealing]!.length,
                                      itemBuilder: (context, index) {
                                        Cancellation cancellation = _records[OrderStatus.doerCancelDealing]![index];
                                        return partner != null
                                            ? CancelRecord(
                                                cancellation: cancellation,
                                                user: partner!,
                                                onTap: () async {
                                                  context.loaderOverlay.show();
                                                  Order? order = await Order.getDealById(
                                                    context: context,
                                                    ids: cancellation.dealId,
                                                  );
                                                  Payment? payment = await Payment.fetchPaymentDetails(
                                                    dealId: order!.id,
                                                    doerId: widget.partnerId == cancellation.cancelUser.id
                                                        ? cancellation.cancelUser.id
                                                        : cancellation.partner.id,
                                                  );
                                                  if (!context.mounted) return;
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder: (context) => CancelledDealScreen(
                                                        order: order,
                                                        payment: payment,
                                                        cancellation: cancellation,
                                                        userId: widget.partnerId,
                                                      ),
                                                    ),
                                                  );
                                                  context.loaderOverlay.hide();
                                                },
                                              )
                                            : Container();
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
                      for (var status in OrderStatus.partnerDoStatuses)
                        ptr.SmartRefresher(
                          enablePullDown: true,
                          enablePullUp: true,
                          onRefresh: _refresh,
                          onLoading: () {
                            _fetch(status);
                          },
                          footer: customFooter(
                            hide: !_canScroll[OrderStatus.partnerDoStatuses.indexOf(status)],
                          ),
                          controller: _refreshController[status]!,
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
