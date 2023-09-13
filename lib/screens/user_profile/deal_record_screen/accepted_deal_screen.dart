// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:flutter/material.dart';

import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../config/definition.dart';
import '../../../enums/order_status.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/toast.dart' as toast;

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
    OrderStatus.dealerApplying: true,
    OrderStatus.dealerProcessing: true,
    OrderStatus.dealerPaying: true,
    OrderStatus.dealerRating: true,
    OrderStatus.dealerReplying: true,
  };
  // API pagination
  final Map<OrderStatus, int> _page = {
    OrderStatus.dealerApplying: 1,
    OrderStatus.dealerProcessing: 1,
    OrderStatus.dealerPaying: 1,
    OrderStatus.dealerRating: 1,
    OrderStatus.dealerReplying: 1,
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
        return OrderStatus.dealerApplying;
      case 1:
        return OrderStatus.dealerProcessing;
      case 2:
        return OrderStatus.dealerPaying;
      case 3:
        return OrderStatus.dealerRating;
      case 4:
        return OrderStatus.dealerReplying;
      default:
        return OrderStatus.dealerApplying;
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
        OrderStatus.dealerApplying: [],
        OrderStatus.dealerProcessing: [],
        OrderStatus.dealerPaying: [],
        OrderStatus.dealerRating: [],
        OrderStatus.dealerReplying: [],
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
              onPageChanged: (value) {
                setState(() {
                  _currentPage = value.round();
                });
              },
              scrollBehavior: DisableScrollGlow(),
              controller: _pageController,
              children: [
                Container(
                  alignment: Alignment.center,
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height * 0.9 - 40,
                  ),
                  child: Text(
                    '暫時沒有任何記錄',
                    style: TextStyle(
                      color: AppColor.paragraph,
                    ),
                  ),
                ),
                Container(
                  alignment: Alignment.center,
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height * 0.9 - 40,
                  ),
                  child: Text(
                    '暫時沒有任何記錄',
                    style: TextStyle(
                      color: AppColor.paragraph,
                    ),
                  ),
                ),
                Container(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height * 0.9 - 40,
                  ),
                  child: Center(
                    child: Text(
                      '暫時沒有任何記錄',
                      style: TextStyle(
                        color: AppColor.paragraph,
                      ),
                    ),
                  ),
                ),
                Container(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height * 0.9 - 40,
                  ),
                  child: Center(
                    child: Text(
                      '暫時沒有任何記錄',
                      style: TextStyle(
                        color: AppColor.paragraph,
                      ),
                    ),
                  ),
                ),
                Container(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height * 0.9 - 40,
                  ),
                  child: Center(
                    child: Text(
                      '暫時沒有任何記錄',
                      style: TextStyle(
                        color: AppColor.paragraph,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
