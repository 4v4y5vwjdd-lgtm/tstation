import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:share_plus/share_plus.dart';

import '../../config/definition.dart';
import '../../enums/supported_locale.dart';
import '../../l10n/l10n.dart';
import '../../models/mystery_deal.dart';
import '../../models/user.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../screens/user_profile/deal_record/partner_details_screen.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/misc.dart';
import '../../utils/package.dart';
import '../../utils/toast.dart';
import '../small_icon_text_button.dart';
import 'apply_mystery_screen.dart';

GetIt _getIt = GetIt.instance;

class ViewMysteryScreen extends StatefulWidget {
  final MysteryDeal order;

  const ViewMysteryScreen({super.key, required this.order});

  @override
  State<ViewMysteryScreen> createState() => _ViewMysteryScreenState();
}

class _ViewMysteryScreenState extends State<ViewMysteryScreen> {
  final User _user = _getIt.get<User>();
  bool isFavorite = false;
  late final int numberOfImg;

  @override
  void initState() {
    super.initState();
    numberOfImg = widget.order.imageUrls.length;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // 检查是否收藏
      if (_user.isLoggedIn) {
        // 注意：这里需要确保 fetchFavorites 支持 MysteryDeal 或者你有专门的 API
        // 暂时复用 User.fetchFavorites 如果后端通用的话
        // 如果不通用，你可能需要 MysteryApi.checkFavorite(...)
        List<Map<String, dynamic>> favorites = (await User.fetchFavorites(context));
        for (var favorite in favorites) {
          if (favorite['id'] == widget.order.id) {
            isFavorite = true;
            break;
          }
        }
        if (mounted) setState(() {});
      }
      if (mounted) context.loaderOverlay.hide();
    });
  }

  @override
  Widget build(BuildContext context) {
    // 获取图片列表 (优先用原图，没有则用缩略图)
    final List<String> images = widget.order.imageUrls.isNotEmpty
        ? widget.order.imageUrls.map((e) => e.toString()).toList()
        : widget.order.thumbUrls.isNotEmpty
        ? widget.order.thumbUrls.map((e) => e.toString()).toList()
        : [];

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Image.network(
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
                    // 1. 顶部图片区域 (复用 ViewOrderScreen 样式)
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
                                widget.order.title,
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
                          widget.order.title,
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
                                timeAgoDisplay(widget.order.updateTime),
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 12,
                                ),
                              ),
                              // 3. 浏览量
                              Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 10),
                                child: Row(
                                  children: [
                                    Text(
                                      countEstimate(widget.order.views ?? 0),
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Icon(Icons.visibility, color: AppColor.paragraph, size: 17),

                                  ],
                                ),
                              ),
                            ],
                          )
                        ],
                      ),
                    ),


                    // 4. 核心参数 (人数/时长) - 替代原来的地址
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Column(
                        children: [
                          _buildInfoRow(
                            icon: Icons.group,
                            label: L10n.of(context)!.maxPeople,
                            value: widget.order.maxParticipants == null ? '无限制': '${widget.order.maxParticipants} 人',
                            highlight: true,
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1),
                          ),
                          _buildInfoRow(
                            icon: Icons.access_time_filled,
                            label: L10n.of(context)!.miniDuration,
                            value: '${widget.order.minServiceDuration}小时',
                          ),
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: Divider(height: 1),
                          ),
                          _buildInfoRow(
                            icon: Icons.person,
                            label: '发布者',
                            value: widget.order.owner?.username ?? '',
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    // 5. 规则说明 - 替代原来的 Content/Details
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 标题：直接显示文字，风格对齐 ViewOrderScreen 的 "Content"
                          Text(
                            '任务规则说明',
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColor.title,
                              // fontWeight: FontWeight.bold, // 如果需要加粗可以加上
                            ),
                          ),

                          const SizedBox(height: 10), // 间距稍微调小一点，紧凑一些

                          // 规则列表内容 (保持不变)
                          _buildRuleItem('01', '内容保密', '申請者提交的盲盒内容在发布者接单前将完全隐藏。请务必清晰、具体地描述盲盒要求。'),
                          _buildRuleItem('02', '合理与尊重', '盲合内容务必合法合规、不能提岀侵犯他人权益或明显超出常理的要求。盲盒机制基于互信，请尊重对方的时间与劳动，避免恶意或戏谑性申请。'),
                          _buildRuleItem('03', '修改与撤回', '申请提交后不可修改内容。若发布者尚未接单，您可随时撤回。若对方已接单，请勿无故拒付报酬。频繁取消或拒付将影响您的信用评分，限制未来申请权限。'),
                          _buildRuleItem('04', '报酬与支付', '双方一经确认交易，提出者需预付任务报酬。一旦发布者完成任务并提交成果，由提出者负责审核并在规定时间内确认付款。若未及时操作，系统會自动放款，请确保预留验收时间。'),

                          const SizedBox(height: 10),

                          // 底部提示 (保持不变)
                          // Container(
                          //   padding: const EdgeInsets.all(12),
                          //   decoration: BoxDecoration(
                          //     color: AppColor.primary.withOpacity(0.05),
                          //     borderRadius: BorderRadius.circular(8),
                          //   ),
                          //   child: Row(
                          //     children: [
                          //       Icon(Icons.info_outline, size: 16, color: AppColor.primary),
                          //       const SizedBox(width: 8),
                          //       Expanded(
                          //         child: Text(
                          //           // '注：如遇突发情况无法执行，请至少提前2小时取消任务，以免影响您的信用评分。',
                          //           '',
                          //           style: TextStyle(fontSize: 12, color: AppColor.primary),
                          //         ),
                          //       ),
                          //     ],
                          //   ),
                          // ),
                        ],
                      ),
                    ),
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
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  // --- 左侧小按钮组 ---
                  SmallIconTextButton(
                    onTap: () {
                      if (_user.isLoggedIn) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => PartnerDetailsScreen(
                              partner: widget.order.owner!,
                              isUser: widget.order.owner?.id == _user.id,
                            ),
                          ),
                        );
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const AuthenticationScreen()),
                        );
                      }
                    },
                    text: L10n.of(context)!.dealer2,
                    child: Icon(
                      Icons.person_outline,
                      color: AppColor.primary,
                    ),
                  ),
                  const SizedBox(width: 10), // 固定间距
                  SmallIconTextButton(
                    onTap: () async {
                      await Share.shareUri(
                        Uri(
                          scheme: 'https',
                          host: AppConnectivity.shareUrl,
                          path: 'mysteryDeal/${widget.order.id}',
                        ),
                      );
                    },
                    text: L10n.of(context)!.share,
                    child: Icon(
                      Icons.share,
                      color: AppColor.primary,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 10), // 固定间距
                  SmallIconTextButton(
                    onTap: () async {
                      if (_user.isLoggedIn) {
                        setState(() {
                          isFavorite = !isFavorite;
                        });
                      } else {
                        Navigator.of(context).push(
                          MaterialPageRoute(builder: (context) => const AuthenticationScreen()),
                        );
                      }
                    },
                    text: isFavorite ? L10n.of(context)!.favorited : L10n.of(context)!.favorite,
                    child: Icon(
                      isFavorite ? Icons.bookmark : Icons.bookmark_add_outlined,
                      color: AppColor.primary,
                      size: 20,
                    ),
                  ),

                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.54,
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(left: 5),
                              child: SizedBox(
                                // 按钮实际宽度占屏幕的 52%
                                width: MediaQuery.of(context).size.width * 0.52,
                                height: 40,
                                child: FloatingActionButton.extended(
                                  heroTag: null,
                                  elevation: 0,
                                  highlightElevation: 0,
                                  backgroundColor: Colors.black,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                  label: Text(
                                    widget.order.hasApplied! ? '已申请' : L10n.of(context)!.buyMystery,
                                  ),
                                  onPressed: widget.order.hasApplied!
                                      ? null
                                      : () {
                                    if (_user.isLoggedIn) {
                                      Navigator.of(context).push(MaterialPageRoute(
                                          builder: (context) => ApplyMysteryScreen(order: widget.order)));
                                    } else {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(builder: (context) => const AuthenticationScreen()),
                                      );
                                    }
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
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

  // --- 辅助组件 ---

  Widget _buildInfoItem({required IconData icon, required String label, required String value}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Column(
        children: [
          Icon(icon, size: 24, color: AppColor.secondary),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: AppColor.paragraph),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColor.title
            ),
          ),
        ],
      ),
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

  Widget _buildRuleItem(String index, String title, String content) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            index,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: AppColor.secondary.withOpacity(0.5),
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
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
                const SizedBox(height: 4),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 13,
                    color: AppColor.paragraph,
                    height: 1.5,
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