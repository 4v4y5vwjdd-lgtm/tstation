import 'package:flutter/material.dart';

import '../../../enums/service_type.dart';
import '../../../l10n/l10n.dart';

class MysteryOrderDetailCard extends StatelessWidget {
  final String title;
  final int participants;
  final int duration;
  final ServiceType mode;
  final String? content;       // 内容
  final String? requirements; // 特殊要求
  final bool showExtraDetails; // 统一控制内容和特殊要求的展示

  const MysteryOrderDetailCard({
    super.key,
    required this.title,
    required this.participants,
    required this.duration,
    required this.mode,
    required this.content,
    required this.requirements,
    this.showExtraDetails = true,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. 标题
            Text(
              title,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: _buildDataRow('人数', L10n.of(context)!.personUnit(participants)),),
                Expanded(child: _buildDataRow('时长', L10n.of(context)!.hourUnit(duration)),),
                Expanded(child: _buildDataRow('模式', mode.getLocalizedLabel(context)),)
              ],
            ),

            // 3. 内容详情 & 特殊要求 (统一控制)
            if (showExtraDetails) ...[
              const Divider(height: 32),

              // 内容 (设定为不为空)
              _buildDataRow('内容', content ?? '', isVertical: true),

              // 特殊要求 (判断是否为空)
              if (requirements != null && requirements!.trim().isNotEmpty) ...[
                const SizedBox(height: 16),
                _buildDataRow('特殊要求', requirements!,
                    isVertical: true,
                    textColor: Colors.red
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDataRow(String label, String value, {bool isVertical = false, Color? textColor}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 13, color: Colors.grey[500]),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
                fontSize: 15,
                color: textColor ?? Colors.black87,
                fontWeight: FontWeight.w500
            ),
          ),
        ],
      ),
    );
  }
}