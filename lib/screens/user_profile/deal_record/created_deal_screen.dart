import 'package:flutter/material.dart';

import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_dialogs/dialogs.dart';

import '../../../config/definition.dart';
import '../../../enums/order_status.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/toast.dart' as toast;
import '../../../widgets/navigation.dart';
import '../../order/order_screen.dart';
import '../../order/view_order_screen.dart';
import '../../../utils/dialog.dart';
import '../widgets/deal_record.dart';
import '../widgets/no_record.dart';

import 'all_record_screen.dart';
import 'reply_screen.dart';
import 'review_screen.dart';
import 'waiting_deal_screen.dart';

GetIt _getIt = GetIt.instance;

class CreatedDealScreen extends StatefulWidget {
  final int tabindex;
  const CreatedDealScreen({super.key, required this.tabindex});

  @override
  State<CreatedDealScreen> createState() => _CreatedDealScreenState();
}

class _CreatedDealScreenState extends State<CreatedDealScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 5,
    vsync: this,
    initialIndex: widget.tabindex,
  );
  late final PageController _pageController = PageController(
    initialPage: widget.tabindex,
  );

  User user = _getIt.get<User>();

  late Map<OrderStatus, List<Order>> _deals;

  final Map<OrderStatus, bool> _hasMore = {
    OrderStatus.dealerPost: true,
    OrderStatus.dealerApply: true,
    OrderStatus.dealerWaiting: true,
    OrderStatus.dealerRate: true,
    OrderStatus.dealerReply: true,
  };
  // API pagination
  final Map<OrderStatus, int> _page = {
    OrderStatus.dealerPost: 1,
    OrderStatus.dealerApply: 1,
    OrderStatus.dealerWaiting: 1,
    OrderStatus.dealerRate: 1,
    OrderStatus.dealerReply: 1,
  };
  bool _isLoading = true; // Init & refresh loading
  bool _isFetching = false; // Scroll fetching loading
  List<ScrollController> _scrollController = [];

  late int _currentPage = widget.tabindex;
  late OrderStatus currentPageStatus = getStatusFromIndex(_currentPage);

  OrderStatus getStatusFromIndex(int index) {
    switch (index) {
      case 0:
        return OrderStatus.dealerPost;
      case 1:
        return OrderStatus.dealerApply;
      case 2:
        return OrderStatus.dealerWaiting;
      case 3:
        return OrderStatus.dealerRate;
      case 4:
        return OrderStatus.dealerReply;
      default:
        return OrderStatus.dealerPost;
    }
  }

  Future<void> _fetchHistory(OrderStatus status) async {
    if (_isFetching) return;
    _isFetching = true;

    PaginatedData<List<Order>>? record = await User.fetchUserDealHistory(
      status: status,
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
    try {} catch (e) {
      toast.warn('無法取得記錄');
    }
  }

  Future<void> refresh() async {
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
      _deals = {
        OrderStatus.dealerPost: [],
        OrderStatus.dealerApply: [],
        OrderStatus.dealerWaiting: [],
        OrderStatus.dealerRate: [],
        OrderStatus.dealerReply: [],
      };
      for (int i = 0; i < 5; i++) {
        await _fetchHistory(getStatusFromIndex(i));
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
          title: const Text(
            '發Deal',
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
                    isScrollable: true,
                    indicatorColor: AppColor.secondary,
                    tabs: [
                      Tab(
                        child: Text(
                          '待刊登',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          '待申請',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          '待完成',
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          '待評價',
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          '待回應',
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                ExpandablePageView(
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
                  estimatedPageSize: MediaQuery.of(context).size.height * 0.7,
                  controller: _pageController,
                  children: [
                    !_isLoading
                        ? _deals[OrderStatus.dealerPost]!.isNotEmpty
                            ? RefreshIndicator(
                                onRefresh: refresh,
                                child: SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.9 -
                                          40,
                                  width: MediaQuery.of(context).size.width,
                                  child: ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    controller: _scrollController[0],
                                    itemCount:
                                        _deals[OrderStatus.dealerPost]!.length +
                                            1,
                                    itemBuilder: (context, index) {
                                      if (index <
                                          _deals[OrderStatus.dealerPost]!
                                              .length) {
                                        return Column(
                                          children: [
                                            DealRecord(
                                              order: _deals[OrderStatus
                                                  .dealerPost]![index],
                                              onTap: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                      builder: (context) {
                                                    return ViewOrderScreen(
                                                      order: _deals[OrderStatus
                                                          .dealerPost]![index],
                                                      floatingButtonText: Text(
                                                        '更改資料',
                                                        style: TextStyle(
                                                          color: AppColor
                                                              .paragraph,
                                                        ),
                                                      ),
                                                      floatingButtonColor:
                                                          AppColor.secondary
                                                              .withOpacity(0.7),
                                                      floatingButtonAction: () {
                                                        Navigator.of(context)
                                                            .push(
                                                          MaterialPageRoute(
                                                            builder:
                                                                (context) =>
                                                                    OrderScreen(
                                                              order: _deals[
                                                                      OrderStatus
                                                                          .dealerPost]![
                                                                  index],
                                                            ),
                                                          ),
                                                        );
                                                      },
                                                      secondaryButtonText:
                                                          const Text(
                                                        '確定刊登',
                                                        style: TextStyle(
                                                            color:
                                                                Colors.white),
                                                      ),
                                                      secondaryButtonColor:
                                                          AppColor.primary
                                                              .withOpacity(0.7),
                                                      secondaryButtonAction:
                                                          () async {
                                                        await Order.publishDeal(
                                                            id: _deals[OrderStatus
                                                                        .dealerPost]![
                                                                    index]
                                                                .id);
                                                        if (context.mounted) {
                                                          Navigator.of(context)
                                                              .pushReplacement(
                                                            MaterialPageRoute(
                                                              builder: (context) =>
                                                                  const CreatedDealScreen(
                                                                      tabindex:
                                                                          1),
                                                            ),
                                                          );
                                                        }
                                                      },
                                                    );
                                                  }),
                                                );
                                              },
                                            ),
                                            index !=
                                                        _deals[OrderStatus
                                                                    .dealerPost]!
                                                                .length -
                                                            1 ||
                                                    _deals[OrderStatus
                                                                .dealerPost]!
                                                            .length <
                                                        4
                                                ? const Divider(
                                                    thickness: 1.1,
                                                    height: 0,
                                                    indent: 0,
                                                  )
                                                : Container(),
                                          ],
                                        );
                                      } else {
                                        return _hasMore[
                                                    OrderStatus.dealerPost] ==
                                                true
                                            ? const Padding(
                                                padding: EdgeInsets.all(8.0),
                                                child: Center(
                                                  child:
                                                      CircularProgressIndicator(),
                                                ),
                                              )
                                            : Container();
                                      }
                                    },
                                  ),
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: refresh,
                                child: const NoRecord(),
                              )
                        : Container(),
                    !_isLoading
                        ? _deals[OrderStatus.dealerApply]!.isNotEmpty
                            ? RefreshIndicator(
                                onRefresh: refresh,
                                child: SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.9 -
                                          40,
                                  width: MediaQuery.of(context).size.width,
                                  child: ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    controller: _scrollController[1],
                                    itemCount: _deals[OrderStatus.dealerApply]!
                                            .length +
                                        1,
                                    itemBuilder: (context, index) {
                                      if (index <
                                          _deals[OrderStatus.dealerApply]!
                                              .length) {
                                        return Column(
                                          children: [
                                            DealRecord(
                                              order: _deals[OrderStatus
                                                  .dealerApply]![index],
                                              onTap: () {
                                                Order order = _deals[OrderStatus
                                                    .dealerApply]![index];
                                                bool applied =
                                                    order.applicantsId != null;
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (context) {
                                                      return ViewOrderScreen(
                                                        order: order,
                                                        floatingButtonText:
                                                            Text(
                                                          applied
                                                              ? '關閉任務'
                                                              : '取消刊登',
                                                          style:
                                                              const TextStyle(
                                                            color: Colors.white,
                                                          ),
                                                        ),
                                                        floatingButtonColor:
                                                            AppColor.error
                                                                .withOpacity(
                                                                    0.9),
                                                        floatingButtonAction:
                                                            () async {
                                                          if (applied) {
                                                            Dialogs
                                                                .materialDialog(
                                                              context: context,
                                                              title: '關閉任務',
                                                              msg: '確定關閉任務?',
                                                              actions: [
                                                                Container(
                                                                  height: 36,
                                                                  decoration:
                                                                      BoxDecoration(
                                                                    border:
                                                                        Border
                                                                            .all(
                                                                      color: AppColor
                                                                          .paragraph
                                                                          .withOpacity(
                                                                              0.5),
                                                                    ),
                                                                    borderRadius:
                                                                        BorderRadius
                                                                            .circular(5),
                                                                  ),
                                                                  padding:
                                                                      EdgeInsets
                                                                          .zero,
                                                                  child:
                                                                      ElevatedButton(
                                                                    onPressed:
                                                                        () {
                                                                      Navigator.of(
                                                                              context)
                                                                          .pop();
                                                                    },
                                                                    style: ElevatedButton
                                                                        .styleFrom(
                                                                      padding:
                                                                          const EdgeInsets
                                                                              .all(
                                                                              4),
                                                                      backgroundColor:
                                                                          Colors
                                                                              .white,
                                                                      elevation:
                                                                          0,
                                                                    ),
                                                                    child: Text(
                                                                      '取消',
                                                                      style:
                                                                          TextStyle(
                                                                        color: AppColor
                                                                            .paragraph,
                                                                      ),
                                                                    ),
                                                                  ),
                                                                ),
                                                                ElevatedButton(
                                                                  onPressed:
                                                                      () async {
                                                                    await Order.closeDeal(
                                                                        id: order
                                                                            .id);
                                                                    if (context
                                                                        .mounted) {
                                                                      Navigator.of(
                                                                              context)
                                                                          .pushReplacement(
                                                                        MaterialPageRoute(
                                                                          builder: (context) =>
                                                                              const AllRecordScreen(),
                                                                        ),
                                                                      );
                                                                    }
                                                                  },
                                                                  style: ElevatedButton
                                                                      .styleFrom(
                                                                    padding:
                                                                        const EdgeInsets
                                                                            .all(
                                                                            4),
                                                                    backgroundColor:
                                                                        AppColor
                                                                            .error,
                                                                    elevation:
                                                                        0,
                                                                  ),
                                                                  child:
                                                                      const Text(
                                                                    '確定',
                                                                    style:
                                                                        TextStyle(
                                                                      color: Colors
                                                                          .white,
                                                                    ),
                                                                  ),
                                                                ),
                                                              ],
                                                            );
                                                          } else {
                                                            await Order
                                                                .unpublishDeal(
                                                                    id: order
                                                                        .id);
                                                            if (context
                                                                .mounted) {
                                                              Navigator.of(
                                                                      context)
                                                                  .pushReplacement(
                                                                MaterialPageRoute(
                                                                  builder: (context) =>
                                                                      const CreatedDealScreen(
                                                                          tabindex:
                                                                              0),
                                                                ),
                                                              );
                                                            }
                                                          }
                                                        },
                                                        secondaryButtonText:
                                                            applied
                                                                ? Text(
                                                                    '查看${order.applicantsId!.length}個申請',
                                                                    style: TextStyle(
                                                                        color: AppColor
                                                                            .paragraph),
                                                                  )
                                                                : const Text(
                                                                    '任務費加碼',
                                                                    style: TextStyle(
                                                                        color: Colors
                                                                            .white),
                                                                  ),
                                                        secondaryButtonAction:
                                                            applied
                                                                ? () {
                                                                    viewApplicationDialog(
                                                                      order:
                                                                          order,
                                                                      context:
                                                                          context,
                                                                    );
                                                                  }
                                                                : () {
                                                                    // Apply page bottom modal
                                                                    showPriceUpdateModal(
                                                                      order:
                                                                          order,
                                                                      originalPrice:
                                                                          order
                                                                              .price,
                                                                      context:
                                                                          context,
                                                                    );
                                                                  },
                                                        secondaryButtonColor:
                                                            applied
                                                                ? AppColor
                                                                    .secondary
                                                                    .withOpacity(
                                                                        0.7)
                                                                : AppColor
                                                                    .primary
                                                                    .withOpacity(
                                                                        0.7),
                                                      );
                                                    },
                                                  ),
                                                );
                                              },
                                              enableApplicantCount: true,
                                            ),
                                            index !=
                                                        _deals[OrderStatus
                                                                    .dealerApply]!
                                                                .length -
                                                            1 ||
                                                    _deals[OrderStatus
                                                                .dealerApply]!
                                                            .length <
                                                        4
                                                ? const Divider(
                                                    thickness: 1.1,
                                                    height: 0,
                                                    indent: 0,
                                                  )
                                                : Container(),
                                          ],
                                        );
                                      } else {
                                        return _hasMore[
                                                    OrderStatus.dealerApply] ==
                                                true
                                            ? const Padding(
                                                padding: EdgeInsets.all(8.0),
                                                child: Center(
                                                  child:
                                                      CircularProgressIndicator(),
                                                ),
                                              )
                                            : Container();
                                      }
                                    },
                                  ),
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: refresh,
                                child: const NoRecord(),
                              )
                        : Container(),
                    !_isLoading
                        ? _deals[OrderStatus.dealerWaiting]!.isNotEmpty
                            ? RefreshIndicator(
                                onRefresh: refresh,
                                child: SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.9 -
                                          40,
                                  width: MediaQuery.of(context).size.width,
                                  child: ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    controller: _scrollController[2],
                                    itemCount:
                                        _deals[OrderStatus.dealerWaiting]!
                                                .length +
                                            1,
                                    itemBuilder: (context, index) {
                                      if (index <
                                          _deals[OrderStatus.dealerWaiting]!
                                              .length) {
                                        Order order = _deals[
                                            OrderStatus.dealerWaiting]![index];
                                        return Column(
                                          children: [
                                            FutureBuilder(
                                                future:
                                                    Order.fetchApplicantsData(
                                                        id: order.id),
                                                builder: (context, snapshot) {
                                                  if (snapshot.hasData) {
                                                    return DealRecord(
                                                      order: order,
                                                      onTap: () {
                                                        Navigator.of(context)
                                                            .push(
                                                          MaterialPageRoute(
                                                            builder: (context) {
                                                              return WaitingDealScreen(
                                                                order: order,
                                                                partner: snapshot
                                                                    .data![0],
                                                              );
                                                            },
                                                          ),
                                                        );
                                                      },
                                                    );
                                                  } else {
                                                    return Container();
                                                  }
                                                }),
                                            index !=
                                                        _deals[OrderStatus
                                                                    .dealerWaiting]!
                                                                .length -
                                                            1 ||
                                                    _deals[OrderStatus
                                                                .dealerWaiting]!
                                                            .length <
                                                        4
                                                ? const Divider(
                                                    thickness: 1.1,
                                                    height: 0,
                                                    indent: 0,
                                                  )
                                                : Container(),
                                          ],
                                        );
                                      } else {
                                        return _hasMore[OrderStatus
                                                    .dealerWaiting] ==
                                                true
                                            ? const Padding(
                                                padding: EdgeInsets.all(8.0),
                                                child: Center(
                                                  child:
                                                      CircularProgressIndicator(),
                                                ),
                                              )
                                            : Container();
                                      }
                                    },
                                  ),
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: refresh,
                                child: const NoRecord(),
                              )
                        : Container(),
                    !_isLoading
                        ? _deals[OrderStatus.dealerRate]!.isNotEmpty
                            ? RefreshIndicator(
                                onRefresh: refresh,
                                child: SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.9 -
                                          40,
                                  width: MediaQuery.of(context).size.width,
                                  child: ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    controller: _scrollController[3],
                                    itemCount:
                                        _deals[OrderStatus.dealerRate]!.length +
                                            1,
                                    itemBuilder: (context, index) {
                                      if (index <
                                          _deals[OrderStatus.dealerRate]!
                                              .length) {
                                        Order order = _deals[
                                            OrderStatus.dealerRate]![index];
                                        return Column(
                                          children: [
                                            FutureBuilder(
                                                future:
                                                    Order.fetchApplicantsData(
                                                        id: order.id),
                                                builder: (context, snapshot) {
                                                  if (snapshot.hasData) {
                                                    return DealRecord(
                                                      order: _deals[OrderStatus
                                                          .dealerRate]![index],
                                                      onTap: () {
                                                        Navigator.of(context)
                                                            .push(
                                                          MaterialPageRoute(
                                                            builder: (context) {
                                                              return ReviewScreen(
                                                                order: order,
                                                                partner: snapshot
                                                                    .data![0],
                                                              );
                                                            },
                                                          ),
                                                        );
                                                      },
                                                    );
                                                  } else {
                                                    return Container();
                                                  }
                                                }),
                                            index !=
                                                        _deals[OrderStatus
                                                                    .dealerRate]!
                                                                .length -
                                                            1 ||
                                                    _deals[OrderStatus
                                                                .dealerRate]!
                                                            .length <
                                                        4
                                                ? const Divider(
                                                    thickness: 1.1,
                                                    height: 0,
                                                    indent: 0,
                                                  )
                                                : Container(),
                                          ],
                                        );
                                      } else {
                                        return _hasMore[
                                                    OrderStatus.dealerRate] ==
                                                true
                                            ? const Padding(
                                                padding: EdgeInsets.all(8.0),
                                                child: Center(
                                                  child:
                                                      CircularProgressIndicator(),
                                                ),
                                              )
                                            : Container();
                                      }
                                    },
                                  ),
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: refresh,
                                child: const NoRecord(),
                              )
                        : Container(),
                    !_isLoading
                        ? _deals[OrderStatus.dealerReply]!.isNotEmpty
                            ? RefreshIndicator(
                                onRefresh: refresh,
                                child: SizedBox(
                                  height:
                                      MediaQuery.of(context).size.height * 0.9 -
                                          40,
                                  width: MediaQuery.of(context).size.width,
                                  child: ListView.builder(
                                    physics:
                                        const AlwaysScrollableScrollPhysics(),
                                    controller: _scrollController[4],
                                    itemCount: _deals[OrderStatus.dealerReply]!
                                            .length +
                                        1,
                                    itemBuilder: (context, index) {
                                      if (index <
                                          _deals[OrderStatus.dealerReply]!
                                              .length) {
                                        Order order = _deals[
                                            OrderStatus.dealerReply]![index];
                                        return Column(
                                          children: [
                                            FutureBuilder(
                                                future:
                                                    Order.fetchApplicantsData(
                                                        id: order.id),
                                                builder: (context, snapshot) {
                                                  if (snapshot.hasData) {
                                                    return DealRecord(
                                                      order: _deals[OrderStatus
                                                          .dealerReply]![index],
                                                      onTap: () {
                                                        Navigator.of(context)
                                                            .push(
                                                          MaterialPageRoute(
                                                            builder: (context) {
                                                              return ReplyScreen(
                                                                order: order,
                                                                partner: snapshot
                                                                    .data![0],
                                                              );
                                                            },
                                                          ),
                                                        );
                                                      },
                                                    );
                                                  } else {
                                                    return Container();
                                                  }
                                                }),
                                            index !=
                                                        _deals[OrderStatus
                                                                    .dealerReply]!
                                                                .length -
                                                            1 ||
                                                    _deals[OrderStatus
                                                                .dealerReply]!
                                                            .length <
                                                        4
                                                ? const Divider(
                                                    thickness: 1.1,
                                                    height: 0,
                                                    indent: 0,
                                                  )
                                                : Container(),
                                          ],
                                        );
                                      } else {
                                        return _hasMore[
                                                    OrderStatus.dealerReply] ==
                                                true
                                            ? const Padding(
                                                padding: EdgeInsets.all(8.0),
                                                child: Center(
                                                  child:
                                                      CircularProgressIndicator(),
                                                ),
                                              )
                                            : Container();
                                      }
                                    },
                                  ),
                                ),
                              )
                            : RefreshIndicator(
                                onRefresh: refresh,
                                child: const NoRecord(),
                              )
                        : Container(),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
