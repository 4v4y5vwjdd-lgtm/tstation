import 'dart:collection';

import 'package:flutter/material.dart';

import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import '../../../config/definition.dart';
import '../../../enums/mystery_order_status.dart';
import '../../../enums/network_status.dart';
import '../../../enums/order_status.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/cancellation.dart';
import '../../../models/mystery_order.dart';
import '../../../models/mystery_payment.dart';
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
import '../../order/apis/mystery_order_api.dart';
import '../mystery_deal_record/cancelled_mystery_screen.dart';
import '../mystery_deal_record/completed_mystery_screen.dart';
import '../mystery_deal_record/mystery_review_screen.dart';
import '../widgets/cancel_record.dart';
import '../widgets/deal_record.dart';
import '../widgets/mystery_order_detail_card.dart';
import '../widgets/no_record.dart';

import 'review_screen.dart';
import 'static_records/cancelled_deal_screen.dart';
import 'static_records/completed_deal_screen.dart';

class PartnerPostDealScreen extends StatefulWidget {
  final int tabIndex;
  final int partnerId;
  const PartnerPostDealScreen({
    super.key,
    required this.tabIndex,
    required this.partnerId,
  });

  @override
  State<PartnerPostDealScreen> createState() => _PartnerPostDealScreenState();
}

