import 'package:flutter/material.dart';
import '../../../config/definition.dart';
import '../../../enums/applicant_type.dart';
import '../../../enums/mystery_order_status.dart';
import '../../../enums/service_type.dart';
import '../../../models/mystery_order.dart';
import '../../../styles/color.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';

/// 通用订单卡片(用于卖盲盒tab页面)
class CommonOrderCard extends StatelessWidget {
  final MysteryOrder order;
  final List<Widget> actionButtons; // 核心：传入不同的按钮
  final VoidCallback? onTap;

  const CommonOrderCard({
    super.key,
    required this.order,
    required this.actionButtons,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            )
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. 顶部：盲盒标题 + 状态标签
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: AppColor.primary.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text("盲盒", style: TextStyle(fontSize: 10, color: AppColor.primary)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    order.mysteryTitle??'', // 盲盒标题
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                  ),
                ),
                // 状态文字 (可选)
                Text(
                  _getStatusText(order.orderStatus!),
                  style: TextStyle(fontSize: 12, color: _getStatusColor(order.orderStatus!)),
                ),
              ],
            ),
            const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),

            // 2. 中间：申请人信息 + 服务详情
            _buildApplicantCard(context, order),
          ],
        ),
      ),
    );
  }

  Widget _buildApplicantCard(BuildContext context, MysteryOrder item) {
    return Container(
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
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. 头部：头像、姓名、时间
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(item.applicant!.avatar),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.applicant!.username,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '申请于 ${timeAgoDisplay(item.updatedAt!)}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
              // 类型标签
              _buildTag(ApplicantType.fromId(item.applicantType).getLocalizedLabel(context), Colors.blue.shade50, Colors.blue),
            ],
          ),

          const Divider(height: 24),

          // 2. 详细信息 Grid
          Row(
            children: [
              Expanded(child: _buildInfoItem("服务人数", "${item.applicantCount}人")),
              Expanded(child: _buildInfoItem("服务时长", item.applicantTime.toString())),
              Expanded(child: _buildInfoItem("服务形式", ServiceType.fromId(item.serviceType).getLocalizedLabel(context))),
            ],
          ),

          const SizedBox(height: 12),

          // 3. 特殊要求 (如果有)
          if (item.applicantRequire != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade100)
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("特殊要求:", style: TextStyle(fontSize: 11, color: Colors.orange, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    item.applicantRequire!,
                    style: TextStyle(fontSize: 12, color: Colors.grey[800]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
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
                    style: TextStyle(fontSize: 12, color: Colors.red),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // 4. 底部：金额与操作按钮
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 金额
              RichText(
                text: TextSpan(
                  children: [
                    const TextSpan(text: "申请报价: ", style: TextStyle(color: Colors.grey, fontSize: 12)),
                    TextSpan(
                        text: priceFormat(
                            price: order.price,
                            locale: AppLocalization.currentLocale!,
                            context: context),
                        style: const TextStyle(color: Colors.red, fontSize: 18, fontWeight: FontWeight.bold)
                    ),
                  ],
                ),
              ),
              Row(
                children: actionButtons.map((btn) => Padding(
                  padding: const EdgeInsets.only(left: 8.0),
                  child: btn,
                )).toList(),
              )
            ],
          )
        ],
      ),
    );
  }

  // 辅助小组件
  Widget _buildTag(String text, Color bg, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 10)),
    );
  }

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

  String _getStatusText(int status) {
    return MysteryOrderStatus.fromId(status).label;
  }

  Color _getStatusColor(int status) {
    if (MysteryOrderStatus.fromId(status) == MysteryOrderStatus.pending) {
      return Colors.red;
    } else {
      return Colors.black;
    }
  }
}