
import 'package:flutter/material.dart';

import '../../../enums/service_type.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_order.dart';
import '../../../models/partner.dart';
import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../../../utils/deal.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../../../widgets/colored_corner.dart';
import '../../../widgets/order_content_preview.dart';

/// 盲盒订单通用卡片
class MysteryOrderDetailCard extends StatelessWidget {
  static const double listScreenHorizontalInset = 9;
  static const double listScreenTopPadding = 12;
  static const double _cardCornerRadius = 6;

  final MysteryOrder order;
  final bool isPublisher; // true, 表示用户是发布者,显示申请者的个人信息
  final Partner? counterparty;
  final Function()? onTap;
  final bool showContent;
  final bool showBackground;

  /// 他人资料页列表：仅标题、对方用户、时间、价格，不展示申请/要求等。
  final bool visitorSummaryMode;

  /// [visitorSummaryMode] 时：true=买时间（资料主为盲盒接单方，显示发单方）；false=卖时间（资料主为发单方，显示接单人）。
  final bool partnerProfileIsPost;

  /// 爭議等頁：不顯示用戶名／頭像；人限／時長／形式／價格一行在上，內容與要求在下。
  final bool titleAlignedWithPrice;

  /// 列表页左右留白；0 表示不额外留白（嵌在 [LayoutBox] 等容器内时用默认）。
  final double horizontalListInset;

  /// 是否展示订单标题（付款、进行中、失败等详情页设为 false）。
  final bool showOrderTitle;

  const MysteryOrderDetailCard({
    super.key,
    required this.order,
    this.isPublisher = true,
    this.counterparty,
    this.onTap,
    this.showContent = true,
    this.showBackground = true,
    this.visitorSummaryMode = false,
    this.partnerProfileIsPost = true,
    this.titleAlignedWithPrice = false,
    this.horizontalListInset = 0,
    this.showOrderTitle = true,
  });

