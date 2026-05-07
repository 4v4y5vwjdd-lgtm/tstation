import 'package:flutter/material.dart';

import '../enums/service_type.dart';
import '../l10n/l10n.dart';
import '../models/mystery_applicant.dart';
import '../styles/color.dart';
import '../utils/misc.dart';
import '../utils/package.dart';

class MysteryApplicantCard extends StatelessWidget{

  final MysteryApplicant applicant;
  final bool isMystery;
  final VoidCallback? onTap;
  final List<Widget>? actions;

  const MysteryApplicantCard({
    super.key,
    required this.applicant,
    this.onTap,
    this.actions,
    this.isMystery = false,
  });
  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(color: Colors.black.withValues(alpha: 0.02), blurRadius: 8, offset: const Offset(0, 2)),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.person, size: 20, color: AppColor.primary),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              applicant.partner.username,
                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          _buildScoreItem(L10n.of(context)!.good, countEstimate(applicant.partner.scores?['accept']['good'])),
                          const SizedBox(width: 12),
                          _buildScoreItem(L10n.of(context)!.mid, countEstimate(applicant.partner.scores?['accept']['mid'])),
                          const SizedBox(width: 12),
                          _buildScoreItem(L10n.of(context)!.bad, countEstimate(applicant.partner.scores?['accept']['bad'])),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 6),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          timeAgoDisplay(DateTime.fromMillisecondsSinceEpoch(applicant.partner.applyTimestamp! * 1000)),
                          style: TextStyle(color: AppColor.paragraph, fontSize: 11),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          L10n.of(context)!.details,
                          style: TextStyle(
                            color: AppColor.error,
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        Icon(
                          Icons.chevron_right,
                          size: 18,
                          color: AppColor.error,
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    _buildDataVerticalItem(
                      L10n.of(context)!.price,
                      formatPrice2(price: applicant.order.price),
                      color: AppColor.secondary,
                      fontSize: 16,
                    ),
                  ],
                ),
              ],
            ),
            if(!isMystery)...[
              const Divider(height: 30),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _buildDataVerticalItem(L10n.of(context)!.servicePeoples, L10n.of(context)!.personUnit(applicant.order.applicantCount)),
                  _buildDataVerticalItem(L10n.of(context)!.serviceDuration, L10n.of(context)!.hourUnit(applicant.order.applicantTime)),
                  _buildDataVerticalItem(L10n.of(context)!.serviceForm,
                      ServiceType.fromId(applicant.order.serviceType).getLocalizedLabel(context)),
                ],
              ),
              const SizedBox(height: 16),
              if (applicant.order.applicantContent != null)
                _buildLongTextItem(L10n.of(context)!.content, applicant.order.applicantContent!),
              if (applicant.order.applicantRequire != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: _buildLongTextItem(L10n.of(context)!.require, applicant.order.applicantRequire!),
                ),
            ],
            const SizedBox(height: 16),
            // 操作按钮
            if(actions != null)...[
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Wrap(
                    spacing: 10, // 水平间距
                    runSpacing: 0,
                    children: actions!,
                  ),
                ],
              )
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildDataVerticalItem(String title, String value, {Color? color, double? fontSize,}) {
    return Row(
      children: [
        // 上方文字描述
        Text(
          title,
          style: TextStyle(
            color: AppColor.paragraph.withValues(alpha: 0.6),
            fontSize: 11,
          ),
        ),
        const SizedBox(width: 4),
        // 下方具体数值
        Text(
          value,
          style: TextStyle(
            color: color ?? AppColor.primary,
            fontSize: fontSize ?? 14,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  // 内容/要求
  Widget _buildLongTextItem(String label, String content) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('$label: ', style: TextStyle(color: AppColor.paragraph, fontSize: 13, fontWeight: FontWeight.w500)),
        Expanded(
          child: Text(
            content,
            style: const TextStyle(color: Colors.black87, fontSize: 13),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  // 评分项
  Widget _buildScoreItem(String label, String value) {
    return Row(
      children: [
        Text(label, style: TextStyle(fontSize: 12, color: AppColor.paragraph)),
        const SizedBox(width: 2),
        Text(value, style: TextStyle(fontSize: 12, color: AppColor.primary, fontWeight: FontWeight.bold)),
      ],
    );
  }
}