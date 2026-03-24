import 'package:flutter/material.dart';

import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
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
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../utils/network.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/network_aware.dart';
import '../../authentication/authentication_screen.dart';
import '../../order/apis/mystery_debate_api.dart';
import '../../order/apis/mystery_order_api.dart';
import '../mystery_deal_record/cancelled_mystery_screen.dart';
import '../mystery_deal_record/completed_mystery_screen.dart';
import '../mystery_deal_record/failed_mystery_screen.dart';
import '../mystery_deal_record/mystery_review_screen.dart';
import '../widgets/cancel_record.dart';
import '../widgets/deal_record.dart';
import '../widgets/mystery_order_detail_card.dart';
import '../widgets/no_record.dart';

import 'review_screen.dart';
import 'static_records/cancelled_deal_screen.dart';
import 'static_records/completed_deal_screen.dart';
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
            filter: filter ?? 'all',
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
              StreamProvider<NetworkStatus>(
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
                                        dynamic order = _records[OrderStatus.doerDone]![index];
                                        if(order is Order){
                                          return DealRecord(
                                            order: order,
                                            showBorder: true,
                                            customTime: order.reviews.where((e) => e.recipientId == widget.partnerId).firstOrNull?.createTime ??
                                                DateTime(1980, 1, 1),
                                            onTap: () async {
                                              context.loaderOverlay.show();
                                              Partner doer = order.finalApplicant!;
                                              Review? review = await Order.getReview(recipientId: doer.id, dealId: order.id);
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
                                        }else if(order is MysteryOrder){
                                          return Column(
                                            children: [
                                              InkWell(
                                                onTap: () => _handleMysteryOrderTap(order),
                                                // 抽取盲盒点击逻辑
                                                child: MysteryOrderDetailCard(
                                                    order: order, isPublisher: order.owner?.id == user.id,),
                                              )
                                            ],
                                          );
                                        }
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
                                        dynamic order = _records[OrderStatus.doerFail]![index];
                                        if(order is Order){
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
                                        }else if(order is MysteryOrder){
                                          return MysteryOrderDetailCard(order: order,
                                            onTap: ()=>handleFailedMysteryOnTap(context, order),
                                          isPublisher: order.owner?.id == user.id,);
                                        }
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
                            String filter = 'all';
                            if (_selected[1]) {
                              filter = 'cancel';
                            } else if (_selected[1]) {
                              filter = 'gotCancelled';
                            }
                            _fetch(
                              OrderStatus.doerCancelDealing,
                              filter: filter,
                            );
                          },
                          footer: customFooter(
                            hide: !_canScroll[2],
                          ),
                          controller: _refreshController[OrderStatus.doerCancelDealing]!,
                          child: _isFetching[OrderStatus.doerCancelDealing]!
                              ? Container()
                              : ListView(
                                  controller: _scrollController[1],
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  children: [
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
                                    for (Cancellation cancellation in _records[OrderStatus.doerCancelDealing]!) ...[
                                      partner != null
                                          ? CancelRecord(
                                              cancellation: cancellation,
                                              user: partner!,
                                              onTap: () async {
                                                if(cancellation.type == 'deal'){
                                                  handleCancelDealOnTap(context, cancellation);
                                                }else{
                                                  handleCancelMysteryOnTap(context, cancellation);
                                                }
                                              },
                                            )
                                          : Container()
                                    ]
                                  ],
                                ),
                        ),
                      )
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
              ),
            ],
          ),
        ),
      ),
    );
  }
  Future<void> _handleMysteryOrderTap(MysteryOrder order) async {
    context.loaderOverlay.show();
    try {
      var res = await Future.wait([
        Order.getReview(recipientId: order.owner!.id, dealId: order.id, type: OrderType.mystery.name),
        MysteryPayment.fetchPaymentDetails(orderId: order.id),
        reviewed(order.id, OrderType.mystery.name)
      ]);
      Review? review = res[0] as Review?;
      MysteryPayment? payment = res[1] as MysteryPayment?;
      bool isReview = res[2] as bool;
      if(!mounted)return;
      if (order.orderStatus == MysteryOrderStatus.complete.id || isReview) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => CompletedMysteryScreen(
              order: order,
              review: review,
              doRecord: true,
              payment: payment,
            ),
          ),
        );
      } else {
        // 如果未评价，跳转评价页面
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => MysteryReviewScreen(
              order: order,
              partner: order.applicant!,
              payment: payment,
              isOwner: true,
            ),
          ),
        );
      }
    } finally {
      context.loaderOverlay.hide();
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

  Future<void> handleFailedMysteryOnTap(BuildContext context, MysteryOrder order) async{
    context.loaderOverlay.show();
    final res = await Future.wait([
      MysteryOrderApi.getOrderById(
          orderId: order.id
      ),
      MysteryPayment.fetchPaymentDetails(
        orderId: order.id,
      ),
      MysteryDebateApi.getDebate(orderId: order.id)
    ]);
    MysteryOrder? newOrder = res[0] as MysteryOrder?;
    MysteryPayment? payment =  res[1] as MysteryPayment?;
    MysteryNotComplete notComplete = res[2] as MysteryNotComplete;
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FailedMysteryScreen(isOwner: true, payment: payment, notCompleted: notComplete, order: newOrder,)
      ),
    );
    context.loaderOverlay.hide();
  }
  
  Future<bool> reviewed(int dealId, String type) async{
    final res = await  Api().get(path: 'api/review/reviewed/$dealId', queries: {'type': type});
    getIt.get<Logger>().d(res);
    if(res?.success ?? false){
      return res!.data!['review'];
    }
    return false;
  }
}
