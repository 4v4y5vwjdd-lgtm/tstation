import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../config/definition.dart';
import '../enums/mystery_deal_status.dart';
import '../l10n/l10n.dart';
import '../models/mystery_deal.dart';
import '../models/user.dart';
import '../screens/home/widgets/component/deal_grid.dart' show kHomeMasonryHorizontalPadding;
import '../screens/order/apis/mystery_api.dart';
import '../screens/order/apis/mystery_favorites_api.dart';
import '../screens/user_profile/deal_record/post_mystery_screen.dart';
import '../styles/color.dart';
import '../utils/common.dart';
import '../utils/dialog.dart';
import '../utils/misc.dart';
import '../utils/package.dart';
import 'colored_corner.dart';
import 'screen/view_mystery_screen.dart';

class MysteryGridCard extends StatelessWidget{
  final MysteryDeal deal;
  final VoidCallback? onTap;

  const MysteryGridCard({
    super.key,
    required this.deal,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final contentW = MediaQuery.sizeOf(context).width - kHomeMasonryHorizontalPadding * 2;
    final width = contentW * 0.42;

    // 2. 判断是否有图
    final bool noImage = deal.thumbUrls.isEmpty && deal.imageUrls.isEmpty;

    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(3),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: ColoredCorner(
        size: deal.isMystery ? 45 : 0,
        content: Text.rich(
          TextSpan(
            text: deal.isMystery ? L10n.of(context)!.mystery : '',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        color: AppColor.secondary,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(3),
            onTap: onTap ?? () async {
              final User _user = GetIt.instance.get<User>();
              if (deal.owner!.id == _user.id) {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const PostMysteryScreen(tabIndex: 1)),
                );
                return;
              }
              try {
                context.loaderOverlay.show();
                final newDealFuture = MysteryApi.getMysteryDetails(id: deal.id);
                bool favorite = false;
                if(_user.isLoggedIn){
                  final favoriteFuture = MysteryFavoritesApi.checkFavorites(mysteryId: deal.id);
                  favorite = await favoriteFuture;
                }
                final newDeal = await newDealFuture;
                if (newDeal != null && context.mounted ) {
                  context.loaderOverlay.hide();
                  if(newDeal.statusId == MysteryDealStatus.post.id) {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => ViewMysteryScreen(deal: newDeal, initFavorite: favorite, reportable: true,)),
                    );
                  }else{
                    genericDialog(context: context, title: L10n.of(context)!.failedDeal2, msg: L10n.of(context)!.itemInactive);
                  }
                }
              } finally {
                if (context.mounted) context.loaderOverlay.hide();
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(8),
              // 核心修改 1：利用 Center 让内容在卡片内部横向绝对居中
              child: Center(
                // 核心修改 2：把整个内部列塞进一个固定 width 的 SizedBox 里
                child: SizedBox(
                  width: width,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      // 上半部分：图片/标题/详情
                      Column(
                        children: [
                          // A. 图片区域
                          if (!noImage)
                          // 核心修改 3：移除了外层的 Row，直接展示 Container，保证宽度表现一致
                            Container(
                              height: width, // 正方形图片
                              width: width,
                              margin: const EdgeInsets.only(top: 8),
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  image: appNetworkImage(
                                    deal.thumbUrls.isEmpty
                                        ? deal.imageUrls[0].toString()
                                        : deal.thumbUrls[0].toString(),
                                  ),
                                  fit: BoxFit.cover,
                                ),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: AppColor.paragraph.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              child: null,
                            ),

                          const SizedBox(height: 8),

                          // B. 时间 (发布时间)
                          if(JBJSettings.displayOrderDate)...[
                            Container(
                              padding: EdgeInsets.zero,
                              width: width,
                              child: Text(
                                timeAgoDisplay(deal.updateTime),
                                style: const TextStyle(fontSize: 10),
                                textAlign: TextAlign.end,
                              ),
                            ),
                            const SizedBox(height: 5),
                          ],
                          // C. 标题
                          SizedBox(
                            width: width,
                            child: Text(
                              deal.title,
                              style: TextStyle(
                                fontWeight: FontWeight.w500,
                                fontSize: noImage ? 20 : 17,
                              ),
                              maxLines: noImage ? 3 : 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(height: 5),

                          // D. 详情 (仅在无图时显示)
                          if (deal.details != null && noImage) ...[
                            SizedBox(
                              width: width,
                              child: Text(
                                deal.details!,
                                style: TextStyle(fontSize: 12, color: AppColor.paragraph),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                        ],
                      ),

                      // 下半部分：底部信息 (用户信息、时长/人数、价格)
                      Column(
                        children: [
                          if(!deal.isMystery)...[
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Flexible(
                                  child: Text(
                                    L10n.of(context)!.fromHour(deal.minServiceDuration),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColor.paragraph,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),

                                const SizedBox(width: 4),

                                Flexible(
                                  child: Text(
                                    deal.maxParticipants == null ? L10n.of(context)!.noLimit1 : L10n.of(context)!.peopleCap(deal.maxParticipants!),
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColor.paragraph,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    textAlign: TextAlign.right,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 5),
                          ],

                          // F. 用户名 和 价格
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // 用户名
                              Row(
                                children: [
                                  Icon(
                                    Icons.person_sharp,
                                    color: AppColor.paragraph,
                                    size: 16,
                                  ),
                                  SizedBox(
                                    width: width / 2.7,
                                    child: Text(
                                      deal.owner?.username ?? '',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColor.paragraph,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      softWrap: false,
                                    ),
                                  ),
                                ],
                              ),

                              // 价格
                              Text(
                                priceFormat(
                                  context: context,
                                  price: deal.price * deal.minServiceDuration,
                                  locale: AppLocalization.currentLocale!,
                                ),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: AppColor.secondary,
                                ),
                              )
                            ],
                          ),
                          const SizedBox(height: 10),
                        ],
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}