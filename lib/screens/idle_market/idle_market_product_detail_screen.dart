import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../styles/color.dart';
import '../../utils/misc.dart';
import '../../utils/package.dart';
import '../../widgets/composes/zoomable_preview_image.dart';
import '../../utils/product_repository.dart';

/// 闲置物品详情。
class IdleMarketProductDetailScreen extends StatefulWidget {
  const IdleMarketProductDetailScreen({
    super.key,
    required this.productId,
    this.ownerActionBar,
  });

  final int productId;

  /// 从「我的」进入时传入底部操作栏；公开浏览不传。
  final Widget? ownerActionBar;

  @override
  State<IdleMarketProductDetailScreen> createState() =>
      _IdleMarketProductDetailScreenState();
}

class _IdleMarketProductDetailScreenState
    extends State<IdleMarketProductDetailScreen> {
  IdleMarketProductDetail? _detail;
  bool _loading = true;
  int _imageIndex = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final detail = await ProductRepository.fetchDetail(widget.productId);
    if (!mounted) return;
    setState(() {
      _detail = detail;
      _loading = false;
      _imageIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        foregroundColor: AppColor.title,
        title: Text(
          l10n.idleMarketItemDetail,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: AppColor.title,
          ),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _detail == null
          ? Center(
        child: Text(
          l10n.idleMarketSearchEmpty,
          style: TextStyle(color: AppColor.paragraph),
        ),
      )
          : SingleChildScrollView(
        child: _buildContent(context, _detail!, l10n),
      ),
      bottomNavigationBar: widget.ownerActionBar,
    );
  }

  Widget _buildContent(
      BuildContext context,
      IdleMarketProductDetail detail,
      L10n l10n,
      ) {
    final bottomGap = widget.ownerActionBar != null
        ? 16.0
        : MediaQuery.paddingOf(context).bottom + 16;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DetailImageGallery(
          urls: detail.imageUrls,
          index: _imageIndex,
          onPageChanged: (i) => setState(() => _imageIndex = i),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                detail.title,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  height: 1.35,
                  color: AppColor.title,
                ),
              ),
              const SizedBox(height: 10),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Align(
                      alignment: Alignment.bottomLeft,
                      child: _DetailPrice(price: detail.price),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    timeAgoDisplay(detail.publishedAt),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColor.paragraph,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        _SectionBlock(
          title: l10n.idleMarketDescription,
          child: Text(
            detail.description.trim().isEmpty
                ? l10n.idleMarketNoDescription
                : detail.description,
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: detail.description.trim().isEmpty
                  ? AppColor.paragraph
                  : AppColor.title,
            ),
          ),
        ),
        const Divider(height: 1),
        _SectionBlock(
          title: l10n.idleMarketContact,
          child: SelectableText(
            detail.contact.trim().isEmpty
                ? l10n.idleMarketNoContact
                : detail.contact,
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: detail.contact.trim().isEmpty
                  ? AppColor.paragraph
                  : AppColor.title,
            ),
          ),
        ),
        SizedBox(height: bottomGap),
      ],
    );
  }
}

class _DetailImageGallery extends StatelessWidget {
  const _DetailImageGallery({
    required this.urls,
    required this.index,
    required this.onPageChanged,
  });

  final List<String> urls;
  final int index;
  final ValueChanged<int> onPageChanged;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (urls.isEmpty) {
      return SizedBox(
        width: width,
        height: width,
        child: ColoredBox(
          color: AppColor.paragraph.withValues(alpha: 0.12),
          child: Icon(
            Icons.image_outlined,
            size: 56,
            color: AppColor.paragraph.withValues(alpha: 0.35),
          ),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          width: width,
          height: width,
          child: PageView.builder(
            itemCount: urls.length,
            onPageChanged: onPageChanged,
            itemBuilder: (context, i) {
              return ZoomablePreviewImage(
                imageUrl: urls[i],
                protectScreenOnPreview: false,
                width: width,
                height: width,
                borderRadius: 0,
                needZoom: false,
              );
            },
          ),
        ),
        if (urls.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(urls.length, (i) {
                final active = i == index;
                return Container(
                  width: active ? 8 : 6,
                  height: active ? 8 : 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: active
                        ? AppColor.primary
                        : AppColor.paragraph.withValues(alpha: 0.3),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }
}

class _DetailPrice extends StatelessWidget {
  const _DetailPrice({required this.price});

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
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppColor.secondary,
          ),
        ),
        if (parts.length > 1)
          Text(
            '.${parts[1]}',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColor.secondary,
              height: 1.4,
            ),
          ),
      ],
    );
  }
}

class _SectionBlock extends StatelessWidget {
  const _SectionBlock({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColor.title,
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}
