import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';

import 'package:deal/models/order.dart';
import 'package:deal/screens/home/widgets/deal_item.dart';
import 'package:deal/screens/order/view_order_screen.dart';
import 'package:deal/styles/scroll_behavior.dart';

import '../../../models/user.dart';
import '../../../utils/toast.dart' as toast;
import '../../config/definition.dart';
import '../../styles/text.dart';
import '../../widgets/icon_text_button.dart';

GetIt _getIt = GetIt.instance;

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final List<Order> _deals = [];
  bool _isLoading = true; // Init & refresh loading

  final _scrollController = ScrollController();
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
    await _fetchHistory();
    _isLoading = false;
  }

  Future<void> _fetchHistory() async {
    if (_isFetching) return;
    _isFetching = true;
    try {
      List<Order> record = [];
      // List<Order> record = await Order.getDealHistory(all: true, page: _page);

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

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _fetchHistory();
      _isLoading = false;
      if (mounted) {
        setState(() {});
      }
    });

    // Controller for fetching on scroll
    _scrollController.addListener(() async {
      if (_scrollController.position.maxScrollExtent ==
          _scrollController.offset) {
        _fetchHistory();
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: refresh,
      child: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          controller: _scrollController,
          child: Column(
            children: [
              Row(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 0, 0, 0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          children: [
                            Column(
                              children: [
                                Text(
                                  '附近',
                                  style: TextStyle(color: AppColor.paragraph),
                                ),
                                Text(
                                  'ORDER',
                                  style: TextStyle(color: AppColor.paragraph),
                                ),
                              ],
                            ),
                            const Icon(
                              Icons.arrow_forward_ios,
                              color: Colors.yellow,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 5, 0, 0),
                      child: Column(
                        children: [
                          IntrinsicHeight(
                            // VerticalDivider needs a IntrinsicHeight to properly display the divider bar
                            // see: https://stackoverflow.com/a/49388387
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                IconTextButton(
                                    onPress: () {
                                      // print(_deals[0].address == null);
                                    },
                                    image: Image.asset(
                                      'assets/images/btn/nearmap.png',
                                    ),
                                    text: const Text('地圖顯示')),
                                const VerticalDivider(
                                  thickness: 1.5,
                                  color: AppColor.secondary,
                                ),
                                IconTextButton(
                                    onPress: () {
                                      // print(_deals[0].id);
                                    },
                                    image: Image.asset(
                                      'assets/images/btn/nearinfo.png',
                                    ),
                                    text: const Text('資料顯示')),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                color: AppColor.primary,
                child: Column(
                  children: [
                    const Align(
                      alignment: Alignment.centerLeft,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(10, 5, 0, 0),
                        child: WhiteText(
                          '快速搜尋',
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5.0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              fixedSize: Size(
                                  MediaQuery.of(context).size.width * 0.3, 30),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/btn/search.png',
                                  height: 25,
                                ),
                                const Text(
                                  '搜尋',
                                  style: TextStyle(
                                    color: AppColor.primary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              fixedSize: Size(
                                  MediaQuery.of(context).size.width * 0.3, 30),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/btn/cat.png',
                                  height: 25,
                                ),
                                const Text(
                                  '類別',
                                  style: TextStyle(color: AppColor.primary),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton(
                            onPressed: () {},
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.white,
                              fixedSize: Size(
                                  MediaQuery.of(context).size.width * 0.3, 30),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Image.asset(
                                  'assets/images/btn/area.png',
                                  height: 25,
                                ),
                                const Text(
                                  '區域',
                                  style: TextStyle(color: AppColor.primary),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Padding(
                    padding: EdgeInsets.fromLTRB(8, 0, 0, 0),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.watch_later_outlined,
                              color: Colors.yellow,
                            ),
                            Text('最新',
                                style: TextStyle(color: AppColor.primary)),
                          ],
                        )
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      Row(
                        children: [
                          TextButton(
                            onPressed: () {},
                            child: Row(
                              children: [
                                const GreyText('更多'),
                                Icon(
                                  Icons.arrow_forward_ios,
                                  color: AppColor.paragraph,
                                  size: 12,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  )
                ],
              ),
              const Divider(
                thickness: 1.2,
              ),
              !_isLoading
                  ? ListView.builder(
                      shrinkWrap: true,
                      primary: false,
                      itemCount: _deals.length + 1,
                      itemBuilder: (context, index) {
                        if (index < _deals.length) {
                          return DealItem(
                            order: _deals[index],
                            isLast: index == _deals.length - 1,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ViewOrderScreen(
                                    order: _deals[index],
                                    floatingButtonLabel: '提出申請',
                                  ),
                                ),
                              );
                            },
                          );
                        } else {
                          return Center(
                            child: _hasMore
                                ? const Padding(
                                    padding: EdgeInsets.all(8.0),
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  )
                                : Container(),
                          );
                        }
                      },
                    )
                  : Padding(
                      padding: EdgeInsets.only(top: MediaQuery.of(context).size.width * 0.45),
                      child: const Center(
                        child: CircularProgressIndicator(),
                      ),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
