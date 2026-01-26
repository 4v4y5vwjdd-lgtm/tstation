import 'package:flutter/material.dart';

import '../../../enums/service_type.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_order.dart';
import '../../../styles/color.dart';
import '../../../utils/misc.dart';

class MysteryOrderDetailCard extends StatelessWidget {
  final MysteryOrder order;
  final bool showExtraDetails; // 统一控制内容和特殊要求的展示
  final VoidCallback? onTap;
  const MysteryOrderDetailCard({
    super.key,
    this.showExtraDetails = true,
    required this.order,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final title = order.mysteryTitle ?? '';
    final participants = order.applicantCount;
    final duration = order.applicantTime;
    final mode = ServiceType.fromId(order.serviceType);
    final content = order.applicantContent;
    final requirements = order.applicantRequire;
    return GestureDetector(
      onTap: onTap,
      child:Card(
        margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 0,
        child:  Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. 标题
              Text(
                title,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),

              const Divider(height: 32),
              Row(
                children: [
                  Expanded(
                    child: _buildDataRow(L10n.of(context)!.servicePeoples,
                        L10n.of(context)!.personUnit(participants)),
                  ),
                  Expanded(
                    child: _buildDataRow(L10n.of(context)!.serviceDuration,
                        L10n.of(context)!.hourUnit(duration)),
                  ),
                  Expanded(
                    child: _buildDataRow(L10n.of(context)!.serviceForm,
                        mode.getLocalizedLabel(context)),
                  ),
                  Expanded(
                    child: _buildDataRow(
                        L10n.of(context)!.price, formatPrice2(price: order.price),
                        textColor: AppColor.secondary),
                  )
                ],
              ),
              const SizedBox(height: 8),
              if (showExtraDetails) ...[
                _buildContent(L10n.of(context)!.content, content ?? '', isVertical: true),

                if (requirements != null && requirements.trim().isNotEmpty) ...[
                  const SizedBox(height: 16),
                  _buildContent(L10n.of(context)!.require, requirements,
                      isVertical: true,
                      textColor: Colors.red
                  ),
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDataRow(String label, String value, {bool isVertical = false, Color? textColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 12, color: AppColor.paragraph),
          ),
          Text(
            value,
            style: TextStyle(
                fontSize: 13,
                color: textColor ??  AppColor.primary,
                fontWeight: FontWeight.w500
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(String label, String value, {bool isVertical = false, Color? textColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 13, color: AppColor.paragraph),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
                fontSize: 15,
                color: textColor ?? AppColor.primary,
                fontWeight: FontWeight.w500
            ),
          ),
        ],
      ),
    );
  }
}