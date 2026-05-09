import 'package:flutter/material.dart';

import '../../../../config/definition.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/translation.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../widgets/expandable_label_body_text.dart';
import '../../../../widgets/layout_box.dart';
import '../../../models/mystery_not_complete.dart';
import '../../../models/mystery_order.dart';
import '../deal_record/partner_details_screen.dart';

/// 他人资料页：仅展示订单失败摘要（不含付款详情、订单资料）。
class MysteryFailedReviewPublicScreen extends StatelessWidget {
  final MysteryOrder order;
  final MysteryNotComplete notCompleted;

  const MysteryFailedReviewPublicScreen({
    super.key,
    required this.order,
    required this.notCompleted,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          L10n.of(context)!.orderContent,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: LayoutBox(
              title: L10n.of(context)!.failedOrder,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        Text(
                          '${L10n.of(context)!.dealer}:',
                          style: TextStyle(
                            color: AppColor.primary,
                            fontSize: 14,
                          ),
                        ),
                        SizedBox(
                          height: 26,
                          child: TextButton(
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => PartnerDetailsScreen(
                                    partner: order.applicant!,
                                  ),
                                ),
                              );
                            },
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(horizontal: 5.0),
                              minimumSize: const Size(0, 0),
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.person_sharp,
                                  color: AppColor.paragraph,
                                  size: 18,
                                ),
                                Text(
                                  order.applicant!.username,
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Text(
                          '${L10n.of(context)!.startTime}: ',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.primary,
                          ),
                        ),
                        Text(
                          '${localTimezone(order.startAt)}',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Text(
                          '${L10n.of(context)!.failedTime}: ',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.primary,
                          ),
                        ),
                        Text(
                          '${localTimezone(notCompleted.updateTime)}',
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        Flexible(
                          child: Wrap(
                            runSpacing: 5,
                            children: [
                              Text(
                                '${L10n.of(context)!.proposedReasons}: ',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.primary,
                                ),
                              ),
                              for (var reason in notCompleted.reasons) ...[
                                Container(
                                  margin: const EdgeInsets.only(right: 5),
                                  child: Text(
                                    '#${Translation.fromFieldName('name', reason).get(AppLocalization.currentLocale!)}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColor.paragraph,
                                    ),
                                  ),
                                ),
                              ]
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 5),
                    ExpandableLabelBodyText(
                      label: '${L10n.of(context)!.detailComment}: ',
                      body: notCompleted.comment ??
                          L10n.of(context)!.noDetailComment,
                      labelStyle: TextStyle(
                        fontSize: 14,
                        color: AppColor.primary,
                      ),
                      bodyStyle: TextStyle(
                        fontSize: 14,
                        color: AppColor.paragraph,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