  @override
  Widget build(BuildContext context) {
    final Widget inner = visitorSummaryMode
        ? _buildVisitorSummary(context)
        : _buildStandardCard(context);
    if (horizontalListInset <= 0) return inner;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontalListInset),
      child: inner,
    );
  }

  Widget _buildStandardCard(BuildContext context) {
    final Partner? targetUser = _resolveCounterparty();

    return GestureDetector(
      onTap: onTap,
      child: ColoredCorner(
        size: order.isMystery ? 45 : 0,
        color: AppColor.secondary,
        content: Text.rich(
          TextSpan(
            text: order.isMystery ? L10n.of(context)!.mystery : '',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 6),
          padding: const EdgeInsets.all(10),
          decoration: showBackground
              ? BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(_cardCornerRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          )
              : null,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (titleAlignedWithPrice) ...[
                if (!order.isMystery) ...[
                  _buildSpecsWithPriceRow(context),
                  const SizedBox(height: 4),
                ] else ...[
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      formatPrice2(price: order.price),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColor.secondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                ],
                OrderTextPreview(order: order),
              ] else ...[
                _buildUserInfoHeader(context, targetUser),
                if (showOrderTitle) ...[
                  const SizedBox(height: 4),
                  _buildMysteryContext(context),
                ],
                const SizedBox(height: 4),
                if (!order.isMystery) ...[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildInfoItem(
                        L10n.of(context)!.servicePeoples,
                        L10n.of(context)!.personUnit(order.applicantCount),
                      ),
                      _buildInfoItem(
                        L10n.of(context)!.serviceDuration,
                        L10n.of(context)!.hourUnit(order.applicantTime),
                      ),
                      _buildInfoItem(
                        L10n.of(context)!.serviceForm,
                        order.serviceName ??
                            ServiceType.fromId(order.serviceType).getLocalizedLabel(context),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                ],
                if (showContent) OrderTextPreview(order: order),
              ],
            ],
          ),
        ),
      ),
    );
  }

  /// 对方合作者：买时间看发单方 owner，卖时间看接单方 applicant。
  Partner? _resolveCounterparty() {
    if (visitorSummaryMode) {
      return partnerProfileIsPost ? order.owner : order.applicant;
    }
    if (isPublisher) {
      return order.applicant ?? counterparty;
    }
    return partnerProfileIsPost
        ? (order.owner ?? counterparty)
        : (order.applicant ?? counterparty);
  }

  /// 他人资料页：精简列表项（标题、对方用户、时间、成交价）。
  Widget _buildVisitorSummary(BuildContext context) {
    final Partner? counterpartyUser = _resolveCounterparty();
    final DateTime when = order.updatedAt ?? order.createdAt ?? DateTime.now();

    return GestureDetector(
      onTap: onTap,
      child: Padding(
        padding: showBackground ? const EdgeInsets.all(8) : EdgeInsets.zero,
        child: ColoredCorner(
          size: order.isMystery ? 45 : 0,
          color: AppColor.secondary,
          content: Text.rich(
            TextSpan(
              text: order.isMystery ? L10n.of(context)!.mystery : '',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          child: Container(
            padding: const EdgeInsets.all(10),
            decoration: showBackground
                ? BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(_cardCornerRadius),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ],
            )
                : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 16,
                      backgroundImage: appNetworkImage(counterpartyUser?.avatar ?? ''),
                      onBackgroundImageError: (_, __) {},
                      backgroundColor: Colors.grey.shade200,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        counterpartyUser?.username ?? '',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          timeAgoDisplay(when),
                          style: const TextStyle(fontSize: 11, color: Colors.grey),
                        ),
                        Text(
                          formatPrice2(price: order.price),
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColor.secondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  order.mysteryTitle ?? '',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColor.title,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// 人限／時長／形式與價格同一行（爭議等 [titleAlignedWithPrice] 頁用）。
  Widget _buildSpecsWithPriceRow(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _buildInfoItem(
          L10n.of(context)!.servicePeoples,
          L10n.of(context)!.personUnit(order.applicantCount),
        ),
        _buildInfoItem(
          L10n.of(context)!.serviceDuration,
          L10n.of(context)!.hourUnit(order.applicantTime),
        ),
        _buildInfoItem(
          L10n.of(context)!.serviceForm,
          order.serviceName ??
              ServiceType.fromId(order.serviceType).getLocalizedLabel(context),
        ),
        Text(
          formatPrice2(price: order.price),
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColor.secondary,
          ),
        ),
      ],
    );
  }

  Widget _buildUserInfoHeader(BuildContext context, Partner? user) {
    final bool chatEnabled = canOpenMysteryChat(order, user, isPublisher: isPublisher);
    final bool profileEnabled = canOpenMysteryPartnerProfile(order, user);

    Widget identityRow = Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundImage: appNetworkImage(user?.avatar ?? ''),
          onBackgroundImageError: (_, __) {},
          backgroundColor: Colors.grey.shade200,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            user?.username ?? 'Unknown',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );

    if (chatEnabled && user != null) {
      identityRow = GestureDetector(
        onTap: () => openMysteryChat(
          context,
          order: order,
          partner: user,
          isPublisher: isPublisher,
        ),
        behavior: HitTestBehavior.opaque,
        child: identityRow,
      );
    } else if (profileEnabled && user != null) {
      identityRow = GestureDetector(
        onTap: () => openMysteryPartnerProfile(context, user),
        behavior: HitTestBehavior.opaque,
        child: identityRow,
      );
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(child: identityRow),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              timeAgoDisplay(order.updatedAt ?? DateTime(1980, 1, 1, 0, 0) ),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColor.primary,
              ),
            ),
            Text(
              formatPrice2(price: order.price),
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: AppColor.secondary,
              ),
            ),
          ],
        )
      ],
    );
  }

  // 构建关联盲盒的上下文块
  Widget _buildMysteryContext(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: showBackground ? const EdgeInsets.all(8) : EdgeInsets.zero,
      decoration: showBackground ? BoxDecoration(
        color:  Colors.white,
      ) : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            order.mysteryTitle??'', // 盲盒标题
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:  TextStyle(fontSize: 16, color: AppColor.title),
          ),
        ],
      ),
    );
  }

  // 简单的信息列
  Widget _buildInfoItem(String label, String value) {
    return Row(
      children: [
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        const SizedBox(width: 2),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }
}