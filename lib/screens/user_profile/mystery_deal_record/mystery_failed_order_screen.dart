import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';

import '../../../../config/definition.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/not_completed.dart';
import '../../../../models/translation.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../widgets/expandable_label_body_text.dart';
import '../../../../widgets/layout_box.dart';
import '../../jury/jury_party_progress_entry.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/mystery_not_complete.dart';
import '../../../models/mystery_order.dart';
import '../../../models/mystery_payment.dart';
import '../../../models/refund.dart';
import '../deal_record/partner_details_screen.dart';
import '../widgets/mystery_deal_record.dart';

class MysteryFailedOrderScreen extends StatelessWidget {
  final MysteryOrder? order;
  final bool isOwner;
  final MysteryPayment? payment;
  final MysteryDeal deal;
  final MysteryNotComplete notCompleted;
  final Refund? refund;
  const MysteryFailedOrderScreen({
    super.key,
    this.order,
    required this.isOwner,
    required this.payment,
    required this.notCompleted,
    required this.deal,
    this.refund,
  });

  @override
  Widget build(BuildContext context) {
    final User user = GetIt.instance.get<User>();
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          isOwner ? L10n.of(context)!.postService : L10n.of(context)!.buyService2,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                if (order != null)
                  JuryPartyProgressEntry.mystery(mysteryOrderId: order!.id),
                LayoutBox(
                  title: L10n.of(context)!.failedDeal,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              '${L10n.of(context)!.doer}:',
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
                                        partner: order!.applicant!,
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
                                      order!.applicant!.username,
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
                        const SizedBox(
                          height: 5,
                        ),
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
                              '${localTimezone(order!.createdAt)}',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.paragraph,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 5,
                        ),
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
                        const SizedBox(
                          height: 5,
                        ),
                        Row(
                          children: [
                            Flexible(
                              child: Wrap(
                                runSpacing: 5,
                                // spacing: 5,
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
                        const SizedBox(
                          height: 5,
                        ),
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
                if (user.id == order?.owner?.id) ...[
                  const SizedBox(
                    height: 10,
                  ),
                  LayoutBox(
                    title: L10n.of(context)!.paymentDetails,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                      child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.transactionNumber}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${order?.id ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.paymentNumber}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${payment?.id ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.paymentMethod}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    payment?.paymentMethod ?? '',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.paymentTime}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    payment?.paymentTime ?? '',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                              if (payment?.refundedId != null) ...[
                                const SizedBox(
                                  height: 5,
                                ),
                                Row(
                                  children: [
                                    Text(
                                      '${L10n.of(context)!.refundAmount}: ',
                                      style: TextStyle(
                                        color: AppColor.title,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      formatPrice2(price: refund?.refundAmount??0),
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                                if (refund == null || refund?.refundStatus != 'succeeded') ...[
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        L10n.of(context)!.refundTip,
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ] else ...[
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        '${L10n.of(context)!.refundId}: ',
                                        style: TextStyle(
                                          color: AppColor.title,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        refund?.refundNo ?? '',
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Row(
                                    children: [
                                      Text(
                                        '${L10n.of(context)!.refundTime}: ',
                                        style: TextStyle(
                                          color: AppColor.title,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        localTimezone(refund?.createdTime) ?? '',
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                ]
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const SizedBox(
                  height: 10,
                ),
                LayoutBox(
                  title: L10n.of(context)!.dealDetail,
                  child: order != null
                      ? MysteryDealRecord(
                    deal: deal,
                    disableDate: true,
                  )
                      : Container(),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
