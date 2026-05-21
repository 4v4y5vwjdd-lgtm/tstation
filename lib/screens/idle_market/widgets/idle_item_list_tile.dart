import 'package:flutter/material.dart';

import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../idle_market_preview_data.dart';

/// 闲置物品横排列表项（搜寻结果列表模式，独立于 [DealList]）。
class IdleItemListTile extends StatelessWidget {
  const IdleItemListTile({
    super.key,
    required this.title,
    required this.price,
    required this.imageUrls,
    required this.publishedAt,
    this.onTap,
  });

  final String title;
  final num price;
  final List<String> imageUrls;
  final DateTime publishedAt;
  final VoidCallback? onTap;

  factory IdleItemListTile.fromPreview(IdleMarketPreviewRow row, {VoidCallback? onTap}) {
    return IdleItemListTile(
      title: row.title,
      price: row.price,
      imageUrls: row.imageUrls,
      publishedAt: row.publishedAt,
      onTap: onTap,
    );
  }

  static const double _thumbSize = 88;

  @override
  Widget build(BuildContext context) {
    final firstUrl = imageUrls.isNotEmpty ? imageUrls.first : null;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: SizedBox(
                width: _thumbSize,
                height: _thumbSize,
                child: firstUrl == null
                    ? ColoredBox(
                        color: AppColor.paragraph.withOpacity(0.12),
                        child: Icon(
                          Icons.image_outlined,
                          size: 32,
                          color: AppColor.paragraph.withOpacity(0.35),
                        ),
                      )
                    : Image(
                        image: appNetworkImage(firstUrl),
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => ColoredBox(
                          color: AppColor.paragraph.withOpacity(0.1),
                          child: const Icon(Icons.broken_image_outlined, size: 24),
                        ),
                      ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: _thumbSize,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        height: 1.25,
                        color: AppColor.title,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(child: _ListPrice(price: price)),
                        const SizedBox(width: 8),
                        Text(
                          timeAgoDisplay(publishedAt),
                          style: TextStyle(
                            fontSize: 10,
                            color: AppColor.paragraph.withOpacity(0.9),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ListPrice extends StatelessWidget {
  const _ListPrice({required this.price});

  final num price;

  @override
  Widget build(BuildContext context) {
    final formatted = '${getCurrencySymbol()}${currency.format(price)}';
    final parts = formatted.split('.');
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          parts[0],
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: AppColor.secondary,
          ),
        ),
        if (parts.length > 1)
          Text(
            '.${parts[1]}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColor.secondary,
              height: 1.4,
            ),
          ),
      ],
    );
  }
}
