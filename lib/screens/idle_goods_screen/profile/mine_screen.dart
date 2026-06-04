import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../models/idle/product_model.dart';
import '../../../models/listing_blind_box_summary.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../authentication/authentication_screen.dart';
import '../widget/product_screen.dart';
import 'listing_blind_box_banner.dart';
import 'mine_provider.dart';
import 'product_list_tunnel.dart';
import 'user_info_card.dart';

class MineScreen extends StatefulWidget {
  const MineScreen({super.key});

  @override
  State<MineScreen> createState() => _MineScreenState();
}

class _MineScreenState extends State<MineScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late MineProvider _provider;

  final _user = getIt.get<User>();
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _provider = getIt.get<MineProvider>();
    if(_user.isLoggedIn){
      _provider.loadCounts();
      _provider.loadBlindBoxSummary();
      _provider.loadPage(ProductStatus.selling);
    }
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _provider.handleTabSwitch(_tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 使用 ChangeNotifierProvider 包裹，使子组件共享状态
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<MineProvider>(
        builder: (context, provider, _) {
          return Scaffold(
        backgroundColor: const Color(0xfff5f5f5),
        body: SafeArea(
          child: NestedScrollView(
            headerSliverBuilder: (context, innerBoxIsScrolled) {
              return [
                // 🚀 第一部分：分离出去的顶部用户基础信息与计数面板
                 SliverToBoxAdapter(
                  child: Column(
                    children: [
                      UserInfoCard(),
                      if (_user.isLoggedIn)
                        ListingBlindBoxBanner(
                          summary: provider.blindBoxSummary ?? ListingBlindBoxSummary.empty,
                          onReturned: provider.loadBlindBoxSummary,
                        ),
                      Container(
                        margin:
                        const EdgeInsets.symmetric(horizontal: 16),
                        width: double.infinity,
                        height: 54,
                        child: ElevatedButton.icon(
                          onPressed: ()=> onPost(context),
                          icon: const Icon(Icons.add),
                          label:  Text(
                            L10n.of(context)!.postItem,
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
                      SizedBox(height: 20),
                    ],
                  )

                ),

                // 🚀 第二部分：分离出去的 TabBar 控制夹片
                SliverOverlapAbsorber(handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
                sliver: SliverPersistentHeader(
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
                        Tab(child: Text(L10n.of(context)!.publishing, style: TextStyle(fontSize: 14), softWrap: false, overflow: TextOverflow.fade)),
                        Tab(child: Text(L10n.of(context)!.soldOut, style: TextStyle(fontSize: 14), softWrap: false, overflow: TextOverflow.fade)),
                        Tab(child: Text(L10n.of(context)!.delisted, style: TextStyle(fontSize: 14), softWrap: false, overflow: TextOverflow.fade)),
                      ],
                    ),
                  ),
                ),)
              ];
            },
            // 🚀 下方联动的主内容区
            body: TabBarView(
              controller: _tabController,
              children: const [
                ProductListTunnel(status: ProductStatus.selling),
                ProductListTunnel(status: ProductStatus.sold),
                ProductListTunnel(status: ProductStatus.off),
              ],
            ),
          ),
        ),
          );
        },
      ),
    );
  }

  void onPost(BuildContext context) async {
    final hasChanged = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: _provider,
          child: const ProductScreen(),
        ),
      ),
    );


    if (hasChanged == true && mounted) {
      final currentStatus = ProductStatus.values[_tabController.index];
      _provider.refreshCurrentTabAndCounts(currentStatus);
    }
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