import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../config/definition.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/order.dart';
import '../../../../models/partner.dart';
import '../../../../models/payment.dart';
import '../../../../models/translation.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/toast.dart';
import '../../../../widgets/screen/view_order_screen.dart';
import '../../widgets/deal_record.dart';
import '../partner_details_screen.dart';

GetIt _getIt = GetIt.instance;

class CancelledDealScreen extends StatelessWidget {
  final Order? order;
  final Partner dealer;
  final Partner doer;
  final Payment? payment;
  final Map<String, dynamic> replyDetails;
  final bool enablePaymentDetails;
  const CancelledDealScreen({
    super.key,
    required this.order,
    required this.payment,
    required this.replyDetails,
    required this.dealer,
    required this.doer,
    this.enablePaymentDetails = true,
  });

  @override
  Widget build(BuildContext context) {
    final User user = _getIt.get<User>();
    bool isOwner = user.id == order?.ownerId;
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
          L10n.of(context)!.postDeal,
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
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color.fromRGBO(255, 255, 255, 1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.18),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              L10n.of(context)!.cancelDeal,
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
                      SizedBox(
                        width: MediaQuery.of(context).size.width,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${L10n.of(context)!.transactionNumber}: ${order?.id}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${L10n.of(context)!.createdAt}: ${order != null ? localTimezone(order!.createTime) : ''}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                if (isOwner && enablePaymentDetails) ...[
                                  Text(
                                    '${L10n.of(context)!.paymentNumber}: ${payment?.id ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${L10n.of(context)!.paymentMethod}: ${payment?.paymentMethod ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${L10n.of(context)!.paymentTime}: ${payment?.paymentTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                                Text(
                                  '${L10n.of(context)!.cancelDeal}: ${localTimezone(DateTime.parse(replyDetails['created_at']))}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${L10n.of(context)!.proposeCancelDeal}: ${replyDetails['cancel_user_id'] == dealer.id ? L10n.of(context)!.dealer : L10n.of(context)!.doer}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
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
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color.fromRGBO(255, 255, 255, 1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.18),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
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
                const SizedBox(
                  height: 10,
                ),
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color.fromRGBO(255, 255, 255, 1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.18),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8.0),
                            child: Text(
                              L10n.of(context)!.cancelReasons,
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
                      SizedBox(
                        width: MediaQuery.of(context).size.width,
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Row(
                        children: [
                          Text(
                            '${L10n.of(context)!.proposedBy(replyDetails['cancel_user_id'] == dealer.id ? L10n.of(context)!.dealer : L10n.of(context)!.doer)}: ',
                            style: const TextStyle(
                              color: AppColor.primary,
                              fontSize: 14,
                            ),
                          ),
                          SizedBox(
                            height: 26,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 5.0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                minimumSize: const Size(0, 0),
                                side: const BorderSide(
                                  color: AppColor.primary,
                                ),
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
                              child: Text(
                                replyDetails['cancel_user_id'] == dealer.id ? dealer.username : doer.username,
                                style: const TextStyle(
                                  color: AppColor.primary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Text(
                        '${L10n.of(context)!.reason}: ',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColor.primary,
                        ),
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width,
                        child: Wrap(
                          runSpacing: 5,
                          spacing: 5,
                          children: [
                            for (var reason in replyDetails['reasons']) ...[
                              Text(
                                '#${Translation.fromFieldName('name', reason).get(AppLocalization.currentLocale!)}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.paragraph,
                                ),
                              ),
                            ]
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Text(
                        '${L10n.of(context)!.detailComment}: ',
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColor.primary,
                        ),
                      ),
                      Text(
                        replyDetails['comment'] ?? L10n.of(context)!.noDetailComment,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColor.paragraph,
                        ),
                      ),
                      const SizedBox(
                        height: 20,
                      ),
                      Row(
                        children: [
                          Text(
                            '${L10n.of(context)!.response} (${replyDetails['cancel_user_id'] == dealer.id ? L10n.of(context)!.doer : L10n.of(context)!.dealer}): ',
                            style: const TextStyle(
                              color: AppColor.primary,
                              fontSize: 14,
                            ),
                          ),
                          SizedBox(
                            height: 26,
                            child: OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 5.0),
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                minimumSize: const Size(0, 0),
                                side: const BorderSide(
                                  color: AppColor.primary,
                                ),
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
                              child: Text(
                                replyDetails['cancel_user_id'] == dealer.id ? doer.username : dealer.username,
                                style: const TextStyle(
                                  color: AppColor.primary,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Text(
                        '${L10n.of(context)!.response}: ',
                        style: const TextStyle(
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
                      const SizedBox(
                        height: 10,
                      ),
                      Text(
                        '${L10n.of(context)!.detailResponse}: ',
                        style: const TextStyle(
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
        ),
      ),
    );
  }
}
