// ignore_for_file: sized_box_for_whitespace, prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:get_time_ago/get_time_ago.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:deal/models/order.dart';
import 'package:deal/screens/home/widgets/list_item2.dart';
import 'package:deal/screens/home/widgets/list_item3.dart';
import 'package:deal/screens/home/widgets/list_item4.dart';
import 'package:deal/screens/home/widgets/list_item5.dart';
import 'package:deal/utils/price_estimate.dart';

import '../../../models/user.dart';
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
  final User _user = _getIt.get<User>();
  List<Order> _deals = [];

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await _user.fetchUserData();
      _deals = await Order.getDealHistory(all: true);
      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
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
                          Icon(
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
                    child: Container(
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
                                      print(_deals.last.categories);
                                    },
                                    image: Image.asset(
                                      'assets/images/btn/nearmap.png',
                                    ),
                                    text: Text('地圖顯示')),
                                const VerticalDivider(
                                  thickness: 1.5,
                                  color: AppColor.secondary,
                                ),
                                IconTextButton(
                                    onPress: () {},
                                    image: Image.asset(
                                      'assets/images/btn/nearinfo.png',
                                    ),
                                    text: Text('資料顯示')),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Container(
              color: AppColor.primary,
              child: Column(
                children: [
                  Row(
                    children: [
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Padding(
                          padding: EdgeInsets.fromLTRB(10, 5, 0, 0),
                          child: WhiteText(
                            '快速搜尋',
                          ),
                        ),
                      ),
                    ],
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
            SizedBox(height: 5),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 0, 0, 0),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.watch_later_outlined,
                            color: Colors.yellow,
                          ),
                          Text('最新', style: TextStyle(color: AppColor.primary)),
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
                              GreyText('更多'),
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
            Container(
              height: 5,
              color: AppColor.primary,
            ),
            ListView.builder(
              shrinkWrap: true,
              primary: false,
              itemCount: _deals.length,
              itemBuilder: (context, index) {
                List<String> catname = [];
                for (var i = 0; i < _deals[index].categories.length; i++) {
                  catname.add(_deals[index].categories[i].name.zhCn.toString());
                }
                return ListItem5(
                  image: _deals[index].thumbUrl.toString(),
                  date: GetTimeAgo.parse(_deals[index].createTime),
                  title: _deals[index].title,
                  hashtags: catname,
                  location: _deals[index].address?.fullAddress.zhHk,
                  price: priceEstimate(_deals[index].price),
                  username: _deals[index].ownerUsername,
                  details: _deals[index].details,
                  latitude: _deals[index].address?.latitude ?? 0.0,
                  longitude: _deals[index].address?.longitude ?? 0.0,
                  locationLimitation: true,
                );
              },
            ),
            Container(
              color: AppColor.primary,
              child: Row(
                children: [],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
