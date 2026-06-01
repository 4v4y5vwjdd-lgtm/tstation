import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../../../utils/product_repository.dart';
import '../../../widgets/colored_corner.dart';

const double kIdleMarketGridHorizontalPadding = 8;
const double kIdleItemCardHorizontalPadding = 10;

/// 闲置物品列表卡片（独立于时间交易 [DealGrid]）。
class IdleItemCard extends StatelessWidget {
  const IdleItemCard({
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

  factory IdleItemCard.fromItem(IdleMarketItem row, {VoidCallback? onTap}) {
    return IdleItemCard(
      title: row.title,
      price: row.price,
      imageUrls: row.imageUrls,
      publishedAt: row.publishedAt,
      onTap: onTap,
    );
  }
  bool get isFree => price ==0;
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ColoredCorner(
        // Minimize size to make it appears that it is not rendered
        size: isFree ? 45 : 0,
        content: Text.rich(
          TextSpan(
            text: isFree ? L10n.of(context)!.forFree : '',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        color: AppColor.secondary,
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.all(4),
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
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(8)),
                child: _IdleItemImageStrip(urls: imageUrls),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  kIdleItemCardHorizontalPadding,
                  8,
                  kIdleItemCardHorizontalPadding,
                  4,
                ),
                child: Text(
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
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  kIdleItemCardHorizontalPadding,
                  0,
                  kIdleItemCardHorizontalPadding,
                  10,
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomLeft,
                          child: _IdleItemPrice(price: price),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        timeAgoDisplay(publishedAt),
                        style: TextStyle(
                          fontSize: 10,
                          height: 1.2,
                          color: AppColor.paragraph.withOpacity(0.9),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _IdleItemPrice extends StatelessWidget {
  const _IdleItemPrice({required this.price});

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

class _IdleItemImageStrip extends StatelessWidget {
  const _IdleItemImageStrip({required this.urls});

  final List<String> urls;

  @override
  Widget build(BuildContext context) {
    final firstUrl = urls.isNotEmpty ? urls.first : null;
    if (firstUrl == null) {
      return AspectRatio(
        aspectRatio: 1,
        child: ColoredBox(
          color: AppColor.paragraph.withOpacity(0.12),
          child: Icon(
            Icons.image_outlined,
            size: 40,
            color: AppColor.paragraph.withOpacity(0.35),
          ),
        ),
      );
    }
    return AspectRatio(
      aspectRatio: 1,
      child: _IdleItemImage(url: firstUrl),
    );
  }
}

class _IdleItemImage extends StatelessWidget {
  const _IdleItemImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Image(
      image: appNetworkImage(url),
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => ColoredBox(
        color: AppColor.paragraph.withOpacity(0.1),
        child: const Icon(Icons.broken_image_outlined, size: 28),
      ),
    );
  }
}
