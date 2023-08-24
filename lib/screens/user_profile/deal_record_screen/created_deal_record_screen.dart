// import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:get_it/get_it.dart';
import 'package:get_time_ago/get_time_ago.dart';
import 'package:loader_overlay/loader_overlay.dart';

import 'package:deal/config/definition.dart';
import 'package:deal/enums/order_status.dart';
import 'package:deal/models/user.dart';
import 'package:deal/screens/user_profile/widgets/deal_record.dart';
import 'package:deal/screens/user_profile/widgets/no_record.dart';
import 'package:deal/styles/scroll_behavior.dart';
import 'package:deal/utils/price_estimate.dart';

import '../../../models/order.dart';

GetIt _getIt = GetIt.instance;

class CreatedDealRecordScreen extends StatefulWidget {
  final int tabindex;
  const CreatedDealRecordScreen({super.key, required this.tabindex});

  @override
  State<CreatedDealRecordScreen> createState() =>
      _CreatedDealRecordScreenState();
}

class _CreatedDealRecordScreenState extends State<CreatedDealRecordScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 5,
    vsync: this,
    initialIndex: widget.tabindex,
  );
  late final PageController _pageController = PageController(
    keepPage: false,
    initialPage: widget.tabindex,
  );
  User user = _getIt.get<User>();
  List<Order> _deals = [];
  late int _currentPage;
  bool _isLoading = true;

  Future<void> refresh() async {
    _deals = await Order.getDealHistory(status: OrderStatus.post, all: false);
    setState(() {});
  }

  @override
  void initState() {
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
    GetTimeAgo.setDefaultLocale('zh_tr');
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      _deals = await Order.getDealHistory(status: OrderStatus.post, all: false);
      if (context.mounted) context.loaderOverlay.hide();
      _isLoading = false;
      setState(() {});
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
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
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
                  _tabController.animateTo(_currentPage);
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
                                itemCount: _deals.length,
                                itemBuilder: (context, index) {
                                  Order deal = _deals[index];
                                  return DealRecord(
                                    image: deal.thumbUrl != null
                                        ? deal.thumbUrl.toString()
                                        : '',
                                    time: GetTimeAgo.parse(
                                      deal.createTime,
                                      pattern: 'dd/MM/yyyy',
                                    ),
                                    title: deal.title,
                                    categories: deal.categories,
                                    location:
                                        _deals[index].address?.fullAddress.zhHk,
                                    price: priceEstimate(deal.price),
                                    locationLimitation: deal.address == null
                                        ? false
                                        : deal.address!.radius! > 0,
                                    ownerUsername: deal.ownerUsername,
                                  );
                                },
                              ),
                            ),
                          )
                        : const NoRecord()
                    : Container(),
                const NoRecord(),
                const NoRecord(),
                const NoRecord(),
                const NoRecord(),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
