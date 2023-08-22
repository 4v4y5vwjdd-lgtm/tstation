// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:deal/config/definition.dart';
import 'package:deal/models/user.dart';
import 'package:deal/styles/scroll_behavior.dart';
import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

GetIt _getIt = GetIt.instance;

class AcceptedDealRecordScreen extends StatefulWidget {
  final int tabindex;
  const AcceptedDealRecordScreen({super.key, required this.tabindex});

  @override
  State<AcceptedDealRecordScreen> createState() =>
      _AcceptedDealRecordScreenState();
}

class _AcceptedDealRecordScreenState extends State<AcceptedDealRecordScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 5,
    vsync: this,
    initialIndex: widget.tabindex,
  );
  late final PageController _pageController = PageController(
    initialPage: widget.tabindex,
  );
  late int _currentPage;
  User user = _getIt.get<User>();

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
