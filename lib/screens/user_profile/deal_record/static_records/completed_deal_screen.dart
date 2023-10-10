import 'package:flutter/material.dart';

import '../../../../enums/payment_method.dart';
import '../../../../models/order.dart';
import '../../../../models/partner.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../widgets/navigation.dart';
import '../../../order/view_order_screen.dart';
import '../../widgets/deal_record.dart';
import '../../widgets/rating_bar.dart';
import '../partner_details_screen.dart';

class CompletedDealScreen extends StatelessWidget {
  final Order order;
  final Partner partner;
  final Map<String, dynamic> paymentDetails;
  final Map<String, dynamic> score;
  final bool isOwner;
  const CompletedDealScreen({
    super.key,
    required this.order,
    required this.partner,
    required this.paymentDetails,
    required this.isOwner,
    required this.score,
  });

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => DealAppLayout(index: 4),
          ),
          (route) => false,
        );
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => DealAppLayout(index: 4),
                ),
                (route) => false,
              );
            },
          ),
          title: Text(
            isOwner ? '發Deal内容' : '做Deal内容',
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
                                    '創建時間: ${getCurrentTimezone(order.createTime)}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${isOwner ? '付款' : '收款'}編號: ${paymentDetails['id'] ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    isOwner
                                        ? '付款方式: ${PaymentGateway.fieldNamefromId(paymentDetails['payment_method']) ?? ''}'
                                        : '收款方式: ${PaymentGateway.fieldNamefromId(paymentDetails['receive_method']) ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    isOwner
                                        ? '付款時間: ${getCurrentTimezone(DateTime.parse(paymentDetails['created_at']))}'
                                        : '收款時間: ${getCurrentTimezone(order.updateTime)}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${isOwner ? '做者完成' : '完成時間'}: ${getCurrentTimezone(DateTime.parse(paymentDetails['finish_deal_at']))}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '確認時間: ${getCurrentTimezone(order.updateTime)}',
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
                          child: DealRecord(
                            order: order,
                            disableDate: true,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ViewOrderScreen(order: order),
                                ),
                              );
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
                        score['rating'] == null
                            ? const SizedBox(
                                height: 200,
                                child: Center(
                                  child: Text(
                                    '等待做DEAL者評價...',
                                    style: TextStyle(color: AppColor.primary),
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
                                              score['rating'] == 'good'
                                                  ? 'assets/images/btn/king.png'
                                                  : score['rating'] == 'mid'
                                                      ? 'assets/images/btn/pro.png'
                                                      : 'assets/images/btn/new.png',
                                              height: 35,
                                            ),
                                            Text(
                                              score['rating'] == 'good'
                                                  ? '好評'
                                                  : score['rating'] == 'mid'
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
                                              isOwner ? '做者: ' : '出者: ',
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
                                                      builder: (context) => PartnerDetailsScreen(partner: partner),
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
                                                  partner.username,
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
                                            Text(
                                              score['des'] ?? '沒有評語',
                                              style: TextStyle(
                                                color: AppColor.paragraph,
                                                fontSize: 13,
                                              ),
                                              maxLines: 5,
                                              strutStyle: const StrutStyle(
                                                height: 1.5,
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                      TextRatingBar(
                                        text: '付款速度: ',
                                        initialValue: score['criteria1'].toString(),
                                        appendText: score['criteria1'].toStringAsFixed(1),
                                      ),
                                      TextRatingBar(
                                        text: '態度友善: ',
                                        initialValue: score['criteria2'].toString(),
                                        appendText: score['criteria2'].toStringAsFixed(1),
                                      ),
                                      TextRatingBar(
                                        text: '描述相符: ',
                                        initialValue: score['criteria3'].toString(),
                                        appendText: score['criteria3'].toStringAsFixed(1),
                                      ),
                                      TextRatingBar(
                                        text: '合作順利: ',
                                        initialValue: score['criteria4'].toString(),
                                        appendText: score['criteria4'].toStringAsFixed(1),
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
      ),
    );
  }
}
