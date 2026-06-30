import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';

import '../../../enums/verify_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/idle/product_model.dart';
import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../../../widgets/composes/expand_info_text.dart';
import '../../../widgets/custom_deal_button.dart';
import '../../idle_market/idle_market_product_detail_screen.dart';
import '../widget/product_screen.dart';
import 'mine_product_owner_action_bar.dart';
import 'mine_provider.dart';

class ProductListTunnel extends StatefulWidget {
  final ProductStatus status;
  const ProductListTunnel({super.key, required this.status});

  @override
  State<ProductListTunnel> createState() => _ProductListTunnelState();
}

class _ProductListTunnelState extends State<ProductListTunnel> {

  @override
  void initState() {
    super.initState();

  }

  @override
  void dispose() {
    super.dispose();
  }

  /* void _onScroll() {
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 100) {
      context.read<MineProvider>().loadPage(widget.status);
    }
  }*/

  ///  提取统一的刷新逻辑，确保列表和顶部数量看板同时更新
  Future<void> _handleRefresh(MineProvider provider) async {
    await Future.wait([
      provider.loadCounts(),
      provider.loadBlindBoxSummary(),
      provider.loadPage(widget.status, isRefresh: true),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MineProvider>();
    final items = provider.getItems(widget.status);
    final isLoading = provider.isLoading(widget.status);
    final hasMore = provider.hasMore(widget.status);

    if (isLoading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _handleRefresh(provider),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: [
            const SizedBox(height: 100),
            Center(child: Text(L10n.of(context)!.noRelatedItems, style: const TextStyle(color: Colors.grey))),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _handleRefresh(provider),
      child: NotificationListener<ScrollNotification>(
        onNotification: (ScrollNotification notification) {
          if (notification.metrics.pixels >= notification.metrics.maxScrollExtent - 100) {
            context.read<MineProvider>().loadPage(widget.status);
          }
          return false;
        },
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverOverlapInjector(
              handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
            ),
            SliverPadding(
              // 🚀 预留底部操作栏空间
              padding: EdgeInsets.only(top: 14, bottom: provider.isMultiSelectMode ? 90 : 30),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                      (context, index) {
                    if (index == items.length) {
                      return _buildFooter(isLoading, hasMore);
                    }
                    return _buildProductItem(context, items[index], widget.status, provider);
                  },
                  childCount: items.length + 1,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter(bool isLoading, bool hasMore) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
      );
    }
    if (!hasMore) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Center(child: Text(L10n.of(context)!.noMoreData, style: const TextStyle(color: Colors.grey, fontSize: 13))),
      );
    }
    return const SizedBox.shrink();
  }

  void _openDetail(BuildContext context, ProductModel product) {
    final mineProvider = context.read<MineProvider>();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ChangeNotifierProvider.value(
          value: mineProvider,
          child: IdleMarketProductDetailScreen(
            productId: product.id,
            ownerActionBar: MineProductOwnerActionBar.maybeFor(product),
          ),
        ),
      ),
    );
  }

  Widget _buildProductItem(BuildContext context, ProductModel product, ProductStatus currentStatus, MineProvider provider) {
    String imageUrl = 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9';
    if (product.images.isNotEmpty) {
      imageUrl = product.images.first.thumbnailUrl;
    }

    final isSelected = provider.selectedProductIds.contains(product.id);
    final isMultiMode = provider.isMultiSelectMode;

    return GestureDetector(

      onTap: isMultiMode
          ? () => provider.toggleSelectProduct(product.id)
          : () => _openDetail(context, product),
      onLongPress: () {
        if (!isMultiMode) {
          provider.enterMultiSelectMode(product.id);
        }
      },
      child: Container(
        margin: const EdgeInsets.only(left: 16, right: 16, bottom: 14),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: isMultiMode && isSelected
              ? Border.all(color: AppColor.secondary, width: 1.5)
              : null,
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (isMultiMode) ...[
              Center(
                child: Padding(
                  padding: const EdgeInsets.only(right: 10, top: 35),
                  child: SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      activeColor: AppColor.secondary,
                      value: isSelected,
                      onChanged: (_) => provider.toggleSelectProduct(product.id),
                    ),
                  ),
                ),
              ),
            ],
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: appImage(imageUrl, width: 95, height: 95, fit: BoxFit.cover),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if(product.verify == VerifyStatus.warning || product.verify == VerifyStatus.declined)...[
                    Align(
                      alignment: Alignment.centerRight,
                      child: ExpandableInfoText(text: L10n.of(context)!.dealWarnedEdit, popupText: product.rejectionReason, textStyle: TextStyle(color: AppColor.warning, fontSize: 11)),
                    ),
                    const SizedBox(height: 4),
                  ],
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatPrice2(price: product.price),
                    style: TextStyle(fontSize: 20, color: AppColor.secondary, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        timeAgoDisplay(product.updatedAt),
                        style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
                      ),
                      const Spacer(),
                      if (!isMultiMode) ...[
                        if (currentStatus == ProductStatus.selling) ...[
                          CustomDealButton(
                            onPressed: () async {
                              final res = await Navigator.of(context).push<bool>(
                                MaterialPageRoute(builder: (_) => ChangeNotifierProvider.value(value: provider, child: ProductScreen(product: product))),
                              );
                              if (res == true && context.mounted) {
                                provider.refreshCurrentTabAndCounts(currentStatus);
                              }
                            },
                            color: AppColor.primary,
                            text: L10n.of(context)!.edit2,
                            isOutlined: false,
                          ),
                        ] else if (currentStatus == ProductStatus.off)
                          CustomDealButton(
                            onPressed: () async {
                              final success = await provider.updateProductStatus(product, ProductStatus.selling);
                              if (success && context.mounted) provider.loadCounts();
                            },
                            color: AppColor.primary,
                            text: L10n.of(context)!.relist,
                            isOutlined: false,
                          ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}