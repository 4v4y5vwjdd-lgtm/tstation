import 'package:flutter/material.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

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
  final VoidFutureCallBack? onContact;
  final List<Widget>? actions;

  const MysteryApplicantCard({
    super.key,
    required this.applicant,
    this.onTap,
    this.onContact,
    this.actions,
    this.isMystery = false,
  });
  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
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
                        /*const SizedBox(height: 6),
                        Row(
                          children: [
                            _buildScoreItem(L10n.of(context)!.good, countEstimate(applicant.partner.scores?['accept']['good'])),
                            const SizedBox(width: 12),
                            _buildScoreItem(L10n.of(context)!.mid, countEstimate(applicant.partner.scores?['accept']['mid'])),
                            const SizedBox(width: 12),
                            _buildScoreItem(L10n.of(context)!.bad, countEstimate(applicant.partner.scores?['accept']['bad'])),
                          ],
                        ),*/
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        timeAgoDisplay(DateTime.fromMillisecondsSinceEpoch(applicant.partner.applyTimestamp! * 1000)),
                        style: TextStyle(color: AppColor.paragraph, fontSize: 11),
                      ),
                      // if (!isMystery) ...[
                      //   const SizedBox(height: 4),
                      //   Row(children: [
                      //     FilledButton(
                      //       onPressed: onContact,
                      //       style: FilledButton.styleFrom(
                      //         backgroundColor: AppColor.primary,
                      //         foregroundColor: Colors.white,
                      //         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      //         minimumSize: Size.zero,
                      //         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      //         shape: RoundedRectangleBorder(
                      //           borderRadius: BorderRadius.circular(6),
                      //         ),
                      //       ),
                      //       child: Text(
                      //         L10n.of(context)!.contact2,
                      //         style:  TextStyle(
                      //             fontSize: 12,
                      //             fontWeight: FontWeight.w600,
                      //             color: Colors.white
                      //         ),
                      //       ),
                      //     ),
                      //     const SizedBox(width: 4,),
                      //     FilledButton(
                      //       onPressed: onTap,
                      //       style: FilledButton.styleFrom(
                      //         backgroundColor: AppColor.error,
                      //         foregroundColor: Colors.white,
                      //         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      //         minimumSize: Size.zero,
                      //         tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      //         shape: RoundedRectangleBorder(
                      //           borderRadius: BorderRadius.circular(6),
                      //         ),
                      //       ),
                      //       child: Text(
                      //         L10n.of(context)!.details,
                      //         style: const TextStyle(
                      //           fontSize: 12,
                      //           fontWeight: FontWeight.w600,
                      //         ),
                      //       ),
                      //     ),
                      //   ],)
                      // ],
                    ],
                  ),
                ],
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  SizedBox(
                    child: _buildDataVerticalItem(
                      L10n.of(context)!.price,
                      formatPrice2(price: applicant.order.price),
                      color: AppColor.secondary,
                      fontSize: 16,
                    ),
                  ),
                  if (actions != null &&
                      (actions!.length > 1)) ...[
                    const SizedBox(height: 4),

                    SizedBox(
                      child: Wrap(
                        alignment: WrapAlignment.end,
                        spacing: 10,
                        runSpacing: 8,
                        children: [

                          /*if (isMystery)*/ ...actions!,
                        ],
                      ),
                    ),
                  ]
                ],
              ),
              // if (isMystery) ...[
              //
              // ],
              if(!isMystery)...[
                const Divider(height: 22),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          _buildDataVerticalItem(L10n.of(context)!.servicePeoples, L10n.of(context)!.personUnit(applicant.order.applicantCount)),
                          const SizedBox(width: 10),
                          _buildDataVerticalItem(L10n.of(context)!.serviceDuration, L10n.of(context)!.hourUnit(applicant.order.applicantTime)),
                          const SizedBox(width: 10),
                          Flexible(
                            child: _buildDataVerticalItem(
                              L10n.of(context)!.serviceForm,
                              applicant.order.serviceName ?? ServiceType.fromId(applicant.order.serviceType).getLocalizedLabel(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    /*const SizedBox(width: 8),
                    _buildDataVerticalItem(
                      L10n.of(context)!.price,
                      formatPrice2(price: applicant.order.price),
                      color: AppColor.secondary,
                      fontSize: 16,
                    ),*/
                  ],
                ),
                const SizedBox(height: 3),
                if (applicant.order.applicantContent != null)
                  _buildLongTextItem(L10n.of(context)!.content, applicant.order.applicantContent!),
                if (applicant.order.applicantRequire != null)
                  Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: _buildLongTextItem(L10n.of(context)!.require, applicant.order.applicantRequire!),
                  ),
              ],

            ],
          ),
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

  Widget _buildLongTextItem(String label, String content) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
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