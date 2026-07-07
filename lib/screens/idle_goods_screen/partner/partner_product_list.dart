import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../l10n/l10n.dart';
import '../../../models/idle/product_model.dart';
import '../../../styles/color.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../../idle_market/idle_market_product_detail_screen.dart';
import 'partner_detail_provider.dart';

class PartnerProductList extends StatefulWidget {
  final ProductStatus status;
  const PartnerProductList({super.key, required this.status});

  @override
  State<PartnerProductList> createState() => _UserProductListState();
}

class _UserProductListState extends State<PartnerProductList> {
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
    // 触底加载下一页
    if (_scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 100) {
      context.read<PartnerDetailProvider>().loadPage(widget.status);
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PartnerDetailProvider>();
    final items = provider.getItems(widget.status);
    final isLoading = provider.isLoading(widget.status);
    final hasMore = provider.hasMore(widget.status);

    if (isLoading && items.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (items.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => context.read<PartnerDetailProvider>().loadPage(widget.status, isRefresh: true),
        child: ListView(
          children: [
            const SizedBox(height: 100),
            Center(child: Text(L10n.of(context)!.noRelatedItems, style: const TextStyle(color: Colors.grey))),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => context.read<PartnerDetailProvider>().loadPage(widget.status, isRefresh: true),
      child: ListView.builder(
        controller: _scrollController,
        padding: const EdgeInsets.only(top: 14, bottom: 30),
        itemCount: items.length + 1,
        itemBuilder: (context, index) {
          if (index == items.length) {
            return _buildFooter(isLoading, hasMore);
          }
          return _buildProductItem(context, items[index]);
        },
      ),
    );
  }

  // 底部指示器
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

  // 进入详情页
  void _openDetail(BuildContext context, ProductModel product) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => IdleMarketProductDetailScreen(
          productId: product.id,
          ownerActionBar: null,
        ),
      ),
    );
  }

  Widget _buildProductItem(BuildContext context, ProductModel product) {
    String imageUrl = 'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9';
    if (product.images.isNotEmpty) {
      imageUrl = product.images.first.displayUrl;
    }

    return GestureDetector(
      onTap: () => _openDetail(context, product),
      child: Container(
        margin: const EdgeInsets.only(left: 16, right: 16, bottom: 14),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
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
                  const SizedBox(height: 2),
                  Text(
                    product.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600, height: 1.3),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    formatPrice2(price: product.price),
                    style: TextStyle(fontSize: 20, color: AppColor.secondary, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    timeAgoDisplay(product.createdAt),
                    style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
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