import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';

import '../../../../config/definition.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/not_completed.dart';
import '../../../../models/order.dart';
import '../../../../models/payment.dart';
import '../../../../models/refund.dart';
import '../../../../models/translation.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../widgets/expandable_label_body_text.dart';
import '../../../../widgets/layout_box.dart';
import '../../widgets/deal_record.dart';
import '../partner_details_screen.dart';

class FailedDealScreen extends StatelessWidget {
  final Order? order;
  final bool isOwner;
  final Payment? payment;
  final Refund? refund;
  final NotCompleted notCompleted;

  /// 浏览他人资料进入：不展示底部订单复述卡片。
  final bool externalProfileVisit;
  const FailedDealScreen({
    super.key,
    this.order,
    required this.isOwner,
    required this.payment,
    required this.notCompleted,
    this.refund,
    this.externalProfileVisit = false,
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
            child: Column(
              children: [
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
                                        partner: order!.finalApplicant!,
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
                                      order!.finalApplicant!.username,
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
                              '${L10n.of(context)!.orderNumber}: ',
                              style: TextStyle(
                                color: AppColor.title,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              order?.dealId ?? payment?.orderId ?? '',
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
                              '${L10n.of(context)!.startTime}: ',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.primary,
                              ),
                            ),
                            Text(
                              '${localTimezone(order!.startTime)}',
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
                                    '${L10n.of(context)!.paymentNumber}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    payment?.orderId ?? '',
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
                                    localTimezone(payment?.paidAt) ?? payment?.paymentTime ?? '',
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
                                        localTimezone(refund?.updatedTime) ?? '',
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
                if (!externalProfileVisit)
                  LayoutBox(
                    title: L10n.of(context)!.dealDetail,
                    titleTrailing: order?.finalApplicant != null && order?.owner != null
                        ? DealCounterpartyHeader(
                      partner: isOwner ? order!.finalApplicant! : order!.owner!,
                      order: order!,
                      isOwner: isOwner,
                      opensProfile: true,
                    )
                        : null,
                    child: order != null
                        ? DealRecord(
                      order: order!,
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
