
import 'package:flutter/material.dart';

import '../../../config/definition.dart';
import '../../../enums/service_type.dart';
import '../../../models/mystery_order.dart';
import '../../../styles/color.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';

/// 通用显示卡片(用于申请者管理页面)
class MysteryOrderCard extends StatelessWidget {
  final MysteryOrder item;
  final List<Widget> actionButtons; // 核心：从外部传入按钮
  final VoidCallbackAction? onTap;

  const MysteryOrderCard({
    super.key,
    required this.item,
    required this.actionButtons,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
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
          // 1. 头部信息
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundImage: NetworkImage(item.applicant!.avatar),
              ),
              const SizedBox(width: 8),
              Text(
                item.applicant!.username,
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              Text(
                '发布于 ${timeAgoDisplay(item.createdAt!)}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // 2. 详情 Grid
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF7F8FA),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildInfoItem("服务人数", "${item.applicantCount}人"),
                _buildInfoItem("服务时长", item.applicantTime.toString()),
                _buildInfoItem(
                  "服务形式",
                  ServiceType.fromId(item.serviceType).getLocalizedLabel(context),
                ),
              ],
            ),
          ),

          //  特殊要求部分
          if (item.applicantRequire != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: AppColor.primary,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColor.primary)
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("特殊要求:", style: TextStyle(fontSize: 11, color:Colors.white, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    item.applicantRequire!,
                    style: TextStyle(fontSize: 12, color: AppColor.paragraph),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // 争议部分
          if (item.disputeContent != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: AppColor.paragraph,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColor.paragraph)
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("争议:", style: TextStyle(fontSize: 11, color:Colors.red, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    item.disputeContent!,
                    style: TextStyle(fontSize: 12, color: AppColor.primary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          const SizedBox(height: 12),
          const Divider(height: 1),
          const SizedBox(height: 12),

          // 3. 底部：报价 + 动态按钮组
          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("申请报价", style: TextStyle(fontSize: 10, color: Colors.grey)),
                  Text(
                    priceFormat(price: item.price, locale: AppLocalization.currentLocale!, context: context),
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.red),
                  ),
                ],
              ),
              const Spacer(),
              // 渲染传入的按钮列表
              Wrap(
                spacing: 8, // 按钮之间的水平间距
                runSpacing: 4, // 如果换行，行与行之间的间距
                alignment: WrapAlignment.end, // 右对齐
                crossAxisAlignment: WrapCrossAlignment.center,
                children: actionButtons,
              ),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }
}