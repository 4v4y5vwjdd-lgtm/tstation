import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:material_dialogs/dialogs.dart';

import '../../../../l10n/l10n.dart';
import '../../../../models/order.dart';
import '../../../../models/partner.dart';
import '../../../../models/payment.dart';
import '../../../../models/review.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/toast.dart';
import '../../../../widgets/screen/view_order_screen.dart';
import '../../widgets/deal_record.dart';
import '../../widgets/rating_bar.dart';
import '../partner_details_screen.dart';

GetIt _getIt = GetIt.instance;

class CompletedDealScreen extends StatelessWidget {
  final Order order;
  final Partner partner;
  final Partner? redirectTarget;
  final Review? review;
  final Payment? payment;
  final bool enablePaymentDetails;
  const CompletedDealScreen({
    super.key,
    required this.order,
    required this.partner,
    this.redirectTarget,
    required this.review,
    required this.payment,
    this.enablePaymentDetails = true,
  });

  @override
  Widget build(BuildContext context) {
    final User user = _getIt.get<User>();
    bool isOwner = user.id == order.ownerId;
    bool isPartnerOwner = partner.id == order.ownerId;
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
          !enablePaymentDetails
              ? isPartnerOwner
                  ? L10n.of(context)!.postRatings
                  : L10n.of(context)!.doRatings
              : isOwner
                  ? L10n.of(context)!.postRatings
                  : L10n.of(context)!.doRatings,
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
                              L10n.of(context)!.completedDeal,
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
                                  '${L10n.of(context)!.transactionNumber}: ${order.id}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${L10n.of(context)!.createdAt}: ${localTimezone(order.createTime)}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                if (enablePaymentDetails) ...[
                                  Text(
                                    '${isOwner ? L10n.of(context)!.paymentNumber : L10n.of(context)!.receiveNumber}: ${payment?.id ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    isOwner
                                        ? '${L10n.of(context)!.paymentMethod}: ${payment?.paymentMethod ?? ''}'
                                        : '${L10n.of(context)!.receiveMethod}: ${payment?.receiveMethod ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    isOwner
                                        ? '${L10n.of(context)!.paymentTime}: ${payment?.paymentTime ?? ''}'
                                        : '${L10n.of(context)!.receiveTime}: ${payment?.finishTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${isOwner ? L10n.of(context)!.finishTime : L10n.of(context)!.finishTime}: ${payment?.finishTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                ] else ...[
                                  Text(
                                    '${L10n.of(context)!.startTime}: ${payment?.paymentTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${L10n.of(context)!.finishTime}: ${payment?.finishTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                                Text(
                                  '${L10n.of(context)!.confirmTime}: ${payment?.confirmTime ?? ''}',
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
                        child: DealRecord(
                          order: order,
                          disableDate: true,
                          onTap: () async {
                            if ((await Connectivity().checkConnectivity()) != ConnectivityResult.none &&
                                context.mounted) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ViewOrderScreen(
                                    order: order,
                                  ),
                                ),
                              );
                            } else {
                              AppToast.alert(L10n.of(context)!.noConnection);
                            }
                          },
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Container(
                  width: MediaQuery.of(context).size.width,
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
                              L10n.of(context)!.receivedRatings,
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
                      review?.rating == null
                          ? SizedBox(
                              height: 200,
                              child: Center(
                                child: Text(
                                  isOwner
                                      ? '${L10n.of(context)!.waitFor}${L10n.of(context)!.doerReview}...'
                                      : '${L10n.of(context)!.waitFor}${L10n.of(context)!.dealerReview}...',
                                  style: const TextStyle(color: AppColor.primary),
                                ),
                              ),
                            )
                          : SizedBox(
                              width: MediaQuery.of(context).size.width * 0.55,
                              child: Padding(
                                padding: const EdgeInsets.symmetric(vertical: 5),
                                child: Column(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(10.0),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Image.asset(
                                            review?.rating == 'good'
                                                ? 'assets/images/btn/king.png'
                                                : review?.rating == 'mid'
                                                    ? 'assets/images/btn/pro.png'
                                                    : 'assets/images/btn/new.png',
                                            height: 35,
                                          ),
                                          Text(
                                            review?.rating == 'good'
                                                ? L10n.of(context)!.good
                                                : review?.rating == 'mid'
                                                    ? L10n.of(context)!.mid
                                                    : L10n.of(context)!.bad,
                                            style: const TextStyle(
                                              color: AppColor.primary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            !enablePaymentDetails
                                                ? isPartnerOwner
                                                    ? '${L10n.of(context)!.doer}: '
                                                    : '${L10n.of(context)!.dealer}: '
                                                : isOwner
                                                    ? '${L10n.of(context)!.doer}: '
                                                    : '${L10n.of(context)!.dealer}: ',
                                            style: const TextStyle(
                                              color: AppColor.primary,
                                              fontSize: 13,
                                            ),
                                          ),
                                          const SizedBox(
                                            width: 5,
                                          ),
                                          SizedBox(
                                            height: 26,
                                            child: OutlinedButton(
                                              onPressed: () {
                                                Navigator.of(context).push(
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        PartnerDetailsScreen(partner: redirectTarget ?? partner),
                                                  ),
                                                );
                                              },
                                              style: OutlinedButton.styleFrom(
                                                  padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 5.0),
                                                  minimumSize: const Size(0, 0),
                                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                  side: const BorderSide(
                                                    color: AppColor.primary,
                                                  )),
                                              child: Text(
                                                redirectTarget?.username ?? partner.username,
                                                style: const TextStyle(
                                                  color: AppColor.primary,
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 6.0),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            '${L10n.of(context)!.rComment}: ',
                                            style: const TextStyle(
                                              color: AppColor.primary,
                                              fontSize: 13,
                                            ),
                                            strutStyle: const StrutStyle(
                                              height: 1.5,
                                            ),
                                          ),
                                          const SizedBox(
                                            width: 5,
                                          ),
                                          Container(
                                            constraints: BoxConstraints(
                                              maxWidth: MediaQuery.of(context).size.width * 0.45,
                                            ),
                                            child: GestureDetector(
                                              onTap: () {
                                                Dialogs.materialDialog(
                                                  context: context,
                                                  customView: Padding(
                                                    padding: const EdgeInsets.fromLTRB(15, 20, 15, 0),
                                                    child: Column(
                                                      children: [
                                                        Text(
                                                          L10n.of(context)!.rComment,
                                                          style: const TextStyle(
                                                            color: AppColor.primary,
                                                            fontSize: 18,
                                                          ),
                                                        ),
                                                        const Divider(
                                                          thickness: 1.2,
                                                          color: AppColor.secondary,
                                                        ),
                                                        const SizedBox(
                                                          height: 10,
                                                        ),
                                                        Text(review?.description ?? L10n.of(context)!.noRComment),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              },
                                              child: Text(
                                                review?.description ?? L10n.of(context)!.noRComment,
                                                style: TextStyle(
                                                  color: AppColor.paragraph,
                                                  fontSize: 13,
                                                ),
                                                maxLines: 5,
                                                overflow: TextOverflow.ellipsis,
                                                strutStyle: const StrutStyle(
                                                  height: 1.5,
                                                ),
                                              ),
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                    TextRatingBar(
                                      text: '付款速度: ',
                                      initialValue: review?.criteria![0].toString(),
                                      appendText: review?.criteria![0].toStringAsFixed(1),
                                    ),
                                    TextRatingBar(
                                      text: '態度友善: ',
                                      initialValue: review?.criteria![1].toString(),
                                      appendText: review?.criteria![1].toStringAsFixed(1),
                                    ),
                                    TextRatingBar(
                                      text: '描述相符: ',
                                      initialValue: review?.criteria![2].toString(),
                                      appendText: review?.criteria![2].toStringAsFixed(1),
                                    ),
                                    TextRatingBar(
                                      text: '合作順利: ',
                                      initialValue: review?.criteria![3].toString(),
                                      appendText: review?.criteria![3].toStringAsFixed(1),
                                    ),
                                  ],
                                ),
                              ),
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
