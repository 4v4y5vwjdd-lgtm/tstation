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
import '../../../l10n/l10n.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/mystery_order.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/small_icon_text_button.dart';
import '../../authentication/authentication_screen.dart';
import '../../order/apis/mystery_favorites_api.dart';
import '../../order/apis/mystery_order_api.dart';
import '../deal_record/application_selection/mystery_accept_screen.dart';
import '../deal_record/do_mystery_screen.dart';
import '../deal_record/partner_details_screen.dart';
import '../deal_record/post_mystery_screen.dart';
import 'mystery_not_complete_screen.dart';
GetIt _getIt = GetIt.instance;
class MysteryOrderDetailScreen extends StatefulWidget {
  final MysteryOrder order;
  final MysteryDeal deal;
  final bool isPublisher; // true = 当前用户是发布者 → 显示申请人信息
  final bool? isFavorite;
  const MysteryOrderDetailScreen({
    super.key,
    required this.order,
    required this.isPublisher,
    this.isFavorite,
    required this.deal,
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
          dotenv.env['APP_ICON']!,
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
                                                child: Image.network(images[index]),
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
                                '盲盒時薪', // "赏金"
                                style: TextStyle(
                                  color: AppColor.title,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                priceFormat(
                                  context: context,
                                  price: widget.order.price,
                                  locale: AppLocalization.currentLocale!,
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
                            label: L10n.of(context)!.participants,
                            value: '${widget.order.applicantCount} 人',
                            highlight: true,
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1),
                          ),
                          _buildInfoRow(
                            icon: Icons.access_time_filled,
                            label: '服务时长',
                            value: '${widget.order.applicantTime}小时',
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
                            icon: Icons.person,
                            label: widget.isPublisher
                                ? L10n.of(context)!.doer
                                : L10n.of(context)!.dealer,
                            value: !widget.isPublisher
                                ? widget.deal.owner?.username ?? ''
                                : widget.order.applicant!.username,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 5. 详细内容
                    _buildFullContentSection(widget.order),

                    // 底部留白，给 FloatingActionButton 腾位置
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),

          // 底部固定操作栏
          Positioned(
            bottom: 0,
            child: Container(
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
                  // --- 左侧固定小按钮组 ---
                  SmallIconTextButton(
                    onTap: () {
                      if (_user.isLoggedIn) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => PartnerDetailsScreen(
                              partner: !widget.isPublisher
                                  ? widget.deal.owner!
                                  : widget.order.applicant!,
                              isUser: widget.deal.owner?.id == _user.id,
                            ),
                          ),
                        );
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const AuthenticationScreen()),
                        );
                      }
                    },
                    text: !widget.isPublisher
                        ? L10n.of(context)!.dealer2
                        : L10n.of(context)!.doer2,
                    child: Icon(
                      Icons.person_outline,
                      color: AppColor.primary,
                    ),
                  ),
                  const SizedBox(width: 10),
                  /*SmallIconTextButton(
                    onTap: () async {
                      await Share.shareUri(
                        Uri(
                          scheme: 'https',
                          host: AppConnectivity.shareUrl,
                          path: 'mysteryDeal/${widget.deal.id}',
                        ),
                      );
                    },
                    text: L10n.of(context)!.share,
                    child: Icon(
                      Icons.share,
                      color: AppColor.primary,
                      size: 20,
                    ),
                  ),*/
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
                  ],

                  // --- 右侧：可扩展的操作按钮组（平均分配剩余空间）---
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final status = MysteryOrderStatus.fromId(widget.order.orderStatus!);
                        final buttonCount = _buildActions(status).length;
                        if (buttonCount == 0) return const SizedBox();


                        const spacing = 8.0;
                        final totalSpacing = spacing * (buttonCount - 1);
                        final availableWidth = constraints.maxWidth - totalSpacing;
                        final buttonWidth = availableWidth / buttonCount;

                        return Row(
                          children: List.generate(buttonCount, (index) {
                            final button = _buildActions(status)[index];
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
            ),
          ),
        ],
      ),
    );
  }

  // --- 完整内容区域（申请说明 + 特殊要求）---
  Widget _buildFullContentSection(MysteryOrder order) {
    final hasContent = (order.applicantContent?.isNotEmpty ?? false);
    final hasRequire = (order.applicantRequire?.isNotEmpty ?? false);

    if (!hasContent && !hasRequire) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '任务内容',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: AppColor.title),
        ),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFFF9F9F9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: Colors.grey.shade200),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (hasContent) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.description_outlined, size: 16, color: Colors.grey),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        order.applicantContent!,
                        style: const TextStyle(fontSize: 14, height: 1.5),
                      ),
                    ),
                  ],
                ),
                if (hasRequire) const SizedBox(height: 12),
              ],
              if (hasRequire) ...[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.warning_amber_rounded, size: 16, color: AppColor.warning),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '特殊要求: ${order.applicantRequire}',
                        style: TextStyle(fontSize: 14, color: AppColor.warning, height: 1.5),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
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
        Icon(icon, size: 20, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: highlight ? Colors.black87 : Colors.grey[800],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildActions(MysteryOrderStatus status){
    if(status == MysteryOrderStatus.applying){
      return [];
    }
    else if(status == MysteryOrderStatus.executing){
      if(widget.isPublisher){
        return [
          _buildButton('确认完成', () async{
            context.loaderOverlay.show();
            try{
              final newOrder = await MysteryOrderApi.finished(orderId: widget.order.id);
              if(newOrder != null && mounted){
                Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (context)=> const PostMysteryScreen(tabIndex: 2))
                );
              }
            }finally {
              if (mounted) context.loaderOverlay.hide();
            }
          })
        ];
      }
      else{
        return [];
      }
    }
    else if(status == MysteryOrderStatus.settlement){
      if(widget.isPublisher) {
        return [];
      } else{
        return [
          _buildButton('爭議', (){
            Navigator.of(context).push(
                MaterialPageRoute(
                builder: (context) => MysteryNotCompleteScreen(
                    order: widget.order, deal: widget.deal)));
          }),
          _buildButton('結算', (){
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) =>  MysteryAcceptScreen(order: widget.order, partner: widget.order.owner!),
              ),
            );
          })

        ];
      }
    }
    else if(status == MysteryOrderStatus.applying){
      if(!widget.isPublisher){
        return [
          _buildButton('取消申請', () async{
            try{
              context.loaderOverlay.show();
              await MysteryOrderApi.cancelApply(orderId: widget.order.id);
              if(mounted){
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder:
                  (context) => const DoMysteryScreen(tabIndex: 0,))
                );
              }
            }catch(e){
              AppToast.alert('取消申請失敗');
            }finally{
              if(mounted)context.loaderOverlay.hide();
            }
          })
        ];
      }else{
        return [];
      }
    }
    else{
      return [];
    }
  }
  Widget _buildButton(String text, VoidCallback onPressed){
    return FloatingActionButton.extended(
      heroTag: null,
      elevation: 0,
      highlightElevation: 0,
      backgroundColor: Colors.black,
      foregroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      label: Text(text),
      onPressed: onPressed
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