class _PartnerPostDealScreenState extends State<PartnerPostDealScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 2,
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
    OrderStatus.partnerPostStatuses.map((status) => MapEntry(status, 1)),
  );

  OrderStatus _getStatusFromIndex(int index) {
    return OrderStatus.partnerPostStatuses[index.clamp(0, OrderStatus.partnerPostStatuses.length - 1)];
  }

  final Map<OrderStatus, ptr.RefreshController> _refreshController = Map.fromEntries(
    OrderStatus.partnerPostStatuses.map((status) => MapEntry(status, ptr.RefreshController(initialRefresh: false))),
  );

  /// Fetching status for each tab
  final Map<OrderStatus, bool> _isFetching = Map.fromEntries(
    OrderStatus.partnerPostStatuses.map((status) => MapEntry(status, false)),
  );

  late int _currentPage = widget.tabIndex;
  late OrderStatus _currentPageStatus = _getStatusFromIndex(_currentPage);
  PaginatedData<List<dynamic>>? _response;
  final GlobalKey formKey = GlobalKey<FormState>();

  final List<bool> _canScroll = List.filled(2, false);
  final List<ScrollController> _scrollController = List.generate(2, (_) => ScrollController());

  final Map<OrderStatus, bool> _dealHasNext = {};
  final Map<OrderStatus, bool> _mysteryHasNext = {};
  final Map<OrderStatus, int> _mysteryPage = {};

  final User user = GetIt.instance.get<User>();
  Partner? partner;

  final List<bool> _selected = [true, false, false];

  Future<void> _fetch(OrderStatus status, {String? filter}) async {
    if (_isFetching[status]!) return;
    bool dealDone = !_dealHasNext[status]!;
    bool mysteryDone = status == OrderStatus.dealerCancelDealing || !_mysteryHasNext[status]!;
    if (dealDone && mysteryDone) {
      _refreshController[status]!.loadNoData();
      return;
    }
    _isFetching[status] = true;
    PaginatedData<List<dynamic>>? response;
    List<dynamic> combinedData = [];
    try {
      if (context.mounted) {
        /*response = status == OrderStatus.dealerCancelDealing
            ? await User.fetchCancellationHistory(
                context,
                userId: widget.partnerId,
                page: _page[status]!,
                filter: filter ?? 'all',
              )
            : await User.fetchUserDealHistory(
                context,
                userId: widget.partnerId,
                status: status,
                page: _page[status]!,
                sort: 'review',
              );*/
        if(status == OrderStatus.dealerCancelDealing){
          var orderResponse = await User.fetchCancellationHistory(
            context,
            userId: widget.partnerId,
            page: _page[status]!,
            filter: filter ?? 'all',
          );
          if (orderResponse != null) {
            combinedData.addAll(orderResponse.data);
            _dealHasNext[status] = orderResponse.hasNextPage();
            _page[status] = _page[status]! + 1;
          }
          _mysteryHasNext[status] = false;
        }else{
          final res= await Future.wait([
            _dealHasNext[status]!?User.fetchUserDealHistory(
              context,
              userId: widget.partnerId,
              status: status,
              page: _page[status]!,
              sort: 'review',
            ): Future.value(null),
            _mysteryHasNext[status]! ? MysteryOrderApi.getMyOrdersByStatus(
                status: MysteryOrderStatus.complete,
                page: _page[status]!,
                sort: 'review') : Future.value(null),
          ]);
          if (res[0] != null) {
            var dRes = res[0] as PaginatedData<List<dynamic>>;
            combinedData.addAll(dRes.data);
            _dealHasNext[status] = dRes.hasNextPage();
            _page[status] = _page[status]! + 1;
          }
          // 处理盲盒结果
          if (res[1] != null) {
            var mRes = res[1] as PaginatedData<List<dynamic>>;
            combinedData.addAll(mRes.data);
            _mysteryHasNext[status] = mRes.hasNextPage();
            _mysteryPage[status] = _mysteryPage[status]! + 1;
          }

        }
      }
      // _response = response;
      // _response = combinedData;
      // if (_response != null) _records[status]!.addAll(_response!.data);
      setState(() {
        _records[status]!.addAll(combinedData);
        /*_page.update(
          status,
          (value) => ++value,
          ifAbsent: () => 1,
        );*/
        _isFetching[status] = false;
      });
      if (!_dealHasNext[status]! && !_mysteryHasNext[status]!) {
        _refreshController[status]!.loadNoData();
      } else {
        _refreshController[status]!.loadComplete();
      }
      // Wait for scroll controller to get the max extent of the page
      await Future.delayed(const Duration(milliseconds: 50));
      _scrollListener();
    } on InternetConnectionException catch (_) {
      // Handled by NetworkAware widget
    } catch (e, s) {
      debugPrintStack(stackTrace: s);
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
      _mysteryPage[_currentPageStatus] = 1;
      _dealHasNext[_currentPageStatus] = true;
      _mysteryHasNext[_currentPageStatus] = true;
      _page.update(
        _currentPageStatus,
        (value) => 1,
        ifAbsent: () => 1,
      );
    });
    _refreshController[_currentPageStatus]!.resetNoData();
    await _fetch(_currentPageStatus);
    _refreshController[_currentPageStatus]!.refreshCompleted(resetFooterState: false);
  }

  void _scrollListener() {
    setState(() {
      if (_scrollController[_currentPage].hasClients && _scrollController[_currentPage].position.maxScrollExtent > 0) {
        _canScroll[_currentPage] = true;
      } else {
        _canScroll[_currentPage] = false;
      }
    });
  }

  @override
  void initState() {
    for (var status in OrderStatus.partnerPostStatuses) {
      _dealHasNext[status] = true;
      _mysteryHasNext[status] = true;
      _mysteryPage[status] = 1;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      for (int i = 0; i < 2; i++) {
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
          L10n.of(context)!.postDeal,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          physics: const NeverScrollableScrollPhysics(),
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
                            fontSize: 14,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.cancelDeal.split(RegExp(r' '))[0],
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.paragraph,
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
                        builder: (context) => PartnerPostDealScreen(tabIndex: _currentPage, partnerId: widget.partnerId),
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
                            _fetch(OrderStatus.dealerDone);
                          },
                          footer: customFooter(
                            hide: !_canScroll[0],
                          ),
                          controller: _refreshController[OrderStatus.dealerDone]!,
                          child: _isFetching[OrderStatus.dealerDone]!
                              ? Container()
                              : _records[OrderStatus.dealerDone]!.isEmpty
                                  ? const NoRecord()
                                  : ListView.builder(
                                      controller: _scrollController[0],
                                      physics: const AlwaysScrollableScrollPhysics(),
                                      itemCount: _records[OrderStatus.dealerDone]!.length,
                                      itemBuilder: (context, index) {
                                        dynamic order = _records[OrderStatus.dealerDone]![index];
                                        if(order is Order){
                                          return Column(
                                            children: [
                                              DealRecord(
                                                order: order,
                                                showBorder: true,
                                                disableUsername: true,
                                                customTime: order.reviews.where((e) => e.recipientId == widget.partnerId).firstOrNull?.createTime ??
                                                    DateTime(1980, 1, 1, 0, 0),
                                                onTap: () async {
                                                  context.loaderOverlay.show();
                                                  Partner doer = order.finalApplicant!;
                                                  Review? review = await Order.getReview(recipientId: order.owner!.id, dealId: order.id);
                                                  // No review will be displayed in completed deal page
                                                  if ((review?.published ?? true) ||
                                                      user.id == review?.reviewerId ||
                                                      (user.id != review?.reviewerId && user.id != review?.recipientId)) {
                                                    if (!context.mounted) return;
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                        builder: (context) => CompletedDealScreen(
                                                          order: order,
                                                          review: review,
                                                          doRecord: false,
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
                                                              partner: doer,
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
                                              )
                                            ],
                                          );
                                        }else{
                                          return Column(
                                            children: [
                                              InkWell(
                                                onTap: () => _handleMysteryOrderTap(order),
                                                // 抽取盲盒点击逻辑
                                                child: MysteryOrderDetailCard(
                                                    order: order),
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
                            String filter = 'all';
                            if (_selected[1]) {
                              filter = 'cancel';
                            } else if (_selected[1]) {
                              filter = 'gotCancelled';
                            }
                            _fetch(
                              OrderStatus.dealerCancelDealing,
                              filter: filter,
                            );
                          },
                          footer: customFooter(
                            hide: !_canScroll[1],
                          ),
                          controller: _refreshController[OrderStatus.dealerCancelDealing]!,
                          child: _isFetching[OrderStatus.dealerCancelDealing]!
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
                                                _page[OrderStatus.dealerCancelDealing] = 1;
                                                _records[OrderStatus.dealerCancelDealing]!.clear();
                                                _fetch(OrderStatus.dealerCancelDealing, filter: 'all');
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
                                                _page[OrderStatus.dealerCancelDealing] = 1;
                                                _records[OrderStatus.dealerCancelDealing]!.clear();
                                                _fetch(OrderStatus.dealerCancelDealing, filter: 'cancel');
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
                                                _page[OrderStatus.dealerCancelDealing] = 1;
                                                _records[OrderStatus.dealerCancelDealing]!.clear();
                                                _fetch(OrderStatus.dealerCancelDealing, filter: 'gotCancelled');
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
                                    for (Cancellation cancellation in _records[OrderStatus.dealerCancelDealing]!) ...[
                                      partner != null
                                          ? CancelRecord(
                                              cancellation: cancellation,
                                              user: partner!,
                                              onTap: () async {
                                                if(cancellation.type == 'deal'){
                                                  handleCancelDealOnTap(context, cancellation);
                                                }else{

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
                      for (var status in OrderStatus.partnerPostStatuses)
                        ptr.SmartRefresher(
                          enablePullDown: true,
                          enablePullUp: true,
                          onRefresh: _refresh,
                          onLoading: () {
                            _fetch(status);
                          },
                          footer: customFooter(
                            hide: !_canScroll[OrderStatus.partnerPostStatuses.indexOf(status)],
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
  Future<void> _handleMysteryOrderTap(MysteryOrder order) async {
    context.loaderOverlay.show();
    try {
      var res = await Future.wait([
        Order.getReview(recipientId: order.owner!.id, dealId: order.id),
        MysteryPayment.fetchPaymentDetails(orderId: order.id)
      ]);
      Review? review = res[0] as Review?;
      MysteryPayment? payment = res[1] as MysteryPayment?;
      if(!mounted)return;
      if (order.orderStatus == MysteryOrderStatus.complete.id) {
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
              isOwner: false,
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
          ? cancellation.partner.id
          : cancellation.cancelUser.id,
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
    if (!context.mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => CancelledMysteryScreen(
            order: order,
            payment: payment,
            cancellation: cancellation,
            userId: widget.partnerId),
      ),
    );
    context.loaderOverlay.hide();
  }
}
