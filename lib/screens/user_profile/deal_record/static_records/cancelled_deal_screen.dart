import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../config/definition.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/cancellation.dart';
import '../../../../models/order.dart';
import '../../../../models/partner.dart';
import '../../../../models/payment.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../widgets/layout_box.dart';
import '../../widgets/deal_record.dart';
import '../partner_details_screen.dart';

GetIt _getIt = GetIt.instance;

class CancelledDealScreen extends StatelessWidget {
  final Order? order;
  final Payment? payment;
  final Cancellation cancellation;

  /// check whether it is proposed by dealer or doer for appbar title
  final bool proposedByDealer;
  final Function()? onWillPop;
  const CancelledDealScreen({
    super.key,
    required this.order,
    required this.payment,
    required this.cancellation,
    required this.proposedByDealer,
    this.onWillPop,
  });

  @override
  Widget build(BuildContext context) {
    final User user = _getIt.get<User>();
    final Partner cancelUser = cancellation.cancelUser;
    final Partner partner = cancellation.partner;
    final bool isCancelUser = user.id == cancelUser.id;
    return CustomWillPopScope(
      onWillPop: () async {
        onWillPop?.call();
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primary,
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              onWillPop != null ? onWillPop?.call() : Navigator.of(context).pop();
            },
          ),
          title: Text(
            L10n.of(context)!.cancelDeal,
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
                    title: L10n.of(context)!.cancelDeal,
                    child: Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    '${isCancelUser ? L10n.of(context)!.cancelledPartner : L10n.of(context)!.proposer}: ',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColor.primary,
                                    ),
                                  ),
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      minimumSize: const Size(0, 0),
                                    ),
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) => PartnerDetailsScreen(
                                            partner: isCancelUser ? partner : cancelUser,
                                          ),
                                        ),
                                      );
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.person_sharp,
                                          color: AppColor.paragraph,
                                          size: 18,
                                        ),
                                        Text(
                                          isCancelUser ? partner.username : cancelUser.username,
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w400,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  color: AppColor.secondary,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                child: Text(
                                  user.id == cancellation.cancelUser.id
                                      ? L10n.of(context)!.proposeCancelDeal
                                      : L10n.of(context)!.gotCancelled,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.white,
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
                                localTimezone(cancellation.startTime ?? order?.startTime) ?? '',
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
                                '${L10n.of(context)!.cancelTime}: ',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.primary,
                                ),
                              ),
                              Text(
                                localTimezone(cancellation.createTime) ?? '',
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
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Flexible(
                                child: Wrap(
                                  runSpacing: 0,
                                  spacing: 0,
                                  children: [
                                    Text(
                                      '${L10n.of(context)!.reason}: ',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppColor.primary,
                                      ),
                                    ),
                                    for (var reason in cancellation.reasons) ...[
                                      Container(
                                        margin: const EdgeInsets.only(right: 5),
                                        child: Text(
                                          '#${reason.get(AppLocalization.currentLocale!)}',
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
                          Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: '${L10n.of(context)!.detailComment}: ',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColor.primary,
                                  ),
                                ),
                                TextSpan(
                                  text: cancellation.comment ?? L10n.of(context)!.noDetailComment,
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColor.paragraph,
                                  ),
                                ),
                              ],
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
                                if (payment?.refundAmount != null) ...[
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
                                        '\$${payment?.refundAmount}',
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (payment?.refundTxid == null || payment?.refundTime == null) ...[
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
                                          payment?.refundTxid ?? '',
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
                                          localTimezone(payment?.refundTime) ?? '',
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 14,
                                            height: 1.4,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ]
                                ]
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
      ),
    );
  }
}
