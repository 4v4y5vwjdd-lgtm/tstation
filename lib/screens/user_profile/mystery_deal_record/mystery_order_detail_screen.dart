import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../config/definition.dart';
import '../../../enums/service_type.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_order.dart';
import '../../../models/partner.dart';
import '../../../styles/color.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';

class MysteryOrderDetailScreen extends StatelessWidget {
  final MysteryOrder order;
  final bool isPublisher; // true = 当前用户是发布者 → 显示申请人信息

  const MysteryOrderDetailScreen({
    super.key,
    required this.order,
    required this.isPublisher,
  });

  @override
  Widget build(BuildContext context) {
    final targetUser = isPublisher ? order.applicant : order.owner;
    final userLabel = isPublisher ? "申请人" : "发布者";

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          '盲盒详情',
          style: const TextStyle(color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // === 1. 用户信息头部 ===
            _buildUserInfoHeader(context, targetUser, userLabel),

            const SizedBox(height: 24),

            // === 2. 盲盒关联信息 ===
            _buildMysteryContext(context),

            const SizedBox(height: 24),

            // === 3. 核心参数 ===
            _buildCoreParams(context),

            const SizedBox(height: 24),

            // === 4. 完整申请内容 & 特殊要求 ===
            _buildFullContentSection(),

            const SizedBox(height: 24),

            // === 5. 报价 ===
            _buildPriceSection(context),
          ],
        ),
      ),
    );
  }

  // --- 构建用户信息头部 ---
  Widget _buildUserInfoHeader(BuildContext context, Partner? user, String label) {
    return Row(
      children: [
        CircleAvatar(
          radius: 24,
          backgroundImage: user?.avatar != null
              ? CachedNetworkImageProvider(user!.avatar!)
              : null,
          onBackgroundImageError: (_, __) {},
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    user?.username ?? 'Unknown',
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade300),
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Text(
                      label,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                '更新于 ${timeAgoDisplay(order.updatedAt!)}',
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // --- 盲盒上下文（标题）---
  Widget _buildMysteryContext(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.inventory_2_outlined, size: 16, color: AppColor.primary),
              const SizedBox(width: 6),
              Text(
                L10n.of(context)!.title,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColor.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            order.mysteryTitle ?? '',
            style: TextStyle(fontSize: 15, color: AppColor.title),
          ),
        ],
      ),
    );
  }

  // --- 核心参数（服务人数、时长、形式）---
  Widget _buildCoreParams(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildParamRow(
          icon: Icons.group,
          label: "服务人数",
          value: "${order.applicantCount}人",
        ),
        const SizedBox(height: 12),
        _buildParamRow(
          icon: Icons.access_time,
          label: "服务时长",
          value: "${order.applicantTime}小时",
        ),
        const SizedBox(height: 12),
        _buildParamRow(
          icon: Icons.work_outline,
          label: "服务形式",
          value: ServiceType.fromId(order.serviceType).getLocalizedLabel(context),
        ),
      ],
    );
  }

  Widget _buildParamRow({required IconData icon, required String label, required String value}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Colors.grey[600]),
        const SizedBox(width: 8),
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey)),
        const Spacer(),
        Text(value, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500)),
      ],
    );
  }

  // --- 完整内容区域（申请说明 + 特殊要求）---
  Widget _buildFullContentSection() {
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

  // --- 报价区域 ---
  Widget _buildPriceSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text("报价", style: TextStyle(fontSize: 12, color: Colors.grey)),
        Text(
          priceFormat(
            price: order.price,
            locale: AppLocalization.getCurrentLocale(context),
            context: context,
          ),
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.red),
        ),
      ],
    );
  }
}