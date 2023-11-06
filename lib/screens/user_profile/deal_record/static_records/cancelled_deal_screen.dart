import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';

import '../../../../enums/network_status.dart';
import '../../../../models/order.dart';
import '../../../../models/partner.dart';
import '../../../../models/payment.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/network.dart';
import '../../../../widgets/network_aware.dart';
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
        title: const Text(
          '發DEAL内容',
          style: TextStyle(fontSize: 18.0, color: Colors.white),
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
                              '取消合作',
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
                                  '交易編號: ${order?.id}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '創建時間: ${order != null ? localTimezone(order!.createTime) : ''}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                if (isOwner && enablePaymentDetails) ...[
                                  Text(
                                    '付款編號: ${payment?.id ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '付款方式: ${payment?.paymentMethod ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '付款時間: ${payment?.paymentTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                                Text(
                                  '取消合作: ${localTimezone(DateTime.parse(replyDetails['created_at']))}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '提出取消: ${replyDetails['cancel_user_id'] == dealer.id ? '發者' : '做者'}',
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
                        child: order != null
                            ? StreamProvider<NetworkStatus>(
                                create: (context) => NetworkStatusService().networkStatusController.stream,
                                initialData: NetworkStatus.online,
                                child: NetworkAware(
                                  onlineChild: DealRecord(
                                    order: order!,
                                    disableDate: true,
                                    onTap: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) => ViewOrderScreen(
                                            order: order!,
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
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text(
                              '取消原因',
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
                      const SizedBox(
                        height: 10,
                      ),
                      Row(
                        children: [
                          Text(
                            '提出 (${replyDetails['cancel_user_id'] == dealer.id ? '發者' : '做者'}): ',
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
                      const Text(
                        '原因: ',
                        style: TextStyle(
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
                                '#${reason['name']['zh-Hant']}',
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
                      const Text(
                        '詳細説明: ',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColor.primary,
                        ),
                      ),
                      Text(
                        replyDetails['comment'] ?? '沒有詳細説明',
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
                            '回應 (${replyDetails['cancel_user_id'] == dealer.id ? '做者' : '發者'}): ',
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
                      const Text(
                        '回應: ',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColor.primary,
                        ),
                      ),
                      Text(
                        replyDetails['agree'] == null
                            ? '等待${replyDetails['cancel_user_id'] == dealer.id ? '做DEAL者' : '發DEAL者'}回應...'
                            : replyDetails['agree'] == 0
                                ? '#不同意'
                                : '#同意',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColor.paragraph,
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      const Text(
                        '詳細回應: ',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColor.primary,
                        ),
                      ),
                      Text(
                        replyDetails['agree'] == null
                            ? '等待${replyDetails['cancel_user_id'] == dealer.id ? '做DEAL者' : '發DEAL者'}回應...'
                            : replyDetails['response'] ?? '沒有詳細回應',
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
