import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../l10n/l10n.dart';
import '../../models/idle/product_model.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../styles/material_icon_assets.dart';
import '../../utils/common.dart';
import '../../utils/misc.dart';
import '../../utils/package.dart';
import '../../utils/share_util.dart';
import '../../utils/product_repository.dart';
import '../idle_goods_screen/auth/idle_goods_auth_screen.dart';
import '../idle_goods_screen/partner/partner_detail_screen.dart';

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
  ProductModel? _detail;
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
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: l10n.share,
            iconSize: 22,
            onPressed: () async{
              //  分享物品
              await ShareUtil.shareProduct(context, product: _detail!);
            },
          ),
          IconButton(onPressed: (){
            //  卖家详情
            final user = GetIt.I.get<User>();
            if(user.isLoggedIn){
              pushScreen(context, PartnerDetailScreen(partnerId: _detail!.userId));
            }else{
              pushScreen(context, IdleGoodsAuthScreen());
            }
          }, icon: Image.asset(
            MaterialIconAssets.viewMysteryActionPerson,
            color: AppColor.primary,
            colorBlendMode: BlendMode.srcIn,
          ), iconSize: 22,
            tooltip: l10n.doer,)
        ],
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
      ProductModel detail,
      L10n l10n,
      ) {
    final user = GetIt.I.get<User>();
    final bottomGap = widget.ownerActionBar != null
        ? 16.0
        : MediaQuery.paddingOf(context).bottom + 16;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _DetailImageGallery(
          previewUrls: detail.images.map((e) => e.displayUrl).toList(),
          fullUrls: detail.images.map((e) => e.url).toList(),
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
                      child: detail.isFree ? Text(L10n.of(context)!.forFree, style: TextStyle(color: AppColor.secondary, fontSize: 22),) : _DetailPrice(price: detail.price),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    timeAgoDisplay(detail.publishedAt ?? detail.createdAt),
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
          title: l10n.condition,
          child: Text(
            detail.conditionTitle.trim().isEmpty
                ? l10n.condition
                : detail.conditionTitle,
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: detail.conditionTitle.trim().isEmpty
                  ? AppColor.paragraph
                  : AppColor.title,
            ),
          ),
        ),
        const Divider(height: 1),
        if(detail.deliveryMethod.isNotEmpty)
          _SectionBlock(
            title: l10n.deliveryMethod2,
            child: Text(
              detail.deliveryMethod.trim().isEmpty
                  ? l10n.deliveryMethod2
                  : detail.deliveryMethod,
              style: TextStyle(
                fontSize: 15,
                height: 1.5,
                color: detail.deliveryMethod.trim().isEmpty
                    ? AppColor.paragraph
                    : AppColor.title,
              ),
            ),
          ),
        const Divider(height: 1),
        _SectionBlock(
          title: l10n.idleMarketContact,
          trailing: _SellerKycLabel(isVerified: detail.sellerKycVerified),
          child: user.isLoggedIn ? SelectableText(
            detail.contact,
            style: TextStyle(
              fontSize: 15,
              height: 1.5,
              color: detail.contact.trim().isEmpty
                  ? AppColor.paragraph
                  : AppColor.title,
            ),
          ) : TextButton(onPressed: (){
            pushScreen(context, IdleGoodsAuthScreen());
          }, child: Row(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                l10n.loginToView,
                style: TextStyle(
                  fontSize: 15,
                  height: 1.5,
                  color: AppColor.title,
                ),
              ),
              const SizedBox(width: 4),
              Icon(
                Icons.arrow_forward_ios,
                size: 16,
                color: AppColor.paragraph,
              ),
            ],
          )),
        ),
        SizedBox(height: bottomGap),
      ],
    );
  }
}

class _DetailImageGallery extends StatefulWidget {
  const _DetailImageGallery({
    required this.previewUrls,
    required this.fullUrls,
    required this.index,
    required this.onPageChanged,
  });

  final List<String> previewUrls;
  final List<String> fullUrls;
  final int index;
  final ValueChanged<int> onPageChanged;

  @override
  State<_DetailImageGallery> createState() => _DetailImageGalleryState();
}

class _DetailImageGalleryState extends State<_DetailImageGallery> {
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: widget.index);
  }

  @override
  void didUpdateWidget(_DetailImageGallery oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.index != widget.index) {
      _pageController.jumpToPage(widget.index);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _openFullscreenPreview(int initialIndex) {
    Navigator.of(context).push(
      PageRouteBuilder(
        opaque: false,
        barrierColor: Colors.black,
        pageBuilder: (context, animation, secondaryAnimation) {
          return _FullscreenImagePager(
            urls: widget.fullUrls,
            initialIndex: initialIndex,
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (widget.previewUrls.isEmpty) {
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
        GestureDetector(
          onTap: () => _openFullscreenPreview(widget.index),
          child: SizedBox(
            width: width,
            height: width,
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.previewUrls.length,
              onPageChanged: (i) {
                widget.onPageChanged(i);
              },
              itemBuilder: (context, i) {
                return Hero(
                  tag: 'image_$i',
                  child: appImage(
                    widget.previewUrls[i],
                    fit: BoxFit.cover,
                  ),
                );
              },
            ),
          ),
        ),
        if (widget.previewUrls.length > 1)
          Padding(
            padding: const EdgeInsets.only(top: 10, bottom: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(widget.previewUrls.length, (i) {
                final active = i == widget.index;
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

class _FullscreenImagePager extends StatefulWidget {
  const _FullscreenImagePager({
    required this.urls,
    required this.initialIndex,
  });

  final List<String> urls;
  final int initialIndex;

  @override
  State<_FullscreenImagePager> createState() => _FullscreenImagePagerState();
}

class _FullscreenImagePagerState extends State<_FullscreenImagePager> {
  late PageController _pageController;
  late int _currentIndex;

  @override
  void initState() {
    super.initState();
    _currentIndex = widget.initialIndex;
    _pageController = PageController(initialPage: widget.initialIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Padding(padding: const EdgeInsets.only(top: 100, bottom: 40, left: 24, right: 24),
            child: GestureDetector(
              onTap: () => Navigator.of(context).pop(),
              behavior: HitTestBehavior.opaque,
              child: PageView.builder(
                controller: _pageController,
                itemCount: widget.urls.length,
                onPageChanged: (index) {
                  setState(() {
                    _currentIndex = index;
                  });
                },
                itemBuilder: (context, index) {
                  return InteractiveViewer(
                    minScale: 0.8,
                    maxScale: 4.0,
                    child: Center(
                      child: Hero(
                        tag: 'image_$index',
                        child: Image.network(
                          widget.urls[index],
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),),
          Positioned(
            top: MediaQuery.paddingOf(context).top + 16,
            right: 16,
            child: Row(
              children: [
                if (widget.urls.length > 1)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    margin: const EdgeInsets.only(right: 8),
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${_currentIndex + 1}/${widget.urls.length}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.close,
                    color: Colors.white,
                    size: 28,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.black26,
                    shape: const CircleBorder(),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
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
    this.trailing,
  });

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColor.title,
                ),
              ),
              if (trailing != null) ...[
                const SizedBox(width: 8),
                trailing!,
              ],
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _SellerKycLabel extends StatelessWidget {
  const _SellerKycLabel({required this.isVerified});

  final bool isVerified;

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;
    final color = isVerified ? AppColor.success : AppColor.secondary;
    final label = isVerified
        ? l10n.idleMarketSellerVerified
        : l10n.idleMarketSellerUnverified;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          color: color,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}
