import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../models/idle/product_model.dart';
import '../../../models/listing_blind_box_summary.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../utils/dialog.dart';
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

  final _user = GetIt.instance.get<User>();
  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _provider = GetIt.instance.get<MineProvider>();
    if (_user.isLoggedIn) {
      _provider.loadCounts();
      _provider.loadBlindBoxSummary();
      _provider.loadPage(ProductStatus.selling);
    }
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        //  切 Tab 自动关闭多选，规避跨页面误操作
        _provider.exitMultiSelectMode();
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
    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<MineProvider>(
        builder: (context, provider, _) {
          final currentStatus = ProductStatus.values[_tabController.index];

          return Scaffold(
            backgroundColor: const Color(0xfff5f5f5),
            bottomNavigationBar: provider.isMultiSelectMode
                ? _buildBatchActionBar(context, provider, currentStatus)
                : null,
            body: SafeArea(
              child: NestedScrollView(
                headerSliverBuilder: (context, innerBoxIsScrolled) {
                  return [
                    SliverToBoxAdapter(
                      child: Column(
                        children: [
                          UserInfoCard(onPostItem: () => onPost(context)),
                          if (_user.isLoggedIn)
                            ListingBlindBoxBanner(
                              summary: provider.blindBoxSummary ?? ListingBlindBoxSummary.empty,
                              onReturned: provider.loadBlindBoxSummary,
                            ),
                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                    SliverOverlapAbsorber(
                      handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
                      sliver: SliverPersistentHeader(
                        pinned: true,
                        delegate: _TabBarDelegate(
                          TabBar(
                            controller: _tabController,
                            dividerColor: AppColor.paragraph.withValues(alpha: 0.2),
                            tabAlignment: TabAlignment.fill,
                            indicatorSize: TabBarIndicatorSize.tab,
                            labelPadding: EdgeInsets.zero,
                            indicatorColor: AppColor.secondary,
                            labelColor: AppColor.secondary,
                            unselectedLabelColor: AppColor.paragraph,
                            tabs: [
                              Tab(child: Text(L10n.of(context)!.publishing, style: const TextStyle(fontSize: 14), softWrap: false, overflow: TextOverflow.fade)),
                              Tab(child: Text(L10n.of(context)!.soldOut, style: const TextStyle(fontSize: 14), softWrap: false, overflow: TextOverflow.fade)),
                              Tab(child: Text(L10n.of(context)!.delisted, style: const TextStyle(fontSize: 14), softWrap: false, overflow: TextOverflow.fade)),
                            ],
                          ),
                        ),
                      ),
                    )
                  ];
                },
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

  ///底部多选工具操作栏 (带弹窗拦截询问)
  Widget _buildBatchActionBar(BuildContext context, MineProvider provider, ProductStatus status) {
    final count = provider.selectedProductIds.length;
    final isAllSelected = provider.isAllSelected(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.05), blurRadius: 10, offset: const Offset(0, -4))],
      ),
      child: SafeArea(
        child: Row(
          children: [
            TextButton(
              onPressed: () => provider.exitMultiSelectMode(),
              style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 4)),
              child: Text(L10n.of(context)!.cancel, style: TextStyle(color: AppColor.paragraph, fontSize: 14)),
            ),
            GestureDetector(
              onTap: () => provider.toggleSelectAll(status),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      activeColor: AppColor.primary,
                      value: isAllSelected,
                      onChanged: (_) => provider.toggleSelectAll(status),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    isAllSelected ? L10n.of(context)!.cancelSelection : L10n.of(context)!.selectAll,
                    style: const TextStyle(fontSize: 14, color: Colors.black87),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Text(L10n.of(context)!.itemSelect(count), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            const SizedBox(width: 8),

            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                reverse: true,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    if (status == ProductStatus.selling) ...[
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColor.secondary, foregroundColor: Colors.white, elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 10)),
                        onPressed: count == 0 ? null : () async {
                          await twoBtnDialog(context: context, title: L10n.of(context)!.friendlyReminder, msg:L10n.of(context)!.confirmMarkSold(count), submitText: L10n.of(context)!.confirm,
                              onSubmit: () async {
                                Navigator.of(context).pop();
                                await provider.batchUpdateProductStatus(ProductStatus.sold);
                              });
                        },
                        child: Text(L10n.of(context)!.soldOut, style: const TextStyle(fontSize: 13)),
                      ),
                      // const SizedBox(width: 6),
                      // ElevatedButton(
                      //   style: ElevatedButton.styleFrom(backgroundColor: AppColor.primary, foregroundColor: Colors.white, elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 10)),
                      //   onPressed: count == 0 ? null : () async {
                      //     await twoBtnDialog(context: context, title: L10n.of(context)!.friendlyReminder, msg: L10n.of(context)!.confirmDelist(count), submitText: L10n.of(context)!.confirm,
                      //         onSubmit: () async {
                      //           Navigator.of(context).pop();
                      //           await provider.batchUpdateProductStatus(ProductStatus.off);
                      //         });
                      //   },
                      //   child: Text(L10n.of(context)!.delist, style: const TextStyle(fontSize: 13)),
                      // ),
                      // const SizedBox(width: 6),
                    ],
                    if (status == ProductStatus.off) ...[
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColor.primary, foregroundColor: Colors.white, elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 10)),
                        onPressed: count == 0 ? null : () async {
                          await twoBtnDialog(context: context, title: L10n.of(context)!.friendlyReminder, msg: L10n.of(context)!.confirmRelist(count), submitText: L10n.of(context)!.confirm,
                              onSubmit: () async {
                                Navigator.of(context).pop();
                                await provider.batchUpdateProductStatus(ProductStatus.selling);
                              });
                        },
                        child: Text(L10n.of(context)!.relist, style: const TextStyle(fontSize: 13)),
                      ),
                      const SizedBox(width: 6),
                    ],

                    //  通用删除
                    if(status != ProductStatus.selling)...[
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: AppColor.secondary, foregroundColor: Colors.white, elevation: 0, padding: const EdgeInsets.symmetric(horizontal: 10)),
                        onPressed: count == 0 ? null : () async {
                          await twoBtnDialog(context: context, title: L10n.of(context)!.friendlyReminder, msg: L10n.of(context)!.confirmDeleteItems(count), submitText: L10n.of(context)!.confirm,
                              onSubmit: () async {
                                Navigator.of(context).pop();
                                await provider.batchDeleteProducts();
                              });
                        },
                        child: Text(L10n.of(context)!.delete, style: const TextStyle(fontSize: 13)),
                      ),
                    ]
                  ],
                ),
              ),
            ),
          ],
        ),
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