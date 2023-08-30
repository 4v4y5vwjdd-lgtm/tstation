// import 'package:flutter/gestures.dart';
import 'package:deal/screens/order/view_order_screen.dart';
import 'package:deal/screens/user_profile/info_edit/deal_edit_screen.dart';
import 'package:deal/styles/text.dart';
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

class _CreatedDealScreenState extends State<CreatedDealScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 5,
    vsync: this,
    initialIndex: widget.tabindex,
  );
  late final PageController _pageController = PageController(
    initialPage: widget.tabindex,
  );

  User user = _getIt.get<User>();
  final Map<OrderStatus, List<Order>> _deals = {
    OrderStatus.dealerPost: [],
    OrderStatus.dealerApply: [],
  };
  late int _currentPage = widget.tabindex;
  bool _isLoading = true; // Init & refresh loading

  final _scrollController = List<ScrollController>.filled(5, ScrollController());
  int _page = 1;
  final Map<OrderStatus, bool> _hasMore = {
    OrderStatus.dealerPost: true,
    OrderStatus.dealerApply: true,
  };
  bool _isFetching = false; // Scroll fetching loading
  late OrderStatus currentPageStatus = getStatusFromIndex(_currentPage);
  final TextEditingController _priceController = TextEditingController();
  late num price;

  Future<void> refresh() async {
    setState(() {
      _isLoading = true;
      _isFetching = false;
      _hasMore[currentPageStatus] = true;
      _page = 1;
      _deals[currentPageStatus]?.clear();
    });
    context.loaderOverlay.show();
    await _fetchHistory(currentPageStatus);
    _isLoading = false;
    if (context.mounted) context.loaderOverlay.hide();
  }

  Future<void> _fetchHistory(OrderStatus status) async {
    if (_isFetching) return;
    _isFetching = true;
    try {
      List<Order> record = [];
      record = await Order.getDealHistory(status: status, all: false, page: _page);
      if (record.isNotEmpty) {
        setState(() {
          _deals[status]!.addAll([...record]);
          _isFetching = false;
          _page++;
          if (record.first.nextPageUrl == null) {
            _hasMore[status] = false;
          }
        });
      } else {
        setState(() {
          _hasMore[status] = false;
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
      for (int i = 0; i < 2; i++) {
        _page = 1;
        _deals[getStatusFromIndex(i)]?.clear();
        await _fetchHistory(getStatusFromIndex(i));
      }
      if (context.mounted) context.loaderOverlay.hide();
      _isLoading = false;
      setState(() {});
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
        Navigator.of(context).popUntil((route) => route.isFirst);
        return true;
      },
      child: Scaffold(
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
                                  height: MediaQuery.of(context).size.height * 0.9 - 40,
                                  width: MediaQuery.of(context).size.width,
                                  child: ListView.builder(
                                    controller: _scrollController[0],
                                    itemCount: _deals[OrderStatus.dealerPost]!.length + 1,
                                    itemBuilder: (context, index) {
                                      if (index < _deals[OrderStatus.dealerPost]!.length) {
                                        return Column(
                                          children: [
                                            DealRecord(
                                              deal: _deals[OrderStatus.dealerPost]![index],
                                              onTap: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(builder: (context) {
                                                    return ViewOrderScreen(
                                                      order: _deals[OrderStatus.dealerPost]![index],
                                                      floatingButtonLabel: '確定刊登',
                                                      floatingButtonAction: () async {
                                                        Order.publishDeal(
                                                          id: _deals[OrderStatus.dealerPost]![index].id,
                                                          undo: false,
                                                        );
                                                        Navigator.of(context).pushReplacement(
                                                          MaterialPageRoute(
                                                            builder: (context) => const CreatedDealScreen(tabindex: 1),
                                                          ),
                                                        );
                                                      },
                                                      secondaryButton: TextButton(
                                                        style: TextButton.styleFrom(
                                                          splashFactory: NoSplash.splashFactory,
                                                        ),
                                                        onPressed: () {
                                                          Navigator.of(context).push(
                                                            MaterialPageRoute(
                                                              builder: (context) => const DealEditScreen(),
                                                            ),
                                                          );
                                                        },
                                                        child: UnderlineText(
                                                          text: '更改資料',
                                                          style: TextStyle(
                                                            color: AppColor.paragraph,
                                                            fontSize: 14,
                                                          ),
                                                          color: AppColor.primary,
                                                        ),
                                                      ),
                                                    );
                                                  }),
                                                );
                                              },
                                            ),
                                            index != _deals[OrderStatus.dealerPost]!.length - 1 ||
                                                    _deals[OrderStatus.dealerPost]!.length < 4
                                                ? const Divider(
                                                    thickness: 1.1,
                                                    height: 0,
                                                    indent: 0,
                                                  )
                                                : Container(),
                                          ],
                                        );
                                      } else {
                                        return Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Center(
                                            child: _hasMore[OrderStatus.dealerPost] == true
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
                        ? _deals[OrderStatus.dealerApply]!.isNotEmpty
                            ? RefreshIndicator(
                                onRefresh: refresh,
                                child: SizedBox(
                                  height: MediaQuery.of(context).size.height * 0.9 - 40,
                                  width: MediaQuery.of(context).size.width,
                                  child: ListView.builder(
                                    controller: _scrollController[1],
                                    itemCount: _deals[OrderStatus.dealerApply]!.length + 1,
                                    itemBuilder: (context, index) {
                                      if (index < _deals[OrderStatus.dealerApply]!.length) {
                                        return Column(
                                          children: [
                                            DealRecord(
                                              deal: _deals[OrderStatus.dealerApply]![index],
                                              onTap: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (context) {
                                                      return ViewOrderScreen(
                                                        order: _deals[OrderStatus.dealerApply]![index],
                                                        floatingButtonLabel: '任務費加碼',
                                                        floatingButtonAction: () async {
                                                          /// Apply page bottom modal
                                                          price = _deals[OrderStatus.dealerApply]![index].price;
                                                          showModalBottomSheet(
                                                            isScrollControlled: true,
                                                            context: context,
                                                            builder: (context) =>
                                                                StatefulBuilder(builder: (context, setState) {
                                                              return SizedBox(
                                                                height: MediaQuery.of(context).size.height * 0.72,
                                                                child: Padding(
                                                                  padding: const EdgeInsets.all(12.0),
                                                                  child: Column(
                                                                    children: [
                                                                      const Text(
                                                                        '任務費加碼',
                                                                        style: TextStyle(
                                                                          color: AppColor.primary,
                                                                          fontSize: 18,
                                                                        ),
                                                                      ),
                                                                      const Divider(
                                                                        thickness: 1.2,
                                                                        color: AppColor.secondary,
                                                                      ),
                                                                      const SizedBox(
                                                                        height: 5,
                                                                      ),
                                                                      Text(
                                                                        '港幣HKD',
                                                                        style: TextStyle(
                                                                          color: AppColor.paragraph,
                                                                        ),
                                                                      ),
                                                                      const SizedBox(
                                                                        height: 10,
                                                                      ),
                                                                      Text(
                                                                        '\$${price.toStringAsFixed(2)}',
                                                                        style: TextStyle(
                                                                          color: AppColor.paragraph,
                                                                          fontSize: 16,
                                                                        ),
                                                                      ),
                                                                      const SizedBox(
                                                                        height: 15,
                                                                      ),
                                                                      SizedBox(
                                                                        width: MediaQuery.of(context).size.width * 0.85,
                                                                        child: TextField(
                                                                          controller: _priceController,
                                                                          onChanged: (value) {
                                                                            setState(() {
                                                                              price = _deals[OrderStatus.dealerApply]![
                                                                                          index]
                                                                                      .price +
                                                                                  double.parse(value);
                                                                            });
                                                                          },
                                                                          keyboardType: TextInputType.number,
                                                                          decoration: const InputDecoration(
                                                                            contentPadding: EdgeInsets.zero,
                                                                            floatingLabelBehavior:
                                                                                FloatingLabelBehavior.always,
                                                                            labelText: '加碼金額',
                                                                            labelStyle: TextStyle(
                                                                              color: AppColor.primary,
                                                                              fontSize: 16,
                                                                            ),
                                                                          ),
                                                                        ),
                                                                      ),
                                                                      const SizedBox(
                                                                        height: 15,
                                                                      ),
                                                                      Row(
                                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                                        crossAxisAlignment: CrossAxisAlignment.end,
                                                                        children: [
                                                                          OutlinedButton(
                                                                            style: OutlinedButton.styleFrom(
                                                                              minimumSize: Size(
                                                                                  MediaQuery.of(context).size.width *
                                                                                      0.42,
                                                                                  35),
                                                                              backgroundColor: Colors.transparent,
                                                                              foregroundColor: AppColor.paragraph,
                                                                            ),
                                                                            onPressed: () {
                                                                              FocusManager.instance.primaryFocus
                                                                                  ?.unfocus();
                                                                              setState(() {
                                                                                price = _deals[
                                                                                        OrderStatus.dealerApply]![index]
                                                                                    .price;
                                                                              });
                                                                              _priceController.clear();
                                                                              Navigator.of(context).pop();
                                                                            },
                                                                            child: Text(
                                                                              '取消',
                                                                              style: TextStyle(
                                                                                color: AppColor.paragraph,
                                                                                fontSize: 14,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                          const SizedBox(
                                                                            width: 10,
                                                                          ),
                                                                          ElevatedButton(
                                                                            style: ElevatedButton.styleFrom(
                                                                              minimumSize: Size(
                                                                                  MediaQuery.of(context).size.width *
                                                                                      0.42,
                                                                                  35),
                                                                              elevation: 0,
                                                                              backgroundColor: AppColor.primary,
                                                                            ),
                                                                            onPressed: () {},
                                                                            child: const Text(
                                                                              '確認提交',
                                                                              style: TextStyle(
                                                                                color: Colors.white,
                                                                                fontSize: 14,
                                                                              ),
                                                                            ),
                                                                          ),
                                                                        ],
                                                                      ),
                                                                    ],
                                                                  ),
                                                                ),
                                                              );
                                                            }),
                                                          );
                                                        },
                                                        secondaryButton: TextButton(
                                                          style: TextButton.styleFrom(
                                                            splashFactory: NoSplash.splashFactory,
                                                          ),
                                                          onPressed: () {
                                                            Order.publishDeal(
                                                              id: _deals[OrderStatus.dealerApply]![index].id,
                                                              undo: true,
                                                            );
                                                            Navigator.of(context).pushReplacement(
                                                              MaterialPageRoute(
                                                                builder: (context) =>
                                                                    const CreatedDealScreen(tabindex: 0),
                                                              ),
                                                            );
                                                          },
                                                          child: UnderlineText(
                                                            text: '取消刊登',
                                                            style: TextStyle(
                                                              color: AppColor.paragraph,
                                                              fontSize: 14,
                                                            ),
                                                            color: AppColor.primary,
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                  ),
                                                );
                                              },
                                            ),
                                            index != _deals[OrderStatus.dealerApply]!.length - 1 ||
                                                    _deals[OrderStatus.dealerApply]!.length < 4
                                                ? const Divider(
                                                    thickness: 1.1,
                                                    height: 0,
                                                    indent: 0,
                                                  )
                                                : Container(),
                                          ],
                                        );
                                      } else {
                                        return Padding(
                                          padding: const EdgeInsets.all(8.0),
                                          child: Center(
                                            child: _hasMore[OrderStatus.dealerApply] == true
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
        ),
      ),
    );
  }
}
