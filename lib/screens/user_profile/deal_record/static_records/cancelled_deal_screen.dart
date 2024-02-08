import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../../../../config/definition.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/order.dart';
import '../../../../models/partner.dart';
import '../../../../models/payment.dart';
import '../../../../models/translation.dart';
import '../../../../styles/box_decoration.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/toast.dart';
import '../../../../widgets/screen/view_order_screen.dart';
import '../../widgets/deal_record.dart';
import '../partner_details_screen.dart';

class CancelledDealScreen extends StatelessWidget {
  final Order? order;
  final Partner dealer;
  final Partner doer;
  final Payment? payment;
  final Map<String, dynamic> replyDetails;
  final bool enablePaymentDetails;
  final bool isPost;
  const CancelledDealScreen({
    super.key,
    required this.order,
    required this.payment,
    required this.replyDetails,
    required this.dealer,
    required this.doer,
    this.enablePaymentDetails = true,
    required this.isPost,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          isPost ? L10n.of(context)!.postDeal : L10n.of(context)!.doDeal,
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
                // Container(
                //   decoration: roundedBoxWithShadow,
                //   child: Column(
                //     children: [
                //       Row(
                //         children: [
                //           Padding(
                //             padding: const EdgeInsets.all(8.0),
                //             child: Text(
                //               L10n.of(context)!.cancelDeal,
                //               style: const TextStyle(
                //                 fontSize: 18,
                //                 color: Colors.black,
                //               ),
                //             ),
                //           ),
                //         ],
                //       ),
                //       Container(
                //         width: MediaQuery.of(context).size.width * 0.9,
                //         height: 1.2,
                //         color: AppColor.secondary,
                //       ),
                //       SizedBox(
                //         width: MediaQuery.of(context).size.width,
                //       ),
                //       Padding(
                //         padding: const EdgeInsets.all(10),
                //         child: Row(
                //           children: [
                //             Column(
                //               crossAxisAlignment: CrossAxisAlignment.start,
                //               children: [
                //                 Text(
                //                   '${L10n.of(context)!.transactionNumber}: ${order?.id}',
                //                   style: TextStyle(
                //                     color: AppColor.paragraph,
                //                     fontSize: 14,
                //                   ),
                //                 ),
                //                 Text(
                //                   '${L10n.of(context)!.createdAt}: ${order != null ? localTimezone(order!.createTime) : ''}',
                //                   style: TextStyle(
                //                     color: AppColor.paragraph,
                //                     fontSize: 14,
                //                   ),
                //                 ),
                //                 if (isOwner && enablePaymentDetails) ...[
                //                   Text(
                //                     '${L10n.of(context)!.paymentNumber}: ${payment?.id ?? ''}',
                //                     style: TextStyle(
                //                       color: AppColor.paragraph,
                //                       fontSize: 14,
                //                     ),
                //                   ),
                //                   Text(
                //                     '${L10n.of(context)!.paymentMethod}: ${payment?.paymentMethod ?? ''}',
                //                     style: TextStyle(
                //                       color: AppColor.paragraph,
                //                       fontSize: 14,
                //                     ),
                //                   ),
                //                   Text(
                //                     '${L10n.of(context)!.paymentTime}: ${payment?.paymentTime ?? ''}',
                //                     style: TextStyle(
                //                       color: AppColor.paragraph,
                //                       fontSize: 14,
                //                     ),
                //                   ),
                //                 ],
                //                 Text(
                //                   '${L10n.of(context)!.proposeCancelDeal}: ${replyDetails['cancel_user_id'] == dealer.id ? L10n.of(context)!.dealer : L10n.of(context)!.doer}',
                //                   style: TextStyle(
                //                     color: AppColor.paragraph,
                //                     fontSize: 14,
                //                   ),
                //                 ),
                //               ],
                //             ),
                //           ],
                //         ),
                //       ),
                //     ],
                //   ),
                // ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: roundedBoxWithShadow,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Text(
                              L10n.of(context)!.cancelDeal,
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.black,
                              ),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: Text(
                              localTimezone(DateTime.parse(replyDetails['created_at'])).toString(),
                              style: TextStyle(
                                color: AppColor.paragraph,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.9,
                        height: 1.2,
                        color: AppColor.secondary,
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Text(
                        L10n.of(context)!.proposedBy,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Row(
                        children: [
                          Text(
                            '${replyDetails['cancel_user_id'] == dealer.id ? L10n.of(context)!.dealer2 : L10n.of(context)!.doer2}: ',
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
                                    partner: replyDetails['cancel_user_id'] == dealer.id ? dealer : doer,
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
                                  replyDetails['cancel_user_id'] == dealer.id ? dealer.username : doer.username,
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
                      const SizedBox(
                        height: 10,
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
                                for (var reason in replyDetails['reasons']) ...[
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
                        height: 10,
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
                              text: replyDetails['comment'] ?? L10n.of(context)!.noDetailComment,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.paragraph,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Divider(
                        color: AppColor.paragraph.withOpacity(0.5),
                      ),
                      Text(
                        L10n.of(context)!.response,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Row(
                        children: [
                          Text(
                            '${replyDetails['cancel_user_id'] == dealer.id ? L10n.of(context)!.doer2 : L10n.of(context)!.dealer2}: ',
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
                                    partner: replyDetails['cancel_user_id'] == dealer.id ? doer : dealer,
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
                                  replyDetails['cancel_user_id'] == dealer.id ? doer.username : dealer.username,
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
                      const SizedBox(
                        height: 10,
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
                                  '${L10n.of(context)!.response}: ',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColor.primary,
                                  ),
                                ),
                                Text(
                                  replyDetails['agree'] == null
                                      ? L10n.of(context)!.waitForRespond(
                                          replyDetails['cancel_user_id'] == dealer.id
                                              ? L10n.of(context)!.doer
                                              : L10n.of(context)!.dealer,
                                        )
                                      : replyDetails['agree'] == 0
                                          ? '#${L10n.of(context)!.disagree}'
                                          : '#${L10n.of(context)!.agree}',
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
                      const SizedBox(
                        height: 10,
                      ),
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: '${L10n.of(context)!.detailResponse}: ',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.primary,
                              ),
                            ),
                            TextSpan(
                              text: replyDetails['agree'] == null
                                  ? L10n.of(context)!.waitForRespond(
                                      replyDetails['cancel_user_id'] == dealer.id
                                          ? L10n.of(context)!.doer
                                          : L10n.of(context)!.dealer,
                                    )
                                  : replyDetails['response'] ?? L10n.of(context)!.noDetailResponse,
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
                const SizedBox(
                  height: 10,
                ),
                Container(
                  decoration: roundedBoxWithShadow,
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              L10n.of(context)!.dealDetail,
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.9,
                        height: 1.2,
                        color: AppColor.secondary,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: order != null
                            ? DealRecord(
                                order: order!,
                                disableDate: true,
                                onTap: () async {
                                  if ((await Connectivity().checkConnectivity()) != ConnectivityResult.none &&
                                      context.mounted) {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => ViewOrderScreen(
                                          order: order!,
                                        ),
                                      ),
                                    );
                                  } else {
                                    AppToast.alert(L10n.of(context)!.noConnection);
                                  }
                                },
                              )
                            : Container(),
                      )
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
