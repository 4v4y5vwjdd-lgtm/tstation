import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../models/idle/product_model.dart';
import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../../../widgets/custom_deal_button.dart';
import '../../idle_market/idle_market_product_detail_screen.dart';
import '../widget/product_screen.dart';
import 'mine_product_owner_action_bar.dart';
import 'user_provider.dart';

class ProductListTunnel extends StatefulWidget {
  final ProductStatus status;
  const ProductListTunnel({super.key, required this.status});

  @override
  State<ProductListTunnel> createState() => _ProductListTunnelState();
}

class _ProductListTunnelState extends State<ProductListTunnel> {
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // 距离底部还有 100 像素时提前触发加载下一页，体验更流畅
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 100) {
      context.read<MineProvider>().loadPage(widget.status);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<MineProvider>();
    final items = provider.getItems(widget.status);
    final isLoading = provider.isLoading(widget.status);
    final hasMore = provider.hasMore(widget.status);

    // 如果该 Tab 正在第一次加载且列表为空，展示 Loading
    if (isLoading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => context.read<MineProvider>().loadPage(widget.status, isRefresh: true),
        child: ListView(
          children:  [
            SizedBox(height: 100),
            Center(child: Text(L10n.of(context)!.noRelatedItems, style: TextStyle(color: Colors.grey))),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<MineProvider>().loadPage(widget.status, isRefresh: true),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.only(top: 14, bottom: 30),
        // 项数 + 1 是为了在最底部渲染“加载中...”或“没有更多”的提示足部
        itemCount: items.length + 1,
        itemBuilder: (context, index) {
          if (index == items.length) {
            return _buildFooter(isLoading, hasMore);
          }
          return _buildProductItem(context, items[index], widget.status);
        },
      ),
    );
  }

  // 底部上拉加载状态指示器
  Widget _buildFooter(bool isLoading, bool hasMore) {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))),
      );
    }
    if (!hasMore) {
      return  Padding(
        padding: EdgeInsets.symmetric(vertical: 16),
        child: Center(child: Text(L10n.of(context)!.noMoreData, style: TextStyle(color: Colors.grey, fontSize: 13))),
      );
    }
    return const SizedBox.shrink();
  }

  // 单项物品卡片样式保持不变 (仅取值转为 product 对象强类型)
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

  Widget _buildProductItem(BuildContext context, ProductModel product, ProductStatus currentStatus) {
    final provider = context.read<MineProvider>();
    String imageUrl = 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9';
    if (product.images.isNotEmpty) {
      imageUrl = product.images.first.url;
    }

    return Container(
      margin: const EdgeInsets.only(left: 16, right: 16, bottom: 14),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
      ),
      child: GestureDetector(
          onTap: () => _openDetail(context, product),
          child:Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              ClipRRect(
                borderRadius: BorderRadius.circular(14),
                child: Image.network(
                  imageUrl,
                  width: 95,
                  height: 95,
                  fit: BoxFit.cover,
                  errorBuilder: (c, e, s) => Container(
                    color: Colors.grey.shade300,
                    width: 95,
                    height: 95,
                    child: const Icon(Icons.image_not_supported),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      formatPrice2(price: product.price),
                      style: TextStyle(
                        fontSize: 20,
                        color: AppColor.secondary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          timeAgoDisplay(product.createdAt),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade500,
                          ),
                        ),
                        const Spacer(),
                        if (currentStatus == ProductStatus.selling) ...[
                          CustomDealButton(
                            onPressed: () => provider.updateProductStatus(
                              product,
                              ProductStatus.off,
                            ),
                            color: AppColor.secondary,
                            text: L10n.of(context)!.delist,
                            isOutlined: false,
                          ),
                          const SizedBox(width: 8),
                          CustomDealButton(
                            onPressed: () async{
                              final res = await Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => ChangeNotifierProvider.value(
                                    value: provider,
                                    child: ProductScreen(product: product)
                                  ),
                                ),
                              );
                              if(res){
                                provider.refreshCurrentTabAndCounts(currentStatus);
                              }
                            },
                            color: AppColor.primary,
                            text: L10n.of(context)!.edit2,
                            isOutlined: false,
                          ),
                        ] else if (currentStatus == ProductStatus.off)
                          CustomDealButton(
                            onPressed: () => provider.updateProductStatus(
                              product,
                              ProductStatus.selling,
                            ),
                            color: AppColor.primary,
                            text: L10n.of(context)!.relist,
                            isOutlined: false,
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          )
      ),
    );
  }
}