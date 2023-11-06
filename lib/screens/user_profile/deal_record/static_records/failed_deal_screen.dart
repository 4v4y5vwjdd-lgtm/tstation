import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../enums/network_status.dart';
import '../../../../models/order.dart';
import '../../../../models/payment.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/network.dart';
import '../../../../widgets/network_aware.dart';
import '../../../../widgets/screen/view_order_screen.dart';
import '../../widgets/deal_record.dart';

class FailedDealScreen extends StatelessWidget {
  final Order? order;
  final bool isOwner;
  final Payment? payment;
  final Map<String, dynamic> replyDetails;
  const FailedDealScreen({
    super.key,
    this.order,
    required this.isOwner,
    required this.payment,
    required this.replyDetails,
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
                              '任務失敗',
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
                                if (isOwner) ...[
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
                                  '退款時間: ${localTimezone(DateTime.parse(replyDetails['created_at']))}',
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
                              '失敗原因',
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
                      const Text(
                        '提出理由: ',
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
                        height: 10,
                      ),
                      const Text(
                        '做DEAL者: ',
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColor.primary,
                        ),
                      ),
                      Text(
                        replyDetails['agree'] == 0 ? '#不同意' : '#同意',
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
                        replyDetails['response'] ?? '沒有詳細回應',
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
