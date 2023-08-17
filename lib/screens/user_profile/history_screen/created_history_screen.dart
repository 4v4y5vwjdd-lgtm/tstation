import 'package:deal/config/definition.dart';
import 'package:deal/models/user.dart';
import 'package:deal/screens/user_profile/widgets/created_history_item.dart';
import 'package:deal/styles/scroll_behavior.dart';
import 'package:expandable_page_view/expandable_page_view.dart';
// import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

GetIt _getIt = GetIt.instance;

class CreatedHistoryScreen extends StatefulWidget {
  final int tabindex;
  const CreatedHistoryScreen({super.key, required this.tabindex});

  @override
  State<CreatedHistoryScreen> createState() => _CreatedHistoryScreenState();
}

class _CreatedHistoryScreenState extends State<CreatedHistoryScreen>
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
  int _currentPage = 0;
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
                setState(() {
                  _currentPage = value.round();
                });
              },
              scrollBehavior: DisableScrollGlow(),
              estimatedPageSize: MediaQuery.of(context).size.height * 0.7,
              controller: _pageController,
              children: [
                Container(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height * 0.9 - 42,
                  ),
                  child: const Column(
                    children: [
                      CreatedHistoryItem(
                        image: 'assets/images/example_1.png',
                        date: '3日前',
                        title:
                            'Venenatis lectus magna fringilla urna porttitor rhoncus dolor purus non',
                        hashtags: '#清潔 #煮飯 #等位 #叫車 #排隊',
                        location: '藍田',
                        price: '258.00',
                        locationLimitation: true,
                      ),
                      CreatedHistoryItem(
                        image: 'assets/images/example_2.jpg',
                        date: '3日前',
                        title:
                            'Feugiat nisl pretium fusce id velit ut tortor pretium viverra',
                        hashtags: '#禮物 #寫論文 #自製禮物 #心思物品',
                        location: '全香港',
                        price: '約4千',
                        locationLimitation: false,
                      ),
                    ],
                  ),
                ),
                Container(
                  alignment: Alignment.center,
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.of(context).size.height * 0.9 - 42,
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
                    minHeight: MediaQuery.of(context).size.height * 0.9 - 42,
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
                    minHeight: MediaQuery.of(context).size.height * 0.9 - 42,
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
                    minHeight: MediaQuery.of(context).size.height * 0.9 - 42,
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
