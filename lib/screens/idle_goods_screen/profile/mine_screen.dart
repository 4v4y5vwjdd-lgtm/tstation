import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../l10n/l10n.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../../../utils/misc.dart';
import '../../../widgets/composes/expand_info_text.dart';
import '../../../widgets/custom_deal_button.dart';
import '../../authentication/authentication_screen.dart';
import '../widget/product_screen.dart';

class MineScreen extends StatefulWidget {
  const MineScreen({super.key});

  @override
  State<MineScreen> createState() => _MineScreenState();
}

class _MineScreenState extends State<MineScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  final List<Map<String, dynamic>> sellingItems = [
    {
      'title': 'iPhone 14 Pro Max 256G',
      'price': '899',
      'image':
      'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9',
      'time': '3小时前',
    },
    {
      'title': 'MacBook Air M2',
      'price': '1200',
      'image':
      'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9',
      'time': '1天前',
    },
  ];
  final _user = getIt.get<User>();
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Widget _buildStatItem(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 13,
            color: Colors.grey.shade600,
          ),
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required String text,
    required VoidCallback onTap,
    Color? color,
  }) {
    return CustomDealButton(onPressed: onTap, color: color ?? AppColor.url, isOutlined: false,text: text,);
  }

  Widget _buildProductItem(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(
        left: 16,
        right: 16,
        bottom: 14,
      ),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: Image.network(
              item['image'],
              width: 95,
              height: 95,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: SizedBox(
              height: 95,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item['title'],
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    formatPrice2(price: num.parse(item['price'])),
                    style:  TextStyle(
                      fontSize: 20,
                      color: AppColor.secondary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        item['time'],
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade500,
                        ),
                      ),
                      const Spacer(),
                      _buildActionButton(
                        text: '删除',
                        color: AppColor.secondary,
                        onTap: () {},
                      ),
                      SizedBox(width: 8,),
                      _buildActionButton(
                        text: '编辑',
                        onTap: () {},
                        color: AppColor.primary
                      ),


                    ],
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductList() {
    return ListView.builder(
      padding: const EdgeInsets.only(top: 14, bottom: 30),
      itemCount: sellingItems.length,
      itemBuilder: (context, index) {
        return _buildProductItem(sellingItems[index]);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xfff5f5f5),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: NestedScrollView(
                headerSliverBuilder: (context, innerBoxIsScrolled) {
                  return [
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          Container(
                            margin: const EdgeInsets.all(16),
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.04),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    GestureDetector(
                                      onTap: () async {
                                        
                                      },
                                      child: CircleAvatar(
                                        radius: 38,
                                        backgroundImage: appNetworkImage(_user.avatar),
                                      ),
                                    ),

                                    const SizedBox(width: 16),

                                    Expanded(
                                      child: _user.username == ''
                                          ? const Center(
                                        child: CircularProgressIndicator(),
                                      )
                                          : Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          /// 用户名 + 认证
                                          Text.rich(
                                            TextSpan(
                                              children: [
                                                TextSpan(
                                                  text: _user.username,
                                                ),
                                              ],
                                            ),
                                            style: TextStyle(
                                              fontSize: 20,
                                              fontWeight: FontWeight.bold,
                                              color: AppColor.title,
                                              height: 1.2,
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),

                                          const SizedBox(height: 8),
                                          /// 注册时间
                                          Row(
                                            children: [
                                              Text(
                                                L10n.of(context)!.register,
                                                style: TextStyle(
                                                  color: AppColor.paragraph,
                                                  fontSize: 12,
                                                ),
                                              ),

                                              const SizedBox(width: 4),

                                              Text(
                                                DateFormat('yyyy-MM-dd')
                                                    .format(
                                                  DateTime.parse(
                                                    _user.registerDate,
                                                  ),
                                                )
                                                    .toString(),
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: AppColor.title,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ],
                                          ),

                                          /// 简介
                                          if (_user.description != null &&
                                              _user.description!.isNotEmpty) ...[
                                            const SizedBox(height: 10),

                                            ExpandableInfoText(text: _user.description!)
                                          ],
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 22),
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceAround,
                                  children: [
                                    _buildStatItem('12', '发布中'),
                                    _buildStatItem('3', '已售出'),
                                    _buildStatItem('25', '已下架'),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // 发布按钮
                          Container(
                            margin:
                            const EdgeInsets.symmetric(horizontal: 16),
                            width: double.infinity,
                            height: 54,
                            child: ElevatedButton.icon(
                              onPressed: onPost,
                              icon: const Icon(Icons.add),
                              label:  Text(
                                '物品发布',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                elevation: 0,
                                backgroundColor: AppColor.secondary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 20),
                        ],
                      ),
                    ),

                    // Tab
                    SliverPersistentHeader(
                      pinned: true,
                      delegate: _TabBarDelegate(
                        TabBar(
                          controller: _tabController,
                          dividerColor: AppColor.paragraph.withOpacity(0.2),
                          tabAlignment: TabAlignment.fill,
                          indicatorSize: TabBarIndicatorSize.tab,
                          labelPadding: EdgeInsets.zero,
                          indicatorColor: AppColor.secondary,
                          labelColor: AppColor.secondary,
                          unselectedLabelColor: AppColor.paragraph,
                          tabs:  [
                            Tab(
                              child: Text(
                                '发布中',
                                style: TextStyle(
                                  fontSize: 14,
                                ),
                                softWrap: false,
                                overflow: TextOverflow.fade,
                              ),
                            ),
                            Tab(
                              child: Text(
                                '已售出',
                                style: TextStyle(
                                  fontSize: 14,
                                ),
                                softWrap: false,
                                overflow: TextOverflow.fade,
                              ),
                            ),
                            Tab(
                              child: Text(
                                '已下架',
                                style: TextStyle(
                                  fontSize: 14,
                                ),
                                softWrap: false,
                                overflow: TextOverflow.fade,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ];
                },
                body: TabBarView(
                  controller: _tabController,

                  children: [
                    _buildProductList(),
                    _buildProductList(),
                    _buildProductList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void onPost(){
    pushScreen(context, ProductScreen());
  }
}

class _TabBarDelegate extends SliverPersistentHeaderDelegate {
  final TabBar tabBar;

  _TabBarDelegate(this.tabBar);

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
      BuildContext context,
      double shrinkOffset,
      bool overlapsContent,
      ) {
    return Container(
      color: Colors.white,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(_TabBarDelegate oldDelegate) {
    return false;
  }
}