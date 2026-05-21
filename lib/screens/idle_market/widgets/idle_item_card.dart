import 'package:flutter/material.dart';

import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../idle_market_preview_data.dart';

const double kIdleMarketGridHorizontalPadding = 8;
const double kIdleItemCardHorizontalPadding = 10;

/// 闲置物品列表卡片。
class IdleItemCard extends StatelessWidget {
  const IdleItemCard({
    super.key,
    required this.title,
    required this.price,
    required this.imageUrls,
    required this.publishedAt,
    this.regionLabel,
    this.onTap,
  });

  final String title;
  final num price;
  final List<String> imageUrls;
  final DateTime publishedAt;
  final String? regionLabel;
  final VoidCallback? onTap;

  factory IdleItemCard.fromPreview(IdleMarketPreviewRow row, {VoidCallback? onTap}) {
    return IdleItemCard(
      title: row.title,
      price: row.price,
      imageUrls: row.imageUrls,
      publishedAt: row.publishedAt,
      regionLabel: row.regionLabel,
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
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
                    _IdleItemMeta(
                      publishedAt: publishedAt,
                      regionLabel: regionLabel,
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

/// 时间、地区：右对齐，两行右边缘对齐。
class _IdleItemMeta extends StatelessWidget {
  const _IdleItemMeta({
    required this.publishedAt,
    this.regionLabel,
  });

  final DateTime publishedAt;
  final String? regionLabel;

  static const TextStyle _timeStyle = TextStyle(
    fontSize: 10,
    height: 1.2,
  );

  static final TextStyle _regionStyle = TextStyle(
    fontSize: 10,
    height: 1.2,
    color: AppColor.primary,
  );

  @override
  Widget build(BuildContext context) {
    final timeStyle = _timeStyle.copyWith(
      color: AppColor.paragraph.withOpacity(0.9),
    );
    final lines = <Widget>[
      Text(
        timeAgoDisplay(publishedAt),
        style: timeStyle,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.right,
      ),
    ];
    if (regionLabel != null && regionLabel!.isNotEmpty) {
      lines.add(
        Text(
          regionLabel!,
          style: _regionStyle,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
        ),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      mainAxisSize: MainAxisSize.min,
      children: lines,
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
