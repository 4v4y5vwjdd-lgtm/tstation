import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:share_plus/share_plus.dart';

import '../../../config/definition.dart';
import '../../../enums/applicant_type.dart';
import '../../../enums/mystery_order_status.dart';
import '../../../enums/service_type.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/mystery_order.dart';
import '../../../models/partner.dart';
import '../../../models/tag.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/common.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../../../utils/share_util.dart';
import '../../../utils/toast.dart';
import '../../../widgets/custom_deal_button.dart';
import '../../../widgets/small_icon_text_button.dart';
import '../../authentication/authentication_screen.dart';
import '../../order/apis/mystery_favorites_api.dart';
import '../../order/apis/mystery_order_api.dart';
import '../deal_record/do_mystery_screen.dart';
import '../deal_record/partner_details_screen.dart';
import '../deal_record/post_mystery_screen.dart';
import 'mystery_finish_screen.dart';
import 'mystery_not_complete_screen.dart';
GetIt _getIt = GetIt.instance;
class MysteryOrderDetailScreen extends StatefulWidget {
  final MysteryOrder order;
  final MysteryDeal deal;
  final bool isPublisher; // true = 当前用户是发布者 → 显示申请人信息
  final bool? isFavorite;
  final List<Widget>? actions;
  const MysteryOrderDetailScreen({
    super.key,
    required this.order,
    required this.isPublisher,
    this.isFavorite,
    required this.deal,
    this.actions,
  });
  @override
  State<StatefulWidget> createState() => _MysteryOrderDetailScreenState();
}

