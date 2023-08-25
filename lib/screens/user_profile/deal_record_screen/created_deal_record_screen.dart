import 'package:deal/config/definition.dart';
import 'package:deal/enums/order_status.dart';
import 'package:deal/models/user.dart';
import 'package:deal/screens/user_profile/widgets/deal_record.dart';
import 'package:deal/styles/scroll_behavior.dart';
import 'package:expandable_page_view/expandable_page_view.dart';
// import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:get_time_ago/get_time_ago.dart';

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
    initialPage: widget.tabindex,
  );
  User user = _getIt.get<User>();
  List<Order> _deals = [];
  int _currentPage = 0;

  Future<void> refresh() async {
    _deals = await Order.getDealHistory(OrderStatus.post);
    setState(() {});
  }

  @override
  void initState() {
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
      _deals = await Order.getDealHistory(OrderStatus.post);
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
                });
              },
              scrollBehavior: DisableScrollGlow(),
              estimatedPageSize: MediaQuery.of(context).size.height * 0.7,
              controller: _pageController,
              children: [
                RefreshIndicator(
                  onRefresh: refresh,
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.9 - 40,
                    width: MediaQuery.of(context).size.width,
                    child: ListView.builder(
                      itemCount: _deals.length,
                      itemBuilder: (context, index) {
                        return DealRecord(
                          image: _deals[index].thumbUrl.toString(),
                          time: GetTimeAgo.parse(_deals[index].createTime),
                          title: _deals[index].title,
                          categories: '',
                          location: '藍田',
                          price: _deals[index].price,
                          locationLimitation: true,
                          ownerUsername: _deals[index].ownerUsername,
                        );
                      },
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
