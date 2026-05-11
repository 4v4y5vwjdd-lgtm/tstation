
import 'package:flutter/material.dart';

import '../../../enums/service_type.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_order.dart';
import '../../../models/partner.dart';
import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../../../widgets/colored_corner.dart';
import '../../../widgets/order_content_preview.dart';

/// 盲盒订单通用卡片
class MysteryOrderDetailCard extends StatelessWidget {
  final MysteryOrder order;
  final bool isPublisher; // true, 表示用户是发布者,显示申请者的个人信息
  final Partner? counterparty;
  final Function()? onTap;
  final String? statusName;
  final bool showContent;
  final bool showBackground;

  /// 他人资料页列表：仅发布标题、发布者、时间、价格，不展示申请/要求等。
  final bool visitorSummaryMode;

  const MysteryOrderDetailCard({
    super.key,
    required this.order,
    this.isPublisher = true,
    this.counterparty,
    this.onTap,
    this.statusName,
    this.showContent = true,
    this.showBackground = true,
    this.visitorSummaryMode = false,
  });

  @override
  Widget build(BuildContext context) {
    if (visitorSummaryMode) {
      return _buildVisitorSummary(context);
    }
    final Partner? targetUser = isPublisher
        ? (order.applicant ?? counterparty)
        : (order.owner ?? counterparty);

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
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: showBackground
              ? BoxDecoration(
            color: Colors.white,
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
              // 1. 头部用户信息
              _buildUserInfoHeader(targetUser),
              const SizedBox(height: 12),

              // 2. 盲盒关联信息
              _buildMysteryContext(context),
              const SizedBox(height: 12),

              // 3. 核心参数
              if(!order.isMystery)...[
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
                      ServiceType.fromId(order.serviceType).getLocalizedLabel(context),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],

              // 文本摘要区域
              if(showContent)
                OrderTextPreview(order: order),
              const SizedBox(height: 12),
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
            ],
          ),
        ),
      ),
    );
  }

  /// 他人资料页：精简列表项（仅发布标题、发布者、时间、成交价；无申请人侧信息）。
  Widget _buildVisitorSummary(BuildContext context) {
    final Partner? publisher = order.owner;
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
            padding: const EdgeInsets.all(16),
            decoration: showBackground
                ? BoxDecoration(
              color: Colors.white,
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
                      backgroundImage: appNetworkImage(publisher?.avatar ?? ''),
                      onBackgroundImageError: (_, __) {},
                      backgroundColor: Colors.grey.shade200,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        publisher?.username ?? '',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      timeAgoDisplay(when),
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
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
                const SizedBox(height: 8),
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
              ],
            ),
          ),
        ),
      ),
    );
  }

  // 构建用户信息头部
  Widget _buildUserInfoHeader(Partner? user) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [

        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 16,
              backgroundImage: appNetworkImage(user?.avatar ?? ''),
              onBackgroundImageError: (_, __) {},
              backgroundColor: Colors.grey.shade200,
            ),
            const SizedBox(width: 8),
            Text(
              user?.username ?? 'Unknown',
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),

        Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              /*Text(
                timeAgoDisplay(toLocale(order.updatedAt!.toString())),
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),*/
              if (statusName != null) ...[
                const SizedBox(height: 2),
                Text(
                  statusName!,
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColor.title,
                    decoration: TextDecoration.underline,
                    decorationColor: Colors.red,
                    decorationThickness: 1.2,
                  ),
                ),
              ]
            ],
          ),
        ),
      ],
    );
  }

  // 构建关联盲盒的上下文块
  Widget _buildMysteryContext(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: showBackground ? const EdgeInsets.all(10) : EdgeInsets.zero,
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