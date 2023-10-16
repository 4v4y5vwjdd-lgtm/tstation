import 'package:flutter/material.dart';

import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/review.dart';
import '../../../styles/color.dart';
import '../../../styles/text.dart';
import '../deal_record/static_records/completed_deal_screen.dart';

class RatingRecord extends StatefulWidget {
  final Review review;
  final bool isPost;
  const RatingRecord({
    super.key,
    required this.review,
    required this.isPost,
  });

  @override
  State<RatingRecord> createState() => _RatingRecordState();
}

class _RatingRecordState extends State<RatingRecord> {
  late final List<String> ratingTexts = widget.isPost
      ? [
          '付款速度',
          '態度友善',
          '描述相符',
          '合作順利',
        ]
      : [
          '完成效率',
          '態度友善',
          '認真處理',
          '能力勝任',
        ];
  Map<String, dynamic>? paymentDetails;
  Future? future;
  late Partner partner;

  @override
  void initState() {
    future = widget.review.whichDeal();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      paymentDetails = await Order.getDealPaymentDetails(id: widget.review.dealId);
      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
        future: future,
        builder: (context, snapshot) {
          return GestureDetector(
            onTap: () async {
              if (snapshot.data != null) {
                context.loaderOverlay.show();
                partner = widget.isPost
                    ? (await Order.fetchApplicantsData(id: snapshot.data!.id))[0][0]
                    : (await Order.fetchOwnerData(id: snapshot.data!.id))[0];
                if (context.mounted) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => CompletedDealScreen(
                        order: snapshot.data!,
                        partner: partner,
                        review: widget.review,
                        paymentDetails: paymentDetails!,
                        enablePaymentDetails: false,
                      ),
                    ),
                  );
                  context.loaderOverlay.hide();
                }
              }
            },
            child: Container(
              alignment: Alignment.center,
              color: Colors.transparent,
              height: 130,
              padding: const EdgeInsets.all(10.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        DateFormat('yyyy-MM-dd').format(widget.review.createTime).toString(),
                        style: const TextStyle(
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        constraints: const BoxConstraints(minWidth: 100),
                        margin: const EdgeInsets.symmetric(vertical: 8),
                        child: Row(
                          children: [
                            IntrinsicHeight(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const VerticalDivider(
                                    thickness: 1.5,
                                    color: AppColor.secondary,
                                  ),
                                  const Icon(
                                    Icons.person_sharp,
                                    color: AppColor.primary,
                                    size: 20,
                                  ),
                                  Text(
                                    widget.review.reviewerName,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColor.primary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      snapshot.data != null
                          ? Padding(
                              padding: const EdgeInsets.only(top: 3.0),
                              child: UnderlineText(
                                text: widget.isPost
                                    ? snapshot.data!.statusName!.replaceAll(RegExp(r'\.'), '')
                                    : snapshot.data!.acceptStatusName!.replaceAll(RegExp(r'\.'), ''),
                                style: const TextStyle(
                                  color: AppColor.primary,
                                  height: 1.5,
                                ),
                                color: AppColor.secondary,
                              ),
                            )
                          : Container(),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (int i = 0; i < ratingTexts.length; i++) ...[
                        Row(
                          children: [
                            Text(
                              ratingTexts[i],
                              style: TextStyle(
                                color: AppColor.paragraph,
                                fontSize: 13,
                              ),
                              strutStyle: const StrutStyle(
                                height: 1.5,
                              ),
                            ),
                            const SizedBox(
                              width: 2,
                            ),
                            Text(
                              widget.review.criteria![i].toString(),
                              style: const TextStyle(
                                color: AppColor.primary,
                                fontSize: 13,
                              ),
                              strutStyle: const StrutStyle(
                                height: 1.5,
                              ),
                            ),
                          ],
                        )
                      ]
                    ],
                  ),
                  Divider(
                    color: AppColor.paragraph.withOpacity(0.5),
                  ),
                  Row(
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
                      Expanded(
                        child: Text(
                          widget.review.description ?? '沒有評語',
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 13,
                          ),
                          overflow: TextOverflow.ellipsis,
                          strutStyle: const StrutStyle(
                            height: 1.5,
                          ),
                        ),
                      )
                    ],
                  )
                ],
              ),
            ),
          );
        });
  }
}
