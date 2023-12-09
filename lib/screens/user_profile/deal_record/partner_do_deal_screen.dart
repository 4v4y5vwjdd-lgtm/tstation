import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';

import '../../../enums/network_status.dart';
import '../../../enums/order_status.dart';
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
import '../../../utils/toast.dart';
import '../../../widgets/network_aware.dart';
import '../widgets/deal_record.dart';
import '../widgets/no_record.dart';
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

  final Map<OrderStatus, List<dynamic>> _deals = {
    for (var status in OrderStatus.values) status: [],
  };

  final Map<OrderStatus, bool> _hasMore = Map.fromEntries(
    OrderStatus.partnerDoStatuses.map((status) => MapEntry(status, true)),
  );

  final Map<OrderStatus, int> _page = Map.fromEntries(
    OrderStatus.partnerDoStatuses.map((status) => MapEntry(status, 1)),
  );

  OrderStatus _getStatusFromIndex(int index) {
    return OrderStatus.partnerDoStatuses[index.clamp(0, OrderStatus.partnerDoStatuses.length - 1)];
  }

  bool _isLoading = true; // Init & refresh loading
  bool _isFetching = false; // Scroll fetching loading
  List<ScrollController> _scrollController = [];

  late int _currentPage = widget.tabIndex;
  late OrderStatus currentPageStatus = _getStatusFromIndex(_currentPage);

  final GlobalKey formKey = GlobalKey<FormState>();

  Future<void> _fetchHistory(OrderStatus status) async {
    if (_isFetching) return;
    _isFetching = true;
    try {
      PaginatedData<List<Order>>? record = await User.fetchUserAcceptDealHistory(
        context,
        userId: widget.partnerId,
        acceptStatus: status,
        page: _page[status]!,
      );
      if (record!.data.isNotEmpty) {
        setState(() {
          if (!record.hasNextPage()) {
            _hasMore[status] = false;
          }
          _deals[status]!.addAll([...record.data]);
          _isFetching = false;
          _page.update(
            status,
            (value) => ++value,
            ifAbsent: () => 1,
          );
        });
      } else {
        setState(() {
          _isFetching = false;
          _hasMore[status] = false;
        });
      }
    } catch (e) {
      if (context.mounted) AppToast.warn(L10n.of(context)!.failedToRetrieve);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _isLoading = true;
      _isFetching = false;
      _hasMore[currentPageStatus] = true;
      _page.update(
        currentPageStatus,
        (value) => 1,
        ifAbsent: () => 1,
      );
      _deals[currentPageStatus] = [];
    });
    context.loaderOverlay.show();
    await _fetchHistory(currentPageStatus);
    _isLoading = false;
    if (context.mounted) context.loaderOverlay.hide();
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      for (int i = 0; i < 3; i++) {
        await _fetchHistory(_getStatusFromIndex(i));
      }
      if (context.mounted) context.loaderOverlay.hide();
      _isLoading = false;
      setState(() {});
    });

    _scrollController = List.generate(5, (index) => ScrollController());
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

    for (var controller in _scrollController) {
      // Controller for fetching on scroll
      controller.addListener(() async {
        if (controller.position.maxScrollExtent == controller.offset) {
          await _fetchHistory(currentPageStatus);
        }
      });
    }
    super.initState();
  }

  @override
  void dispose() {
    _tabController.dispose();
    _pageController.dispose();
    for (var controller in _scrollController) {
      controller.dispose();
    }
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
                        L10n.of(context)!.completedDeal,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColor.paragraph,
                        ),
                      ),
                    ),
                    Tab(
                      child: Text(
                        L10n.of(context)!.failedDeal,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColor.paragraph,
                        ),
                      ),
                    ),
                    Tab(
                      child: Text(
                        L10n.of(context)!.cancelDeal,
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
                create: (context) => NetworkStatusService().networkStatusController.stream,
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
                      !_isLoading
                          ? _deals[OrderStatus.doerDone]!.isNotEmpty
                              ? RefreshIndicator(
                                  onRefresh: _refresh,
                                  child: SizedBox(
                                    height: MediaQuery.of(context).size.height * 0.9 - 40,
                                    width: MediaQuery.of(context).size.width,
                                    child: ListView.builder(
                                      physics: const AlwaysScrollableScrollPhysics(),
                                      controller: _scrollController[0],
                                      itemCount: _deals[OrderStatus.doerDone]!.length + 1,
                                      itemBuilder: (context, index) {
                                        if (index < _deals[OrderStatus.doerDone]!.length) {
                                          Order order = _deals[OrderStatus.doerDone]![index];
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
                                                        (await Order.fetchApplicantsData(context, id: order.id))[0][0];
                                                    if (context.mounted) {
                                                      Partner redirectTarget =
                                                          (await Order.fetchOwnerData(context, id: order.id))[0];
                                                      if (context.mounted) {
                                                        Review? review = await Order.getReview(context,
                                                            userId: partner.id, dealId: order.id);
                                                        if (context.mounted) {
                                                          Navigator.of(context).push(
                                                            MaterialPageRoute(
                                                              builder: (context) => CompletedDealScreen(
                                                                order: order,
                                                                partner: partner,
                                                                redirectTarget: redirectTarget,
                                                                review: review,
                                                                payment: payment,
                                                                enablePaymentDetails: false,
                                                              ),
                                                            ),
                                                          );
                                                          context.loaderOverlay.hide();
                                                        }
                                                      }
                                                    }
                                                  }
                                                },
                                              ),
                                              index != _deals[OrderStatus.doerDone]!.length - 1 ||
                                                      _deals[OrderStatus.doerDone]!.length < 4
                                                  ? const Divider(
                                                      thickness: 1.1,
                                                      height: 0,
                                                      indent: 0,
                                                    )
                                                  : Container(),
                                            ],
                                          );
                                        } else {
                                          return _hasMore[OrderStatus.doerDone] == true
                                              ? SizedBox(
                                                  height: MediaQuery.of(context).size.height * 0.2,
                                                  child: const Center(
                                                    child: CircularProgressIndicator(),
                                                  ),
                                                )
                                              : Container();
                                        }
                                      },
                                    ),
                                  ),
                                )
                              : RefreshIndicator(
                                  onRefresh: _refresh,
                                  child: const NoRecord(),
                                )
                          : Container(),
                      !_isLoading
                          ? _deals[OrderStatus.doerFail]!.isNotEmpty
                              ? RefreshIndicator(
                                  onRefresh: _refresh,
                                  child: SizedBox(
                                    height: MediaQuery.of(context).size.height * 0.9 - 40,
                                    width: MediaQuery.of(context).size.width,
                                    child: ListView.builder(
                                      physics: const AlwaysScrollableScrollPhysics(),
                                      controller: _scrollController[1],
                                      itemCount: _deals[OrderStatus.doerFail]!.length + 1,
                                      itemBuilder: (context, index) {
                                        if (index < _deals[OrderStatus.doerFail]!.length) {
                                          Order order = _deals[OrderStatus.doerFail]![index];
                                          return Column(
                                            children: [
                                              DealRecord(
                                                order: order,
                                                onTap: () async {
                                                  context.loaderOverlay.show();
                                                  Payment? payment =
                                                      await Payment.fetchPaymentDetails(context, id: order.id);
                                                  if (context.mounted) {
                                                    Map<String, dynamic>? replyDetails =
                                                        await Order.getDealReplyDetails(context, id: order.id);
                                                    if (context.mounted) {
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
                                                    }
                                                  }
                                                },
                                              ),
                                              index != _deals[OrderStatus.doerFail]!.length - 1 ||
                                                      _deals[OrderStatus.doerFail]!.length < 4
                                                  ? const Divider(
                                                      thickness: 1.1,
                                                      height: 0,
                                                      indent: 0,
                                                    )
                                                  : Container(),
                                            ],
                                          );
                                        } else {
                                          return _hasMore[OrderStatus.doerFail] == true
                                              ? SizedBox(
                                                  height: MediaQuery.of(context).size.height * 0.2,
                                                  child: const Center(
                                                    child: CircularProgressIndicator(),
                                                  ),
                                                )
                                              : Container();
                                        }
                                      },
                                    ),
                                  ),
                                )
                              : RefreshIndicator(
                                  onRefresh: _refresh,
                                  child: const NoRecord(),
                                )
                          : Container(),
                      !_isLoading
                          ? _deals[OrderStatus.doerCancelDealing]!.isNotEmpty
                              ? RefreshIndicator(
                                  onRefresh: _refresh,
                                  child: SizedBox(
                                    height: MediaQuery.of(context).size.height * 0.9 - 40,
                                    width: MediaQuery.of(context).size.width,
                                    child: ListView.builder(
                                      physics: const AlwaysScrollableScrollPhysics(),
                                      controller: _scrollController[2],
                                      itemCount: _deals[OrderStatus.doerCancelDealing]!.length + 1,
                                      itemBuilder: (context, index) {
                                        if (index < _deals[OrderStatus.doerCancelDealing]!.length) {
                                          Order order = _deals[OrderStatus.doerCancelDealing]![index];
                                          return Column(
                                            children: [
                                              DealRecord(
                                                order: order,
                                                onTap: () async {
                                                  context.loaderOverlay.show();
                                                  Payment? payment =
                                                      await Payment.fetchPaymentDetails(context, id: order.id);
                                                  if (context.mounted) {
                                                    Map<String, dynamic>? replyDetails =
                                                        await Order.getDealReplyDetails(context, id: order.id);
                                                    if (context.mounted) {
                                                      Partner dealer =
                                                          (await Order.fetchOwnerData(context, id: order.id))[0];
                                                      if (context.mounted) {
                                                        Partner doer =
                                                            (await Order.fetchApplicantsData(context, id: order.id))[0]
                                                                [0];
                                                        if (context.mounted) {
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
                                                        }
                                                      }
                                                    }
                                                  }
                                                },
                                              ),
                                              index != _deals[OrderStatus.doerCancelDealing]!.length - 1 ||
                                                      _deals[OrderStatus.doerCancelDealing]!.length < 4
                                                  ? const Divider(
                                                      thickness: 1.1,
                                                      height: 0,
                                                      indent: 0,
                                                    )
                                                  : Container(),
                                            ],
                                          );
                                        } else {
                                          return _hasMore[OrderStatus.doerCancelDealing] == true
                                              ? SizedBox(
                                                  height: MediaQuery.of(context).size.height * 0.2,
                                                  child: const Center(
                                                    child: CircularProgressIndicator(),
                                                  ),
                                                )
                                              : Container();
                                        }
                                      },
                                    ),
                                  ),
                                )
                              : RefreshIndicator(
                                  onRefresh: _refresh,
                                  child: const NoRecord(),
                                )
                          : Container(),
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
