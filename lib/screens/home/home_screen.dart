// ignore_for_file: sized_box_for_whitespace, prefer_const_constructors, prefer_const_literals_to_create_immutables

import 'package:flutter/material.dart';

<<<<<<< HEAD
import 'package:url_launcher/url_launcher.dart';

import 'package:deal/screens/home/widgets/list_item1.dart';
import 'package:deal/screens/home/widgets/list_item2.dart';
import 'package:deal/screens/home/widgets/list_item3.dart';
import 'package:deal/screens/home/widgets/list_item4.dart';
import 'package:deal/screens/home/widgets/list_item5.dart';
=======
import 'package:deal/screens/home/widgets/list_item.dart';
>>>>>>> origin/kelvin

import '../../config/definition.dart';
import '../../styles/text.dart';
import '../../widgets/icon_text_button.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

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
<<<<<<< HEAD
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
                                    onPress: () {},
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
=======
                  child: Column(
                    children: [
                      IntrinsicHeight(
                        /// VerticalDivider needs a IntrinsicHeight to properly display the divider bar
                        /// See: https://stackoverflow.com/a/49388387
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            IconTextButton(
                              onPress: () {},
                              image: Image.asset(
                                'assets/images/btn/nearinfo.png',
                              ),
                              text: Text('地圖顯示'),
                            ),
                            const VerticalDivider(
                              thickness: 1.5,
                              color: AppColor.secondary,
                            ),
                            IconTextButton(
                              onPress: () => '',
                              image: Image.asset(
                                'assets/images/btn/nearmap.png',
                              ),
                              text: Text('資料顯示'),
                            ),
                          ],
                        ),
                      ),
                    ],
>>>>>>> origin/kelvin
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
<<<<<<< HEAD
                          onPressed: () {},
=======
                          onPressed: () => '',
>>>>>>> origin/kelvin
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
<<<<<<< HEAD
                          onPressed: () {},
=======
                          onPressed: () => '',
>>>>>>> origin/kelvin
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
            ListItem1(
              image: 'assets/images/app1.jpg',
              date: '2019-07-19',
              title:
                  'testing create awdawdawdawdawdawdawdawdawdawdawdawawdawdawdawd',
              hashtags: '清潔 煮飯 等位 叫車 排隊',
              location: '藍田',
              price: '258.00',
              locationLimitation: true,
            ),
            ListItem2(
              image: 'assets/images/app2.jpg',
              date: '2019-07-19',
              title: 'testing update',
              hashtags: '清潔 煮飯 等位 叫車 排隊',
              location: '藍田',
              price: '258.00',
              locationLimitation: true,
            ),
            ListItem3(
              image: 'assets/images/app3.jpeg',
              date: '2019-07-19',
              title: 'yello BG Blue text',
              hashtags: [
                '清潔',
                '煮飯',
                '等位',
                '叫車',
                '排隊',
              ],
              location: '藍田',
              price: '258.00',
              locationLimitation: true,
            ),
            ListItem3(
              image: 'assets/images/app3.jpeg',
              date: '2019-07-19',
              title: 'Long category name',
              hashtags: [
                '玩具模型及精品',
                '玩具模型及精品',
                '玩具模型及精品',
                '玩具模型及精品',
                '玩具模型及精品',
              ],
              location: '藍田',
              price: '258.00',
              locationLimitation: true,
            ),
            ListItem4(
              image: 'assets/images/app4.jpg',
              date: '2019-07-19',
              title: 'Blue BG yellow text',
              hashtags: [
                '清潔',
                '煮飯',
                '等位',
                '叫車',
                '排隊',
              ],
              location: '藍田',
              price: '258.00',
              locationLimitation: true,
            ),
            ListItem4(
              image: 'assets/images/app4.jpg',
              date: '2019-07-19',
              title: 'testing user',
              hashtags: [
                '玩具模型及精品',
                '玩具模型及精品',
                '玩具模型及精品',
                '玩具模型及精品',
                '玩具模型及精品',
              ],
              location: '藍田',
              price: '258.00',
              locationLimitation: true,
            ),
            ListItem4(
              image: 'assets/images/app4.jpg',
              date: '2019-07-19',
              title: 'testing user',
              hashtags: [
                '玩具模型及精品',
                '玩具模型及精品',
                '玩具模型及精品',
                '玩具模型及精品',
              ],
              location: '藍田',
              price: '258.00',
              locationLimitation: true,
            ),
            ListItem5(
              image: 'assets/images/app4.jpg',
              date: '2019-07-19',
              title: 'testing user',
              hashtags: [
                '玩具模型及精品',
                '玩具模型及精品',
                '玩具模型及精品',
                '玩具模型及精品',
                '玩具模型及精品',
              ],
              location: '藍田',
              price: '258.00',
              locationLimitation: true,
            ),
            ListItem5(
              image: 'assets/images/app4.jpg',
              date: '2019-07-19',
              title: 'username stick with location and price',
              hashtags: [
                '玩具模型及精品',
                '玩具模型及精品',
                '玩具模型及精品',
                '玩具模型及精品',
              ],
              location: '藍田',
              price: '258.00',
              locationLimitation: true,
            ),
            ListItem5(
              image: 'assets/images/app4.jpg',
              date: '2019-07-19',
              title: 'testing user',
              hashtags: [
                '清潔',
                '煮飯',
                '等位',
                '叫車',
                '排隊',
              ],
              location: '藍田',
              price: '258.00',
              locationLimitation: true,
            ),
            ListItem5(
              image: 'assets/images/app4.jpg',
              date: '2019-07-19',
              title: 'testing user',
              hashtags: [
                '清潔',
              ],
              location: '藍田',
              price: '258.00',
              locationLimitation: true,
            ),
            ListItem5(
              image: 'assets/images/app4.jpg',
              date: '2019-07-19',
              title: 'username stick with location and price',
              hashtags: [
                '玩具模型及精品',
                '玩具模型及精品',
                '玩具模型及精品',
              ],
              location: '藍田',
              price: '258.00',
              locationLimitation: true,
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
