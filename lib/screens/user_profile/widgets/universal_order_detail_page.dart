
import 'package:flutter/material.dart';

import '../../../enums/mystery_order_status.dart';
import '../../../enums/service_type.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_order.dart';
import '../../../models/partner.dart';
import '../../../styles/color.dart';
import '../../../styles/text.dart';
import '../../../utils/common.dart';
import '../../../utils/deal.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../../../widgets/colored_corner.dart';

/// 订单列表卡片：**盲盒与普通服务共用**，数据均为 [MysteryOrder]，通过 [MysteryOrder.isMystery] 区分 UI
/// （角标、人数/时长/形式等）。涉及「盲盒发单方支付前隐私」的逻辑必须同时判断 `isMystery`，避免误伤普通服务。
class UniversalOrderDetailPage extends StatelessWidget {
  final MysteryOrder order;
  final bool isPublisher; // true, 表示用户是发布者,显示申请者的个人信息
  final List<Widget> actionButtons;
  final Function()? onTap;
  final String? statusName;

  final Widget? bottomLeading;

  final String? priceStatusLabel;

  const UniversalOrderDetailPage({
    super.key,
    required this.order,
    required this.isPublisher,
    required this.actionButtons,
    this.onTap,
    this.statusName,
    this.bottomLeading,
    this.priceStatusLabel,
  });

  @override
  Widget build(BuildContext context) {
    final targetUser = isPublisher ? order.applicant : order.owner;
    /// 仅盲盒（`isMystery`）：发单方在「待买家支付」前不可见申请者文案、不可点进详情；普通服务不适用；申请方不变。
    final blindBoxPublisherPendingPrivacy =
        isPublisher &&
            order.isMystery &&
            order.orderStatus == MysteryOrderStatus.pending.id;

    return GestureDetector(
      onTap: blindBoxPublisherPendingPrivacy ? null : onTap,
      child: ColoredCorner(
        // Minimize size to make it appears that it is not rendered
        size: order.isMystery ? 45 : 0,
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
        color: AppColor.secondary,
        child:Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 5,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. 头部用户信息
              _buildUserInfoHeader(context, targetUser),
              const SizedBox(height: 12),

              // 2. 盲盒关联信息
              _buildMysteryContext(context),
              const SizedBox(height: 12),

              // 3. 核心参数
              if(!order.isMystery)...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildInfoItem( L10n.of(context)!.servicePeoples,  L10n.of(context)!.personUnit(order.applicantCount)),
                    _buildInfoItem( L10n.of(context)!.serviceDuration,  L10n.of(context)!.hourUnit(order.applicantTime)),
                    // _buildInfoItem('申请类型', ApplicantType.fromId(order.applicantType).getLocalizedLabel(context)),
                    _buildInfoItem( L10n.of(context)!.serviceForm, order.serviceName ?? ServiceType.fromId(order.serviceType).getLocalizedLabel(context)),
                  ],
                ),
                const SizedBox(height: 12),
              ],

              // 文本摘要（仅盲盒发单方待支付时整段隐藏；普通服务始终按原样展示）
              if (!blindBoxPublisherPendingPrivacy) ...[
                _buildTextPreview(context),
                const SizedBox(height: 12),
              ],

              if (blindBoxPublisherPendingPrivacy) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.05),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    L10n.of(context)!.mysteryPublisherPassiveCardPrivacyBanner,
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: Colors.blue.shade900,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
              ],

              // 5. 底部价格与按钮
              _buildBottomBar(context),
            ],
          ),),
      ),
    );
  }

  Widget _priceStatusLabelText(String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        color: AppColor.error,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    final usePublisherPendingBar = (priceStatusLabel ?? '').trim().isNotEmpty;

    final priceCluster = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          L10n.of(context)!.price,
          style: TextStyle(fontSize: 12, color: AppColor.primary),
        ),
        const SizedBox(width: 2),
        Text(
          formatPrice2(price: order.price),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColor.secondary,
          ),
        ),
      ],
    );

    if (usePublisherPendingBar) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (bottomLeading != null) ...[
            bottomLeading!,
            const Spacer(),
          ] else
            const Spacer(),
          _priceStatusLabelText(priceStatusLabel!.trim()),
          const SizedBox(width: 8),
          priceCluster,
        ],
      );
    }

    // 默認底欄：[按鈕][Spacer][價格]
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Wrap(spacing: 8, children: actionButtons),
        const Spacer(),
        priceCluster,
      ],
    );
  }

  // 构建文本摘要
  Widget _buildTextPreview(BuildContext context) {
    if ((order.applicantContent == null || order.applicantContent!.isEmpty) &&
        (order.applicantRequire == null || order.applicantRequire!.isEmpty)) {
      return const SizedBox.shrink();
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF9F9F9),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 4.1 申请说明摘要
          if (order.applicantContent != null && order.applicantContent!.isNotEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2.0),
                  child: Icon(Icons.description_outlined, size: 14, color: AppColor.primary),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${order.applicantContent}',
                    style:  TextStyle(fontSize: 14, color: AppColor.paragraph),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),

          // 间距 (如果两个都有)
          if (order.applicantContent != null &&
              order.applicantRequire != null &&
              order.applicantRequire!.isNotEmpty)
            const SizedBox(height: 6),

          // 4.2 特殊要求摘要
          if (order.applicantRequire != null && order.applicantRequire!.isNotEmpty)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 2.0),
                  child: Icon(Icons.warning_amber_rounded, size: 14, color: AppColor.secondary),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${L10n.of(context)!.require}: ${order.applicantRequire}',
                    style:  TextStyle(fontSize: 14, color: AppColor.secondary), // 用醒目颜色
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // 构建用户信息头部
  Widget _buildUserInfoHeader(BuildContext context, Partner? user) {
    final bool chatEnabled = canOpenMysteryChat(order, user, isPublisher: isPublisher);
    final bool profileEnabled =
        !chatEnabled && user != null && isMysteryOrderFinished(order);

    Widget identityRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundImage: appNetworkImage(user?.avatar ?? ''),
          onBackgroundImageError: (_, __) {},
          backgroundColor: Colors.grey.shade200,
        ),
        const SizedBox(width: 8),
        Flexible(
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
    } else if (profileEnabled) {
      identityRow = GestureDetector(
        onTap: () => openMysteryPartnerProfile(context, user),
        behavior: HitTestBehavior.opaque,
        child: identityRow,
      );
    }

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: identityRow),
        Padding(
          padding: const EdgeInsets.only(left: 8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                timeAgoDisplay(toLocale(order.updatedAt!.toString())),
                style: const TextStyle(fontSize: 10, color: Colors.grey),
              ),
              if (statusName != null) ...[
                const SizedBox(width: 5),
                UnderlineText(
                  text: statusName!,
                  style: TextStyle(
                    color: AppColor.primary,
                    fontSize: 16,
                  ),
                  color: AppColor.secondary,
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
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA), // 浅灰背景
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /*Row(
            children: [
              Icon(Icons.inventory_2_outlined, size: 14, color: AppColor.primary),
              const SizedBox(width: 6),
              Text(
                  L10n.of(context)!.title,
                  style: TextStyle(fontSize: 11, color: AppColor.primary, fontWeight: FontWeight.bold)
              ),
            ],
          ),
          const SizedBox(height: 4),*/
          Text(
            order.mysteryTitle??'', // 盲盒标题
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:  TextStyle(fontSize: 14, color: AppColor.title),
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