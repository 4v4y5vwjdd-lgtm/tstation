// import 'package:flutter/gestures.dart';
import 'package:deal/screens/user_profile/deal_status/dealer_apply_record_screen.dart';
import 'package:deal/screens/user_profile/deal_status/dealer_post_record_screen.dart';
import 'package:flutter/material.dart';

import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import 'package:deal/config/definition.dart';
import 'package:deal/enums/order_status.dart';
import 'package:deal/models/user.dart';
import 'package:deal/screens/user_profile/widgets/deal_record.dart';
import 'package:deal/screens/user_profile/widgets/no_record.dart';
import 'package:deal/styles/scroll_behavior.dart';

import '../../../models/order.dart';
import '../../../utils/toast.dart' as toast;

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
  final List<Order> _deals = [];
  late int _currentPage;
  bool _isLoading = true; // Init & refresh loading

  final List<ScrollController> _scrollController = [
    ScrollController(),
    ScrollController(),
    ScrollController(),
    ScrollController(),
    ScrollController(),
  ];
  int _page = 1;
  bool _hasMore = true;
  bool _isFetching = false; // Scroll fetching loading

  Future<void> refresh() async {
    setState(() {
      _isLoading = true;
      _isFetching = false;
      _hasMore = true;
      _page = 1;
      _deals.clear();
    });
    context.loaderOverlay.show();
    await _fetchHistory(getStatusFromIndex(_currentPage));
    _isLoading = false;
    if (context.mounted) context.loaderOverlay.hide();
  }

  Future<void> _fetchHistory(OrderStatus status) async {
    if (_isFetching) return;
    _isFetching = true;
    try {
      List<Order> record =
          await Order.getDealHistory(status: status, all: false, page: _page);

      if (record.isNotEmpty) {
        setState(() {
          _deals.addAll(record);
          _isFetching = false;
          _page++;
          if (record.first.nextPageUrl == null) {
            _hasMore = false;
          }
        });
      } else {
        setState(() {
          _hasMore = false;
        });
      }
    } catch (e) {
      toast.warn('無法取得記錄');
    }
  }

  OrderStatus getStatusFromIndex(int index) {
    switch (index) {
      case 0:
        return OrderStatus.dealerPost;
      case 1:
        return OrderStatus.dealerApply;
      default:
        return OrderStatus.dealerPost;
    }
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      await _fetchHistory(getStatusFromIndex(widget.tabindex));
      if (context.mounted) context.loaderOverlay.hide();
      _isLoading = false;
      setState(() {});
    });

    // Expandable Page View controls
    _currentPage = widget.tabindex;
    _tabController.addListener(() {
      if (_tabController.index != _currentPage) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 100),
          curve: Curves.ease,
        );
      }
    });
    _pageController.addListener(() {
      if (_tabController.index != _currentPage) {
        _tabController.animateTo(
          _currentPage,
          duration: const Duration(milliseconds: 100),
          curve: Curves.ease,
        );
      }
    });

    for (var controller in _scrollController) {
      // Controller for fetching on scroll
      controller.addListener(() async {
        if (controller.position.maxScrollExtent == controller.offset) {
          _fetchHistory(getStatusFromIndex(_currentPage));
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
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
        title: const Text(
          '發Deal',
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
                        color: AppColor.paragraph,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Tab(
                    child: Text(
                      '待申請',
                      style: TextStyle(
                        color: AppColor.paragraph,
                        fontSize: 14,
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
              onPageChanged: (value) {
                // For page snapping -> avoid animate to 2 tabs away from current page on 1 swipe
                setState(() {
                  _currentPage = value.round();
                  _tabController.animateTo(
                    _currentPage,
                    duration: const Duration(
                      milliseconds: 100,
                    ),
                  );
                });
              },
              scrollBehavior: DisableScrollGlow(),
              estimatedPageSize: MediaQuery.of(context).size.height * 0.7,
              controller: _pageController,
              children: [
                !_isLoading
                    ? _deals.isNotEmpty
                        ? RefreshIndicator(
                            onRefresh: refresh,
                            child: SizedBox(
                              height:
                                  MediaQuery.of(context).size.height * 0.9 - 40,
                              width: MediaQuery.of(context).size.width,
                              child: ListView.builder(
                                controller: _scrollController[0],
                                itemCount: _deals.length + 1,
                                itemBuilder: (context, index) {
                                  if (index < _deals.length) {
                                    return DealRecord(
                                      deal: _deals[index],
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                DealerPostRecordScreen(
                                              order: _deals[index],
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  } else {
                                    return Center(
                                      child: Padding(
                                        padding: _hasMore
                                            ? const EdgeInsets.all(32.0)
                                            : EdgeInsets.zero,
                                        child: _hasMore
                                            ? const CircularProgressIndicator()
                                            : null,
                                      ),
                                    );
                                  }
                                },
                              ),
                            ),
                          )
                        : const NoRecord()
                    : Container(),
                !_isLoading
                    ? _deals.isNotEmpty
                        ? RefreshIndicator(
                            onRefresh: refresh,
                            child: SizedBox(
                              height:
                                  MediaQuery.of(context).size.height * 0.9 - 40,
                              width: MediaQuery.of(context).size.width,
                              child: ListView.builder(
                                controller: _scrollController[1],
                                itemCount: _deals.length + 1,
                                itemBuilder: (context, index) {
                                  if (index < _deals.length) {
                                    return DealRecord(
                                      deal: _deals[index],
                                      onTap: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                DealerApplyRecordScreen(
                                              order: _deals[index],
                                            ),
                                          ),
                                        );
                                      },
                                    );
                                  } else {
                                    return Center(
                                      child: Padding(
                                        padding: _hasMore
                                            ? const EdgeInsets.all(32.0)
                                            : EdgeInsets.zero,
                                        child: _hasMore
                                            ? const CircularProgressIndicator()
                                            : null,
                                      ),
                                    );
                                  }
                                },
                              ),
                            ),
                          )
                        : const NoRecord()
                    : Container(),
                const NoRecord(),
                const NoRecord(),
                const NoRecord(),
                // const NoRecord(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
