
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:path/path.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../config/definition.dart';
import '../../../enums/applicant_type.dart';
import '../../../enums/service_type.dart';
import '../../../l10n/l10n.dart';
import '../../../main.dart';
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
  final Function()? onTap;
  final String? statusName;
  final bool showContent;
  final bool showBackground;

  const MysteryOrderDetailCard({
    super.key,
    required this.order,
     this.isPublisher = true,
    this.onTap,
    this.statusName,
    this.showContent = true,
    this.showBackground = true,
  });

  @override
  Widget build(BuildContext context) {
    final targetUser = isPublisher ? order.applicant : order.owner;
    final userLabel = isPublisher ? L10n.of(context)!.dealer : L10n.of(context)!.doer;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: showBackground ? BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 5,
              offset: const Offset(0, 2),
            ),
          ],
        ) : null,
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
            if(!order.isMystery)...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildInfoItem( L10n.of(context)!.servicePeoples,  L10n.of(context)!.personUnit(order.applicantCount)),
                  _buildInfoItem( L10n.of(context)!.serviceDuration,  L10n.of(context)!.hourUnit(order.applicantTime)),
                  _buildInfoItem( L10n.of(context)!.serviceForm, ServiceType.fromId(order.serviceType).getLocalizedLabel(context)),
                ],
              ),
              const SizedBox(height: 12),
            ],

            // 文本摘要区域
            if(showContent)
              OrderTextPreview(order: order),
            const SizedBox(height: 12),
          ],
        ),),
    );
  }

  // 构建用户信息头部
  Widget _buildUserInfoHeader(Partner? user, String label) {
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
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
              decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey.shade300),
                  borderRadius: BorderRadius.circular(3)),
              child: Text(label, style: const TextStyle(fontSize: 9, color: Colors.grey)),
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
        borderRadius: BorderRadius.circular(8),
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