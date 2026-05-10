import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/mystery_order.dart';
import '../styles/color.dart';
import 'expandable_text_row.dart';

class OrderTextPreview extends StatefulWidget {
  final MysteryOrder order;

  const OrderTextPreview({super.key, required this.order});

  @override
  State<OrderTextPreview> createState() => _OrderTextPreviewState();
}
class _OrderTextPreviewState extends State<OrderTextPreview>
    with TickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    final order = widget.order;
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
          // 申请内容（独立）
          if (order.applicantContent != null &&
              order.applicantContent!.isNotEmpty)
            ExpandableTextRow(
              icon: Icons.description_outlined,
              iconColor: AppColor.primary,
              text: order.applicantContent!,
              textColor: AppColor.paragraph,
            ),

          // 间距（两个都存在）
          if (order.applicantContent != null &&
              order.applicantRequire != null &&
              order.applicantRequire!.isNotEmpty)
            const SizedBox(height: 15),

          // 特殊要求（独立）
          if (order.applicantRequire != null &&
              order.applicantRequire!.isNotEmpty)
            ExpandableTextRow(
              icon: Icons.warning_amber_rounded,
              iconColor: AppColor.secondary,
              label: L10n.of(context)!.require,
              text: order.applicantRequire!,
              textColor: AppColor.secondary,
            ),
        ],
      ),
    );
  }

}
