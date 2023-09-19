// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:flutter/material.dart';

import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:material_dialogs/shared/types.dart';

import '../../../config/definition.dart';
import '../../../enums/order_status.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/toast.dart' as toast;
import '../../order/order_screen.dart';
import '../../order/view_order_screen.dart';
import '../widgets/deal_record.dart';
import '../widgets/no_record.dart';

import 'doerReview_screen.dart';
import 'paying_deal_screen.dart';
import 'processing_deal_screen.dart';
import 'review_screen.dart';

GetIt _getIt = GetIt.instance;

class AcceptedDealScreen extends StatefulWidget {
  final int tabindex;
  const AcceptedDealScreen({super.key, required this.tabindex});

  @override
  State<AcceptedDealScreen> createState() => _AcceptedDealScreenState();
}

class _AcceptedDealScreenState extends State<AcceptedDealScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 5,
    vsync: this,
    initialIndex: widget.tabindex,
  );
  late final PageController _pageController = PageController(
    initialPage: widget.tabindex,
  );

  late Map<OrderStatus, List<Order>> _deals;

  final Map<OrderStatus, bool> _hasMore = {
    OrderStatus.doerApplying: true,
    OrderStatus.doerProcessing: true,
    OrderStatus.doerPaying: true,
    OrderStatus.doerRating: true,
    OrderStatus.doerReplying: true,
  };
  // API pagination
  final Map<OrderStatus, int> _page = {
    OrderStatus.doerApplying: 1,
    OrderStatus.doerProcessing: 1,
    OrderStatus.doerPaying: 1,
    OrderStatus.doerRating: 1,
    OrderStatus.doerReplying: 1,
  };
  bool _isLoading = true; // Init & refresh loading
  bool _isFetching = false; // Scroll fetching loading
  List<ScrollController> _scrollController = [];

  late int _currentPage = widget.tabindex;
  User user = _getIt.get<User>();

  late OrderStatus currentPageStatus = getStatusFromIndex(_currentPage);

  final TextEditingController _priceController = TextEditingController();

  OrderStatus getStatusFromIndex(int index) {
    switch (index) {
      case 0:
        return OrderStatus.doerApplying;
      case 1:
        return OrderStatus.doerProcessing;
      case 2:
        return OrderStatus.doerPaying;
      case 3:
        return OrderStatus.doerRating;
      case 4:
        return OrderStatus.doerReplying;
      default:
        return OrderStatus.doerApplying;
    }
  }

  Future<void> _fetchHistory(OrderStatus status) async {
    if (_isFetching) return;
    _isFetching = true;

    try {
      PaginatedData<List<Order>>? record =
          await User.fetchUserAcceptDealHistory(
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
        OrderStatus.doerApplying: [],
        OrderStatus.doerProcessing: [],
        OrderStatus.doerPaying: [],
        OrderStatus.doerRating: [],
        OrderStatus.doerReplying: [],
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
    _priceController.dispose();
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
        title: const Text(
          '做Deal',
          style: TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Container(
              width: MediaQuery.of(context).size.width,
              height: 40,
              alignment: Alignment.center,
              color: Colors.grey.shade100,
              child: TabBar(
                controller: _tabController,
                isScrollable: true,
                indicatorColor: AppColor.secondary,
                onTap: (value) {
                  setState(() {
                    _currentPage = value;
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
                      '申請中',
                      style: TextStyle(
                        color: AppColor.paragraph,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Tab(
                    child: Text(
                      '進行中',
                      style: TextStyle(
                        color: AppColor.paragraph,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Tab(
                    child: Text(
                      '待收款',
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
                    ? _deals[OrderStatus.doerApplying]!.isNotEmpty
                        ? RefreshIndicator(
                            onRefresh: refresh,
                            child: SizedBox(
                              height:
                                  MediaQuery.of(context).size.height * 0.9 - 40,
                              width: MediaQuery.of(context).size.width,
                              child: ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                controller: _scrollController[0],
                                itemCount:
                                    _deals[OrderStatus.doerApplying]!.length +
                                        1,
                                itemBuilder: (context, index) {
                                  if (index <
                                      _deals[OrderStatus.doerApplying]!
                                          .length) {
                                    return Column(
                                      children: [
                                        DealRecord(
                                          order: _deals[
                                              OrderStatus.doerApplying]![index],
                                          onTap: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                  builder: (context) {
                                                return ViewOrderScreen(
                                                    order: _deals[OrderStatus
                                                        .doerApplying]![index],
                                                    floatingButtonText: Text(
                                                      '取消申請',
                                                      style: TextStyle(
                                                          color: Colors.white),
                                                    ),
                                                    floatingButtonAction: () {
                                                      Dialogs.materialDialog(
                                                        context: context,
                                                        customViewPosition:
                                                            CustomViewPosition
                                                                .BEFORE_ACTION,
                                                        customView: Padding(
                                                            padding:
                                                                const EdgeInsets
                                                                    .symmetric(
                                                                    horizontal:
                                                                        20.0),
                                                            child: Column(
                                                              children: [
                                                                Text(
                                                                  '取消申請',
                                                                  style:
                                                                      TextStyle(
                                                                    color: AppColor
                                                                        .primary,
                                                                    fontSize:
                                                                        20,
                                                                  ),
                                                                ),
                                                                // 调整标题和线之间的间距
                                                                Divider(
                                                                  color: AppColor
                                                                      .secondary,
                                                                  thickness: 2,
                                                                ),
                                                                SizedBox(
                                                                  height: 20,
                                                                ),
                                                                Text(
                                                                  '確定要取消申請任務?',
                                                                  style: TextStyle(
                                                                      color: AppColor
                                                                          .paragraph),
                                                                ),
                                                              ],
                                                            )),
                                                        actions: [
                                                          OutlinedButton(
                                                            style:
                                                                OutlinedButton
                                                                    .styleFrom(
                                                              minimumSize: Size(
                                                                  MediaQuery.of(
                                                                              context)
                                                                          .size
                                                                          .width *
                                                                      0.35,
                                                                  35),
                                                              backgroundColor:
                                                                  Colors
                                                                      .transparent,
                                                            ),
                                                            onPressed: () {
                                                              Navigator.of(
                                                                      context)
                                                                  .pop();
                                                            },
                                                            child: Text(
                                                              '否',
                                                              style: TextStyle(
                                                                color: AppColor
                                                                    .paragraph,
                                                                fontSize: 14,
                                                              ),
                                                            ),
                                                          ),
                                                          ElevatedButton(
                                                            style:
                                                                ElevatedButton
                                                                    .styleFrom(
                                                              elevation: 0,
                                                              minimumSize: Size(
                                                                  MediaQuery.of(
                                                                              context)
                                                                          .size
                                                                          .width *
                                                                      0.35,
                                                                  35),
                                                              backgroundColor:
                                                                  AppColor
                                                                      .secondary,
                                                            ),
                                                            onPressed:
                                                                () async {
                                                              await Order.cancelApplication(
                                                                  id: _deals[OrderStatus
                                                                              .doerApplying]![
                                                                          index]
                                                                      .id);
                                                              Navigator.of(
                                                                      context)
                                                                  .pop();
                                                              Navigator.of(
                                                                      context)
                                                                  .pop();
                                                              Navigator.of(
                                                                      context)
                                                                  .pop();
                                                            },
                                                            child: Text(
                                                              '是',
                                                              style: TextStyle(
                                                                color: AppColor
                                                                    .paragraph,
                                                                fontSize: 14,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      );
                                                    },
                                                    floatingButtonColor:
                                                        AppColor.primary);
                                              }),
                                            );
                                          },
                                        ),
                                        index !=
                                                    _deals[OrderStatus
                                                                .doerApplying]!
                                                            .length -
                                                        1 ||
                                                _deals[OrderStatus
                                                            .doerApplying]!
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
                                    return _hasMore[OrderStatus.doerApplying] ==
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
                        : const NoRecord()
                    : Container(),
                !_isLoading
                    ? _deals[OrderStatus.doerProcessing]!.isNotEmpty
                        ? RefreshIndicator(
                            onRefresh: refresh,
                            child: SizedBox(
                              height:
                                  MediaQuery.of(context).size.height * 0.9 - 40,
                              width: MediaQuery.of(context).size.width,
                              child: ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                controller: _scrollController[2],
                                itemCount:
                                    _deals[OrderStatus.doerProcessing]!.length +
                                        1,
                                itemBuilder: (context, index) {
                                  if (index <
                                      _deals[OrderStatus.doerProcessing]!
                                          .length) {
                                    Order order = _deals[
                                        OrderStatus.doerProcessing]![index];
                                    return Column(
                                      children: [
                                        FutureBuilder(
                                            future: Order.fetchOwnerData(
                                                id: order.id),
                                            builder: (context, snapshot) {
                                              if (snapshot.hasData) {
                                                return DealRecord(
                                                  order: order,
                                                  onTap: () {
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                        builder: (context) {
                                                          return ProcessingDealScreen(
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
                                                                .doerProcessing]!
                                                            .length -
                                                        1 ||
                                                _deals[OrderStatus
                                                            .doerProcessing]!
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
                                                OrderStatus.doerProcessing] ==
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
                        : const NoRecord()
                    : Container(),
                !_isLoading
                    ? _deals[OrderStatus.doerPaying]!.isNotEmpty
                        ? RefreshIndicator(
                            onRefresh: refresh,
                            child: SizedBox(
                              height:
                                  MediaQuery.of(context).size.height * 0.9 - 40,
                              width: MediaQuery.of(context).size.width,
                              child: ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                controller: _scrollController[2],
                                itemCount:
                                    _deals[OrderStatus.doerPaying]!.length + 1,
                                itemBuilder: (context, index) {
                                  if (index <
                                      _deals[OrderStatus.doerPaying]!.length) {
                                    Order order =
                                        _deals[OrderStatus.doerPaying]![index];
                                    return Column(
                                      children: [
                                        FutureBuilder(
                                            future: Order.fetchOwnerData(
                                                id: order.id),
                                            builder: (context, snapshot) {
                                              if (snapshot.hasData) {
                                                return DealRecord(
                                                  order: order,
                                                  onTap: () {
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                        builder: (context) {
                                                          return PayingDealScreen(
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
                                                                .doerPaying]!
                                                            .length -
                                                        1 ||
                                                _deals[OrderStatus.doerPaying]!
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
                                    return _hasMore[OrderStatus.doerPaying] ==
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
                        : const NoRecord()
                    : Container(),
                !_isLoading
                    ? _deals[OrderStatus.doerRating]!.isNotEmpty
                        ? RefreshIndicator(
                            onRefresh: refresh,
                            child: SizedBox(
                              height:
                                  MediaQuery.of(context).size.height * 0.9 - 40,
                              width: MediaQuery.of(context).size.width,
                              child: ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                controller: _scrollController[3],
                                itemCount:
                                    _deals[OrderStatus.doerRating]!.length + 1,
                                itemBuilder: (context, index) {
                                  if (index <
                                      _deals[OrderStatus.doerRating]!.length) {
                                    Order order =
                                        _deals[OrderStatus.doerRating]![index];
                                    return Column(
                                      children: [
                                        FutureBuilder(
                                            future: Order.fetchOwnerData(
                                                id: order.id),
                                            builder: (context, snapshot) {
                                              if (snapshot.hasData) {
                                                return DealRecord(
                                                  order: _deals[OrderStatus
                                                      .doerRating]![index],
                                                  onTap: () {
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                        builder: (context) {
                                                          return DoerReviewScreen(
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
                                                                .doerRating]!
                                                            .length -
                                                        1 ||
                                                _deals[OrderStatus.doerRating]!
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
                                    return _hasMore[OrderStatus.doerRating] ==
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
                    ? _deals[OrderStatus.doerReplying]!.isNotEmpty
                        ? RefreshIndicator(
                            onRefresh: refresh,
                            child: SizedBox(
                              height:
                                  MediaQuery.of(context).size.height * 0.9 - 40,
                              width: MediaQuery.of(context).size.width,
                              child: ListView.builder(
                                physics: const AlwaysScrollableScrollPhysics(),
                                controller: _scrollController[0],
                                itemCount:
                                    _deals[OrderStatus.doerReplying]!.length +
                                        1,
                                itemBuilder: (context, index) {
                                  if (index <
                                      _deals[OrderStatus.doerReplying]!
                                          .length) {
                                    return Column(
                                      children: [
                                        DealRecord(
                                          order: _deals[
                                              OrderStatus.doerReplying]![index],
                                          onTap: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                  builder: (context) {
                                                return ViewOrderScreen(
                                                  order: _deals[OrderStatus
                                                      .doerReplying]![index],
                                                );
                                              }),
                                            );
                                          },
                                        ),
                                        index !=
                                                    _deals[OrderStatus
                                                                .doerReplying]!
                                                            .length -
                                                        1 ||
                                                _deals[OrderStatus
                                                            .doerReplying]!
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
                                    return _hasMore[OrderStatus.doerReplying] ==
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
                        : const NoRecord()
                    : Container(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
