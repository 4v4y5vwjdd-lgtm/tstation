import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import '../../../config/definition.dart';
import '../../../enums/mystery_order_status.dart';
import '../../../enums/network_status.dart';
import '../../../enums/order_status.dart';
import '../../../enums/order_type.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/cancellation.dart';
import '../../../models/mystery_not_complete.dart';
import '../../../models/mystery_order.dart';
import '../../../models/mystery_payment.dart';
import '../../../models/not_completed.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/partner.dart';
import '../../../models/payment.dart';
import '../../../models/refund.dart';
import '../../../models/review.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/network.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/network_aware.dart';
import '../../order/apis/mystery_debate_api.dart';
import '../../order/apis/mystery_order_api.dart';
import '../mystery_deal_record/cancelled_mystery_screen.dart';
import '../mystery_deal_record/completed_mystery_screen.dart';
import '../mystery_deal_record/failed_mystery_screen.dart';
import '../mystery_deal_record/mystery_completed_review_public_screen.dart';
import '../mystery_deal_record/mystery_failed_review_public_screen.dart';
import '../mystery_deal_record/mystery_review_screen.dart';
import '../widgets/cancel_record.dart';
import '../widgets/deal_record.dart';
import '../widgets/mystery_order_detail_card.dart';
import '../widgets/no_record.dart';
import 'static_records/cancelled_deal_screen.dart';
import 'static_records/completed_deal_screen.dart';
import 'static_records/deal_completed_review_public_screen.dart';
import 'static_records/deal_failed_review_public_screen.dart';
import 'static_records/failed_deal_screen.dart';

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

  /// Pagination page number
  final Map<OrderStatus, int> _page = Map.fromEntries(
    OrderStatus.partnerDoStatuses.map((status) => MapEntry(status, 1)),
  );

  OrderStatus _getStatusFromIndex(int index) {
    return OrderStatus.partnerDoStatuses[index.clamp(0, OrderStatus.partnerDoStatuses.length - 1)];
  }

  final Map<OrderStatus, ptr.RefreshController> _refreshController = Map.fromEntries(
    OrderStatus.partnerDoStatuses.map((status) => MapEntry(status, ptr.RefreshController(initialRefresh: false))),
  );

  /// Fetching status for each tab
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

  final List<bool> _selected = [true, false, false];
  bool get _canViewOrderDetails => user.id == widget.partnerId;

  Future<void> _fetch(OrderStatus status, {String? filter}) async {
    if (_isFetching[status]!) return;
    _isFetching[status] = true;
    PaginatedData<List<dynamic>>? response;
    try {
      if (context.mounted) {
        if (status == OrderStatus.doerCancelDealing) {
          response = await User.fetchCancellationHistory(
            context,
            isPost: false,
            userId: widget.partnerId,
            page: _page[status]!,
            filter: filter ?? 'cancel',
          );
        } else if (status == OrderStatus.doerDone) {
          response = await User.getCompletedOrders(page: _page[status]!, isPost: false, userId: widget.partnerId);
        }else{
          response = await User.getFailedOrders(page: _page[status]!, userId: widget.partnerId);
        }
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
      if (!(_response?.hasNextPage() ?? false)) {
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
      _selected[0] = true;
      _selected[1] = false;
      _selected[2] = false;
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
          L10n.of(context)!.takeTime,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SafeArea(child: Column(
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
                      L10n.of(context)!.completedDeal2.split(RegExp(r' '))[0],
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColor.paragraph,
                      ),
                    ),
                  ),
                  Tab(
                    child: Text(
                      L10n.of(context)!.failedDeal2.split(RegExp(r' '))[0],
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColor.paragraph,
                      ),
                    ),
                  ),
                  Tab(
                    child: Text(
                      L10n.of(context)!.cancel.split(RegExp(r' '))[0],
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
          Expanded(child: StreamProvider<NetworkStatus>(
            create: (context) => NetworkStatusService.instance.networkStream,
            initialData: NetworkStatus.online,
            child: NetworkAware(
              /* action: () {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) => PartnerDoDealScreen(tabIndex: _currentPage, partnerId: widget.partnerId),
                      ),
                    );
                  },*/
              onlineChild: PageView(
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
                  ptr.SmartRefresher(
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
                      padding: EdgeInsets.fromLTRB(
                        0,
                        MysteryOrderDetailCard.listScreenTopPadding,
                        0,
                        8,
                      ),
                      itemCount: _records[OrderStatus.doerDone]!.length,
                      itemBuilder: (context, index) {
                        dynamic order = _records[OrderStatus.doerDone]![index];
                        if(order is Order){
                          return DealRecord(
                            order: order,
                            showBorder: true,
                            partnerProfileVisitorMinimal: !_canViewOrderDetails,
                            partnerProfileIsPost: false,
                            hideListingDetails: !_canViewOrderDetails,
                            showPartnerAvatar: _canViewOrderDetails,
                            customTime: order.reviews.where((e) => e.recipientId == widget.partnerId).firstOrNull?.createTime ??
                                DateTime(1980, 1, 1),
                            onTap: () => _openPartnerDoCompletedDeal(order),
                          );
                        }else if(order is MysteryOrder){
                          return MysteryOrderDetailCard(
                            order: order,
                            onTap: () => _openPartnerDoCompletedMystery(order),
                            isPublisher: order.owner?.id == user.id,
                            visitorSummaryMode: !_canViewOrderDetails,
                            partnerProfileIsPost: false,
                            horizontalListInset:
                            MysteryOrderDetailCard.listScreenHorizontalInset,
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  ptr.SmartRefresher(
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
                      padding: EdgeInsets.fromLTRB(
                        0,
                        MysteryOrderDetailCard.listScreenTopPadding,
                        0,
                        8,
                      ),
                      itemCount: _records[OrderStatus.doerFail]!.length,
                      itemBuilder: (context, index) {
                        dynamic order = _records[OrderStatus.doerFail]![index];
                        if (order is Order) {
                          return DealRecord(
                            order: order,
                            showBorder: true,
                            partnerProfileVisitorMinimal: !_canViewOrderDetails,
                            partnerProfileIsPost: false,
                            hideListingDetails: !_canViewOrderDetails,
                            showPartnerAvatar: _canViewOrderDetails,
                            onTap: () async {
                              context.loaderOverlay.show();
                              NotCompleted? notCompleted;
                              Payment? payment;
                              var loadOk = false;
                              try {
                                notCompleted =
                                await Order.fetchNotCompleted(id: order.id);
                                if (!context.mounted) return;
                                if (notCompleted == null) {
                                  AppToast.warn(L10n.of(context)!.noResult);
                                  return;
                                }
                                if (_canViewOrderDetails) {
                                  payment = await Payment.fetchPaymentDetails(
                                    dealId: order.id,
                                    doerId: order.finalApplicant!.id,
                                  );
                                  if (!context.mounted) return;
                                }
                                loadOk = true;
                              } catch (e, st) {
                                debugPrintStack(stackTrace: st);
                                if (context.mounted) {
                                  AppToast.warn(L10n.of(context)!.noResult);
                                }
                              } finally {
                                // 必须在 push 之前 hide，否则转圈会盖在新页面直到返回。
                                if (context.mounted) {
                                  context.loaderOverlay.hide();
                                }
                              }
                              if (!loadOk || !context.mounted) return;
                              if (_canViewOrderDetails) {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => FailedDealScreen(
                                      order: order,
                                      payment: payment,
                                      notCompleted: notCompleted!,
                                      isOwner: false,
                                      externalProfileVisit: false,
                                    ),
                                  ),
                                );
                              } else {
                                await Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        DealFailedReviewPublicScreen(
                                          order: order,
                                          notCompleted: notCompleted!,
                                        ),
                                  ),
                                );
                              }
                            },
                          );
                        } else if (order is MysteryOrder) {
                          return MysteryOrderDetailCard(
                            order: order,
                            onTap: () =>
                                handleFailedMysteryOnTap(context, order),
                            isPublisher: order.owner?.id == user.id,
                            visitorSummaryMode: !_canViewOrderDetails,
                            partnerProfileIsPost: false,
                            horizontalListInset:
                            MysteryOrderDetailCard.listScreenHorizontalInset,
                          );
                        }
                        return const SizedBox.shrink();
                      },
                    ),
                  ),
                  ptr.SmartRefresher(
                    enablePullDown: true,
                    enablePullUp: true,
                    onRefresh: _refresh,
                    onLoading: () {
                      _fetch(
                        OrderStatus.doerCancelDealing,
                        filter: 'cancel',
                      );
                    },
                    footer: customFooter(
                      hide: !_canScroll[2],
                    ),
                    controller: _refreshController[OrderStatus.doerCancelDealing]!,
                    child: _isFetching[OrderStatus.doerCancelDealing]!
                        ? Container()
                        : ListView(
                      controller: _scrollController[2],
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.fromLTRB(
                        0,
                        MysteryOrderDetailCard.listScreenTopPadding,
                        0,
                        8,
                      ),
                      children: [
                        /*
                        Container(
                          margin: const EdgeInsets.fromLTRB(8, 12, 8, 8),
                          child: Row(
                            children: [
                              TextButton(
                                onPressed: () {
                                  if (!_selected[0]) {
                                    _selected[0] = true;
                                    _selected[1] = false;
                                    _selected[2] = false;
                                    _page[OrderStatus.doerCancelDealing] = 1;
                                    _records[OrderStatus.doerCancelDealing]!.clear();
                                    _fetch(OrderStatus.doerCancelDealing, filter: 'all');
                                  }
                                },
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  L10n.of(context)!.all,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: _selected[0] ? AppColor.secondary : Colors.black,
                                  ),
                                ),
                              ),
                              const SizedBox(
                                width: 15,
                              ),
                              TextButton(
                                onPressed: () {
                                  if (!_selected[1]) {
                                    _selected[0] = false;
                                    _selected[1] = true;
                                    _selected[2] = false;
                                    _page[OrderStatus.doerCancelDealing] = 1;
                                    _records[OrderStatus.doerCancelDealing]!.clear();
                                    _fetch(OrderStatus.doerCancelDealing, filter: 'cancel');
                                  }
                                },
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '${L10n.of(context)!.proposeCancelDeal} ',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: _selected[1] ? AppColor.secondary : Colors.black,
                                        ),
                                      ),
                                      TextSpan(
                                        text: '(${Global.cancellationCount[1].toString()})',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: _selected[1] ? AppColor.secondary : AppColor.paragraph,
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(
                                width: 15,
                              ),
                              TextButton(
                                onPressed: () {
                                  if (!_selected[2]) {
                                    _selected[0] = false;
                                    _selected[1] = false;
                                    _selected[2] = true;
                                    _page[OrderStatus.doerCancelDealing] = 1;
                                    _records[OrderStatus.doerCancelDealing]!.clear();
                                    _fetch(OrderStatus.doerCancelDealing, filter: 'gotCancelled');
                                  }
                                },
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text.rich(
                                  TextSpan(
                                    children: [
                                      TextSpan(
                                        text: '${L10n.of(context)!.gotCancelled} ',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: _selected[2] ? AppColor.secondary : Colors.black,
                                        ),
                                      ),
                                      TextSpan(
                                        text: '(${Global.cancellationCount[2].toString()})',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: _selected[2] ? AppColor.secondary : AppColor.paragraph,
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        */
                        for (Cancellation cancellation in _records[OrderStatus.doerCancelDealing]!) ...[
                          partner != null
                              ? CancelRecord(
                            cancellation: cancellation,
                            user: partner!,
                            onTap: _canViewOrderDetails
                                ? () async {
                              if(cancellation.type == 'deal'){
                                handleCancelDealOnTap(context, cancellation);
                              }else{
                                handleCancelMysteryOnTap(context, cancellation);
                              }
                            }
                                : null,
                          )
                              : Container()
                        ]
                      ],
                    ),
                  ),
                ],
              ),
              offlineChild: Container() /*ExpandablePageView(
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
                  )*/,
            ),
          ),)
        ],
      )),
    );
  }
  Future<void> _openPartnerDoCompletedDeal(Order order) async {
    context.loaderOverlay.show();
    try {
      final Review? review = await Order.getReview(
          recipientId: order.finalApplicant!.id, dealId: order.id);
      if (!mounted) return;
      context.loaderOverlay.hide();
      if (!_canViewOrderDetails) {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => DealCompletedReviewPublicScreen(
              order: order,
              review: review,
              doRecord: true,
            ),
          ),
        );
        return;
      }
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => CompletedDealScreen(
            order: order,
            review: review,
            doRecord: true,
          ),
        ),
      );
    } finally {
      if (mounted) context.loaderOverlay.hide();
    }
  }

  Future<void> _openPartnerDoCompletedMystery(MysteryOrder order) async {
    context.loaderOverlay.show();
    try {
      final res = await Future.wait([
        Order.getReview(
          recipientId: order.applicant!.id,
          dealId: order.id,
          type: OrderType.mystery.name,
        ),
        Order.getReview(
          recipientId: widget.partnerId,
          dealId: order.id,
          type: OrderType.mystery.name,
        ),
        MysteryPayment.fetchPaymentDetails(orderId: order.id),
      ]);
      final Review? reviewOutgoing = res[0] as Review?;
      final Review? reviewIncoming = res[1] as Review?;
      final MysteryPayment? payment = res[2] as MysteryPayment?;
      if (!mounted) return;
      context.loaderOverlay.hide();

      if (!_canViewOrderDetails) {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => MysteryCompletedReviewPublicScreen(
              order: order,
              review: reviewIncoming,
              doRecord: true,
            ),
          ),
        );
        return;
      }

      final bool alreadyRatedOutgoing =
          reviewOutgoing != null && reviewOutgoing.rating != null;
      final bool orderFullyDone =
          order.orderStatus == MysteryOrderStatus.complete.id;

      if (orderFullyDone || alreadyRatedOutgoing) {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => CompletedMysteryScreen(
              order: order,
              review: reviewIncoming,
              doRecord: true,
              payment: payment,
            ),
          ),
        );
        return;
      }
      await Navigator.of(context)
          .push<bool>(
        MaterialPageRoute(
          builder: (context) => MysteryReviewScreen(
            order: order,
            partner: order.applicant!,
            payment: payment,
            isOwner: true,
          ),
        ),
      )
          .then((reviewed) async {
        if (reviewed == true && mounted) {
          setState(() {
            _records[OrderStatus.doerDone]!.clear();
            _page.update(OrderStatus.doerDone, (_) => 1, ifAbsent: () => 1);
          });
          _refreshController[OrderStatus.doerDone]!.resetNoData();
          await _fetch(OrderStatus.doerDone);
        }
      });
    } finally {
      if (mounted) context.loaderOverlay.hide();
    }
  }
  Future<void> handleCancelDealOnTap(BuildContext context, Cancellation cancellation) async{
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
    Refund? refund;
    if (payment != null && payment.refundedId != null) {
      refund = await Refund.fetchRefund(id: payment.refundedId!);
    }
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CancelledDealScreen(
          order: order,
          payment: payment,
          cancellation: cancellation,
          userId: widget.partnerId,
          refund: refund,
        ),
      ),
    );
    context.loaderOverlay.hide();
  }

  Future<void> handleCancelMysteryOnTap(BuildContext context, Cancellation cancellation) async{
    context.loaderOverlay.show();
    MysteryOrder? order = await MysteryOrderApi.getOrderById(
        orderId: cancellation.dealId
    );
    MysteryPayment? payment = await MysteryPayment.fetchPaymentDetails(
      orderId: order.id,
    );
    Refund? refund;
    if(payment != null && payment.refundedId != null){
      refund = await Refund.fetchRefund(id: payment.refundedId!);
    }
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CancelledMysteryScreen(
          order: order,
          payment: payment,
          cancellation: cancellation,
          userId: widget.partnerId,
          refund: refund,),
      ),
    );
    context.loaderOverlay.hide();
  }

  Future<void> handleFailedMysteryOnTap(
      BuildContext context, MysteryOrder order) async {
    context.loaderOverlay.show();
    MysteryOrder? newOrder;
    MysteryPayment? payment;
    MysteryNotComplete? notComplete;
    Refund? refund;
    var loadOk = false;
    try {
      final res = await Future.wait([
        MysteryOrderApi.getOrderById(orderId: order.id),
        MysteryPayment.fetchPaymentDetails(orderId: order.id),
        MysteryDebateApi.getDebate(orderId: order.id),
      ]);
      if (!context.mounted) return;
      newOrder = res[0] as MysteryOrder;
      payment = res[1] as MysteryPayment?;
      notComplete = res[2] as MysteryNotComplete;

      if(payment != null && payment.refundedId != null){
        refund = await Refund.fetchRefund(id: payment.refundedId!);
      }
      loadOk = true;
    } catch (e, st) {
      debugPrintStack(stackTrace: st);
      if (context.mounted) {
        AppToast.warn(L10n.of(context)!.noResult);
      }
    } finally {
      // 必须在 push 之前 hide：push 会阻塞到用户返回，否则转圈会盖在新页面上。
      if (context.mounted) context.loaderOverlay.hide();
    }
    if (!loadOk || !context.mounted) return;
    if (!_canViewOrderDetails) {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => MysteryFailedReviewPublicScreen(
            order: newOrder!,
            notCompleted: notComplete!,
          ),
        ),
      );
      return;
    }
    final bool isOwner = newOrder!.owner?.id == user.id;
    if(refund == null){
      AppToast.warn(L10n.of(context)!.noResult);
      return;
    }
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FailedMysteryScreen(
          isOwner: isOwner,
          payment: payment,
          notCompleted: notComplete!,
          order: newOrder,
          externalProfileVisit: false,
          refund:  refund!,
        ),
      ),
    );
  }

}
