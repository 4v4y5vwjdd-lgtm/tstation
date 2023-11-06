import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:provider/provider.dart';

import '../../../../enums/network_status.dart';
import '../../../../models/order.dart';
import '../../../../models/partner.dart';
import '../../../../models/payment.dart';
import '../../../../models/review.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/network.dart';
import '../../../../widgets/network_aware.dart';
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
                  ? '發DEAL評級'
                  : '做DEAL評級'
              : isOwner
                  ? '發DEAL評級'
                  : '做DEAL評級',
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
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text(
                              '任務完成',
                              style: TextStyle(
                                fontSize: 18,
                                color: AppColor.primary,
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
                                  '交易編號: ${order.id}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '創建時間: ${localTimezone(order.createTime)}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                if (enablePaymentDetails) ...[
                                  Text(
                                    '${isOwner ? '付款' : '收款'}編號: ${payment?.id ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    isOwner
                                        ? '付款方式: ${payment?.paymentMethod ?? ''}'
                                        : '收款方式: ${payment?.receiveMethod ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    isOwner
                                        ? '付款時間: ${payment?.paymentTime ?? ''}'
                                        : '收款時間: ${payment?.finishTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${isOwner ? '做者完成' : '完成時間'}: ${payment?.finishTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                ] else ...[
                                  Text(
                                    '開始時間: ${payment?.paymentTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '完成時間: ${payment?.finishTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                                Text(
                                  '確認時間: ${payment?.confirmTime ?? ''}',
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
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          '任務資料',
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColor.primary,
                          ),
                        ),
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.9,
                        height: 1.2,
                        color: AppColor.secondary,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: StreamProvider<NetworkStatus>(
                          create: (context) => NetworkStatusService().networkStatusController.stream,
                          initialData: NetworkStatus.online,
                          child: NetworkAware(
                            onlineChild: DealRecord(
                              order: order,
                              disableDate: true,
                              onTap: () {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => ViewOrderScreen(
                                      order: order,
                                    ),
                                  ),
                                );
                              },
                            ),
                            offlineChild: const SizedBox(
                              height: 100,
                              child: Center(
                                child: CircularProgressIndicator.adaptive(),
                              ),
                            ),
                          ),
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
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          '獲得評價',
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColor.primary,
                          ),
                        ),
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
                                  isOwner ? '等待做DEAL者評價...' : '等待發DEAL者評價...',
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
                                                ? '好評'
                                                : review?.rating == 'mid'
                                                    ? '中評'
                                                    : '差評',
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
                                                    ? '做者: '
                                                    : '發者: '
                                                : isOwner
                                                    ? '做者: '
                                                    : '發者: ',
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
                                          const Text(
                                            '評語: ',
                                            style: TextStyle(
                                              color: AppColor.primary,
                                              fontSize: 13,
                                            ),
                                            strutStyle: StrutStyle(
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
                                                        const Text(
                                                          '評語',
                                                          style: TextStyle(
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
                                                        Text(review?.description ?? '沒有評語'),
                                                      ],
                                                    ),
                                                  ),
                                                );
                                              },
                                              child: Text(
                                                review?.description ?? '沒有評語',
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