class _MysteryOrderDetailScreenState extends State<MysteryOrderDetailScreen>{
  final User _user = _getIt.get<User>();
  late final bool _isFavorite;
  @override
  void initState() {
    _isFavorite = widget.isFavorite ?? false;
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    // 获取图片列表 (优先用原图，没有则用缩略图)
    final List<String> images = widget.deal.imageUrls.isNotEmpty
        ? widget.deal.imageUrls.map((e) => e.toString()).toList()
        : widget.deal.thumbUrls.isNotEmpty
        ? widget.deal.thumbUrls.map((e) => e.toString()).toList()
        : [];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Image.asset(
          dotenv.env['APP_ICON'] ?? 'assets/images/icon_108x108.png',
          width: 35,
          height: 35,
          errorBuilder: (context, error, stackTrace) => Image.asset(
            'assets/images/icon_108x108.png',
            width: 35,
            height: 35,
          ),
        ),
        centerTitle: true,
      ),
      body: Stack(
        children: [
          ScrollConfiguration(
            behavior: DisableScrollGlow(),
            child: SizedBox(
              height: MediaQuery.of(context).size.height,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // 1. 顶部图片区域
                    if (images.isNotEmpty) ...[
                      SizedBox(
                        height: 230,
                        width: MediaQuery.of(context).size.width,
                        child: Stack(
                          alignment: Alignment.bottomLeft,
                          children: [
                            Positioned.fill(
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    PageRouteBuilder(
                                      opaque: false,
                                      barrierColor: Colors.black.withOpacity(0.7),
                                      pageBuilder: (context, animation, secondaryAnimation) => Stack(
                                        children: [
                                          PhotoViewGallery.builder(
                                            backgroundDecoration: const BoxDecoration(color: Colors.transparent),
                                            itemCount: images.length,
                                            scrollPhysics: const BouncingScrollPhysics(),
                                            builder: (context, index) => PhotoViewGalleryPageOptions.customChild(
                                              minScale: 0.7,
                                              maxScale: 3.5,
                                              child: Center(
                                                child: appImage(images[index]),
                                              ),
                                            ),
                                            loadingBuilder: (context, event) => const Center(
                                              child: CircularProgressIndicator(),
                                            ),
                                          ),
                                          Positioned(
                                            top: 20,
                                            right: 10,
                                            child: TextButton(
                                              onPressed: () => Navigator.of(context).pop(),
                                              child: const Icon(Icons.close, color: Colors.white),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                  );
                                },
                                child: CachedNetworkImage(
                                  imageUrl: images[0],
                                  httpHeaders: getImageHeaders(),
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                  errorWidget: (context, url, error) => const Center(child: Icon(Icons.error)),
                                ),
                              ),
                            ),
                            Container(
                              decoration: BoxDecoration(
                                color: AppColor.primary.withOpacity(0.8),
                                borderRadius: const BorderRadius.only(
                                  topRight: Radius.circular(5),
                                ),
                              ),
                              padding: const EdgeInsets.all(8),
                              child: Text(
                                widget.deal.title,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 20,
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        height: 5,
                        color: AppColor.secondary,
                      ),
                    ] else ...[
                      // 无图时的标题展示
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 25, 10, 15),
                        child: Text(
                          widget.deal.title,
                          style: TextStyle(
                            color: AppColor.primary,
                            fontSize: 24,
                          ),
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.only(bottom: 20),
                        height: 5,
                        color: AppColor.secondary,
                      ),
                    ],

                    // 2. 价格与时间
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                L10n.of(context)!.price, // "赏金"
                                style: TextStyle(
                                  color: AppColor.title,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                formatPrice2(
                                  price: widget.order.price,
                                ),
                                style: TextStyle(
                                  fontSize: 24,
                                  color: AppColor.secondary,
                                  fontWeight: FontWeight.w600,
                                  height: 1,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              Text(
                                timeAgoDisplay(widget.deal.updateTime),
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),


                    // 4. 核心参数 (人数/时长)
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          _buildInfoRow(
                            icon: Icons.group,
                            label: L10n.of(context)!.maxPeople,
                            value: L10n.of(context)!.personUnit(widget.order.applicantCount),
                            highlight: true,
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1),
                          ),
                          _buildInfoRow(
                            icon: Icons.access_time_filled,
                            label: L10n.of(context)!.purchaseDuration,
                            value: L10n.of(context)!.hourUnit(widget.order.applicantTime),
                          ),
                          // _buildInfoRow(
                          //   icon: Icons.account_circle,
                          //   label: '申请类型',
                          //   value: ApplicantType.fromId(widget.order.applicantType).getLocalizedLabel(context),
                          // ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1),
                          ),
                          _buildInfoRow(
                              icon: Icons.account_circle,
                              label: L10n.of(context)!.executionForm,
                              value: ServiceType.fromId( widget.order.serviceType).getLocalizedLabel(context)
                          ),
                        ],
                      ),
                    ),

                    if (widget.deal.tags != null && widget.deal.tags!.isNotEmpty)...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Flexible(
                              child: Wrap(
                                runSpacing: 0,
                                spacing: 8,
                                children: List.generate(
                                  widget.deal.tags?.length ?? 0,
                                      (index) {
                                    Tag tag = widget.deal.tags![index];
                                    return GestureDetector(
                                      onTap: () {
                                        /*Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) => SearchResultScreen(
                                                onFilter: () {
                                                  Navigator.of(context).pushAndRemoveUntil(
                                                    MaterialPageRoute(
                                                      builder: (context) => DealAppLayout(
                                                        index: 1,
                                                        tags: [tag],
                                                      ),
                                                    ),
                                                        (route) => false,
                                                  );
                                                },
                                                query: SearchQuery(
                                                  tags: [tag],
                                                  radius: 0,
                                                  sortingOptions: Map.fromIterable(
                                                    SortingOption.values,
                                                    value: (e) => SortingOrder.none,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );*/
                                      },
                                      child: Text(
                                        '#${tag.text}',
                                        style: TextStyle(
                                          color: AppColor.secondary,
                                          fontSize: 15,
                                        ),
                                        strutStyle: const StrutStyle(
                                          height: 1.5,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10,)
                    ],

                    // 5. 详细内容
                    _buildFullContentSection(widget.order),

                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),

          // 底部固定操作栏
          Positioned(
            bottom: 0,
            child: SafeArea(child: Container(
              width: MediaQuery.of(context).size.width,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(
                  width: 0.5,
                  color: AppColor.paragraph.withOpacity(0.6),
                ),
                color: Colors.white,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Builder(
                      builder: (context) {
                        final l10n = L10n.of(context)!;
                        final order = widget.order;
                        Partner? target;
                        String label;
                        if (_user.id == order.applicantId) {
                          target = order.owner ?? widget.deal.owner;
                          label = l10n.sellerInformationShort;
                        } else if ((order.owner ?? widget.deal.owner) != null &&
                            _user.id ==
                                (order.owner ?? widget.deal.owner)!.id) {
                          target = order.applicant;
                          label = l10n.buyerInformationShort;
                        } else {
                          target = widget.isPublisher
                              ? order.applicant
                              : (order.owner ?? widget.deal.owner);
                          label = target != null &&
                              target.id == order.applicantId
                              ? l10n.buyerInformationShort
                              : l10n.sellerInformationShort;
                        }
                        return OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 10),
                            foregroundColor: AppColor.primary,
                            side: BorderSide(
                              color:
                              AppColor.primary.withValues(alpha: 0.45),
                            ),
                          ),
                          onPressed: target == null
                              ? null
                              : () => _openPartnerProfile(
                            target!,
                            target.id == _user.id,
                          ),
                          child: Text(
                            label,
                            style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (widget.order.orderStatus ==
                      MysteryOrderStatus.pending.id) ...[
                    Expanded(
                      child: CustomDealButton(
                        text: L10n.of(context)!.proposeCancelDeal,
                        onPressed: () {},
                        color: const Color(0xff555555),
                        isOutlined: false,
                        fontSize: 14,
                        height: 48,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  /*SmallIconTextButton(
                    onTap: () => ShareUtil.shareService(context, deal: widget.deal),
                    text: L10n.of(context)!.share,
                    child: Icon(
                      Icons.share,
                      color: AppColor.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10),
                  if (widget.isFavorite != null) ...[
                    SmallIconTextButton(
                      onTap: () async {
                        if (_user.isLoggedIn) {
                          if (_isFavorite) {
                            await MysteryFavoritesApi.removeFavorites(mysteryId: widget.deal.id);
                          } else {
                            await MysteryFavoritesApi.favorites(mysteryId: widget.deal.id);
                          }
                          setState(() {
                            _isFavorite = !_isFavorite;
                          });
                        } else {
                          Navigator.of(context).push(
                            MaterialPageRoute(builder: (context) => const AuthenticationScreen()),
                          );
                        }
                      },
                      text: _isFavorite
                          ? L10n.of(context)!.favorited
                          : L10n.of(context)!.favorite,
                      child: Icon(
                        _isFavorite ? Icons.bookmark : Icons.bookmark_add_outlined,
                        color: AppColor.primary,
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                  ],*/

                  // --- 右侧：可扩展的操作按钮组（平均分配剩余空间）---
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {

                        final actionWidgets = widget.actions ?? [];
                        final buttonCount = actionWidgets.length;

                        if (buttonCount == 0) return const SizedBox();



                        const spacing = 8.0;
                        final totalSpacing = spacing * (buttonCount - 1);
                        final availableWidth = constraints.maxWidth - totalSpacing;
                        final buttonWidth = availableWidth / buttonCount;

                        return Row(
                          children: List.generate(buttonCount, (index) {
                            final button = actionWidgets[index];
                            return SizedBox(
                              width: buttonWidth,
                              child: button,
                            );
                          }).separatedBy(() => const SizedBox(width: spacing)),
                        );
                      },
                    ),
                  ),
                ],
              ),
            )),
          ),
        ],
      ),
    );
  }

  void _openPartnerProfile(Partner partner, bool isSelf) {
    if (!_user.isLoggedIn) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (context) => const AuthenticationScreen()),
      );
      return;
    }
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PartnerDetailsScreen(
          partner: partner,
          isUser: isSelf,
        ),
      ),
    );
  }

  Widget _buildFullContentSection(MysteryOrder order) {
    final hasContent = (order.applicantContent?.isNotEmpty ?? false);
    final hasRequire = (order.applicantRequire?.isNotEmpty ?? false);

    if (!hasContent && !hasRequire) {
      return const SizedBox.shrink();
    }

    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child:  Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- 申请内容部分 ---
            if (hasContent) ...[
              Text(
                L10n.of(context)!.executionContent,
                style:  TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColor.primary
                ),
              ),
              const SizedBox(height: 8),
              Text(
                order.applicantContent!,
                style:  TextStyle(
                  fontSize: 14,
                  height: 1.6,
                  color: AppColor.primary,
                ),
              ),
              if (hasRequire) const Padding(
                padding: EdgeInsets.symmetric(vertical: 12),
              ),
            ],

            // --- 特殊要求部分 ---
            if (hasRequire) ...[
              Text(
                L10n.of(context)!.require, // "要求"
                style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppColor.error
                ),
              ),
              const SizedBox(height: 8),
              Text(
                order.applicantRequire!,
                style: TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: AppColor.error.withValues(alpha: 0.9)
                ),
              ),
            ],
          ],
        )
    );
  }
  Widget _buildInfoRow({
    required IconData icon,
    required String label,
    required String value,
    bool highlight = false,
  }) {
    return Row(
      children: [
        Icon(icon, size: 20, color: AppColor.paragraph),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(fontSize: 14, color: AppColor.paragraph),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: highlight ? Colors.black87 : AppColor.paragraph,
          ),
        ),
      ],
    );
  }
}
extension ListSeparated on List<Widget> {
  List<Widget> separatedBy(Widget Function() separator) {
    if (isEmpty) return [];
    final result = <Widget>[];
    for (var i = 0; i < length; i++) {
      if (i > 0) result.add(separator());
      result.add(this[i]);
    }
    return result;
  }
}