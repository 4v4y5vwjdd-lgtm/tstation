import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../models/idle/product_model.dart';
import '../../../styles/color.dart';
import 'partner_detail_provider.dart';
import 'partner_info_card.dart';
import 'partner_product_list.dart';

class PartnerDetailScreen extends StatefulWidget {
  final int partnerId;

  const PartnerDetailScreen({super.key, required this.partnerId});

  @override
  State<PartnerDetailScreen> createState() => _PartnerDetailScreenState();
}

class _PartnerDetailScreenState extends State<PartnerDetailScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 使用 ChangeNotifierProvider 包裹，使子组件共享状态
    return ChangeNotifierProvider(
      create: (_) => PartnerDetailProvider(partnerId: widget.partnerId)..init(),
      child: Scaffold(
        backgroundColor: const Color(0xfff5f5f5),
        appBar: AppBar(
          backgroundColor: AppColor.primary,
          elevation: 0.0,
          title: Text(
            L10n.of(context)!.sellerInformationShort,
            style: const TextStyle(fontSize: 18.0, color: Colors.white),
          ),
          leading: IconButton(
            icon:
                const Icon(Icons.arrow_back_ios_outlined, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          centerTitle: true,
        ),
        body: SafeArea(
          child: Consumer<PartnerDetailProvider>(
              builder: (context, provider, child) {
            if (!provider.isInitialized) {
              return Center(child: CircularProgressIndicator());
            }
            if (provider.partner == null) {
              return Center(child: Text(L10n.of(context)!.retry));
            }
            _tabController.addListener(() {
              if (!_tabController.indexIsChanging) {
                // 通过 context 触发对应 Tab 的懒加载
                Provider.of<PartnerDetailProvider>(context, listen: false)
                    .handleTabSwitch(_tabController.index);
              }
            });
            return NestedScrollView(
              headerSliverBuilder: (context, innerBoxIsScrolled) {
                return [
                  // 🚀 第一部分：分离出去的顶部用户基础信息与计数面板
                  SliverToBoxAdapter(
                      child: Column(
                    children: [
                      PartnerInfoCard(),
                    ],
                  )),

                  // 🚀 第二部分：分离出去的 TabBar 控制夹片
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
                        tabs: [
                          Tab(
                              child: Text(L10n.of(context)!.publishing,
                                  style: TextStyle(fontSize: 14),
                                  softWrap: false,
                                  overflow: TextOverflow.fade)),
                          Tab(
                              child: Text(L10n.of(context)!.soldOut,
                                  style: TextStyle(fontSize: 14),
                                  softWrap: false,
                                  overflow: TextOverflow.fade)),
                        ],
                      ),
                    ),
                  ),
                ];
              },
              // 🚀 下方联动的主内容区
              body: TabBarView(
                controller: _tabController,
                children: const [
                  PartnerProductList(status: ProductStatus.selling),
                  PartnerProductList(status: ProductStatus.sold),
                ],
              ),
            );
          }),
        ),
      ),
    );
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
