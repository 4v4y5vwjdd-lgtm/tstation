import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../enums/payment_method.dart';
import '../../../../models/order.dart';
import '../../../../models/partner.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../order/view_order_screen.dart';
import '../../widgets/deal_record.dart';
import '../partner_details_screen.dart';

GetIt _getIt = GetIt.instance;

class CancelledDealScreen extends StatelessWidget {
  final Order? order;
  final Partner partner;
  final bool isOwner;
  final Map<String, dynamic> paymentDetails;
  final Map<String, dynamic> replyDetails;
  const CancelledDealScreen({
    super.key,
    required this.order,
    required this.isOwner,
    required this.paymentDetails,
    required this.replyDetails,
    required this.partner,
  });

  @override
  Widget build(BuildContext context) {
    final User user = _getIt.get<User>();
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
        title: const Text(
          '發Deal内容',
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
                                  '創建時間: ${order != null ? getCurrentTimezone(order!.createTime) : ''}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                if (isOwner) ...[
                                  Text(
                                    '付款編號: ${paymentDetails['id'] ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '付款方式: ${PaymentGateway.fieldNamefromId(paymentDetails['payment_method']) ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '付款時間: ${getCurrentTimezone(DateTime.parse(paymentDetails['created_at']))}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                                Text(
                                  '取消合作: ${getCurrentTimezone(DateTime.parse(replyDetails['created_at']))}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '提出取消: ${isOwner ? replyDetails['cancel_user_id'] == user.id ? '出者' : '做者' : replyDetails['cancel_user_id'] == user.id ? '做者' : '出者'}',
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
                            ? DealRecord(
                                order: order!,
                                disableDate: true,
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => ViewOrderScreen(order: order!),
                                    ),
                                  );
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
                            '提出 (${isOwner ? replyDetails['cancel_user_id'] == user.id ? '出者' : '做者' : replyDetails['cancel_user_id'] == user.id ? '做者' : '出者'}): ',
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
                                      partner: replyDetails['cancel_user_id'] == user.id
                                          ? Partner(
                                              id: user.id!,
                                              username: user.username,
                                              lastname: user.lastname!,
                                              title: user.title!,
                                              dob: user.dob,
                                              email: user.email,
                                              phone: null,
                                              description: user.description,
                                              avatar: user.avatar,
                                              applyTimestamp: null,
                                            )
                                          : partner,
                                    ),
                                  ),
                                );
                              },
                              child: Text(
                                replyDetails['cancel_user_id'] == user.id ? user.username : partner.username,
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
                        '原因',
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
                            '回應 (${isOwner ? replyDetails['cancel_user_id'] == user.id ? '做者' : '出者' : replyDetails['cancel_user_id'] == user.id ? '出者' : '做者'}): ',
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
                                      partner: replyDetails['cancel_user_id'] == user.id
                                          ? partner
                                          : Partner(
                                              id: user.id!,
                                              username: user.username,
                                              lastname: user.lastname!,
                                              title: user.title!,
                                              dob: user.dob,
                                              email: user.email,
                                              phone: null,
                                              description: user.description,
                                              avatar: user.avatar,
                                              applyTimestamp: null,
                                            ),
                                    ),
                                  ),
                                );
                              },
                              child: Text(
                                replyDetails['cancel_user_id'] == user.id ? partner.username : user.username,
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
                        '回應',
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
