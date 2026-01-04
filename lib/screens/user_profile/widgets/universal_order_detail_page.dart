
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../config/definition.dart';
import '../../../enums/applicant_type.dart';
import '../../../enums/service_type.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_order.dart';
import '../../../models/partner.dart';
import '../../../styles/color.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';

/// 盲盒订单通用卡片
class UniversalOrderDetailPage extends StatelessWidget {
  final MysteryOrder order;
  final bool isPublisher; // true, 表示用户是发布者,显示申请者的个人信息
  final List<Widget> actionButtons;
  final Function()? onTap;
  final String? statusName;

  const UniversalOrderDetailPage({
    super.key,
    required this.order,
    required this.isPublisher,
    required this.actionButtons,
    this.onTap,
    this.statusName,
  });

  @override
  Widget build(BuildContext context) {
    final targetUser = isPublisher ? order.applicant : order.owner;
    final userLabel = isPublisher ? "申请人" : "发布者";

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. 头部用户信息
            _buildUserInfoHeader(targetUser, userLabel),
            const SizedBox(height: 12),

            // 2. 盲盒关联信息
            _buildMysteryContext(context),
            const SizedBox(height: 12),

            // 3. 核心参数
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoItem('服务人数', "${order.applicantCount}人"),
                _buildInfoItem('服务时长', "${order.applicantTime}小时"),
                // _buildInfoItem('申请类型', ApplicantType.fromId(order.applicantType).getLocalizedLabel(context)),
                _buildInfoItem('服务形式', ServiceType.fromId(order.serviceType).getLocalizedLabel(context)),
              ],
            ),
            const SizedBox(height: 12),

            // 文本摘要区域
            // _buildTextPreview(),

            const SizedBox(height: 12),
            const Divider(height: 1, thickness: 0.5),
            const SizedBox(height: 12),

            // 5. 底部价格与按钮
            Row(
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text("报价", style: TextStyle(fontSize: 10, color: Colors.grey)),
                    Text(
                      priceFormat(price: order.price, locale: AppLocalization.getCurrentLocale(context), context: context),
                      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
                    ),
                  ],
                ),
                const Spacer(),
                Wrap(spacing: 8, children: actionButtons),
              ],
            )
          ],
        ),
      ),
    );
  }

  // 构建文本摘要
  Widget _buildTextPreview() {
    // 如果既没有申请说明，也没有特殊要求，返回空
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
                const Padding(
                  padding: EdgeInsets.only(top: 2.0),
                  child: Icon(Icons.description_outlined, size: 14, color: Colors.grey),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '${order.applicantContent}',
                    style: const TextStyle(fontSize: 13, color: Colors.black87),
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
                  child: Icon(Icons.warning_amber_rounded, size: 14, color: AppColor.warning),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    '特殊要求: ${order.applicantRequire}',
                    style:  TextStyle(fontSize: 13, color: AppColor.warning), // 用醒目颜色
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
  Widget _buildUserInfoHeader(Partner? user, String label) {
    // GetIt.instance.get<Logger>().d(order.updatedAt!);
    GetIt.instance.get<Logger>().d(order.updatedAt!.toLocal());
    return Row(
      children: [
        CircleAvatar(
          radius: 16,
          backgroundImage: NetworkImage(user?.avatar ?? ''),
          onBackgroundImageError: (_, __) {},
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  user?.username ?? 'Unknown',
                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 6),
                // 简单的角色标签
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(3)
                  ),
                  child: Text(label, style: const TextStyle(fontSize: 9, color: Colors.grey)),
                )
              ],
            ),
            const SizedBox(height: 2),
            Text(
              '更新于 ${timeAgoDisplay(toLocale(order.updatedAt!.toString()))}',
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
        if(statusName != null)...[
          const Spacer(),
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
          Row(
            children: [
              Icon(Icons.inventory_2_outlined, size: 14, color: AppColor.primary),
              const SizedBox(width: 6),
              Text(
                  L10n.of(context)!.title,
                  style: TextStyle(fontSize: 11, color: AppColor.primary, fontWeight: FontWeight.bold)
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            order.mysteryTitle??'', // 盲盒标题
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style:  TextStyle(fontSize: 13, color: AppColor.title),
          ),
        ],
      ),
    );
  }

  // 简单的信息列
  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }
}