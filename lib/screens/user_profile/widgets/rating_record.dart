import 'package:flutter/material.dart';

import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/payment.dart';
import '../../../models/review.dart';
import '../../../models/translation.dart';
import '../../../styles/box_decoration.dart';
import '../../../styles/color.dart';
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
  final List<String> ratingTexts = [];
  Payment? payment;
  Future<Order?>? future;
  late Partner dealer;
  late Partner doer;

  @override
  void initState() {
    future = widget.review.deal(context);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      List criteria = [];
      if (widget.isPost) {
        criteria = (await Review.getCriteria(context))['post']!;
      } else {
        criteria = (await Review.getCriteria(context))['do']!;
      }
      for (var c in criteria) {
        ratingTexts.add(
          Translation.fromFieldName('name', c).get(AppLocalization.currentLocale!),
        );
      }
      await Future.delayed(Duration.zero, () async {
        payment = await Payment.fetchPaymentDetails(id: widget.review.dealId);
      });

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
              doer = snapshot.data!.finalApplicant!;
              dealer = snapshot.data!.owner!;
              if (context.mounted) {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => CompletedDealScreen(
                      order: snapshot.data!,
                      dealer: dealer,
                      doer: doer,
                      review: widget.review,
                      payment: payment,
                      enablePaymentDetails: false,
                      doRecord: !widget.isPost,
                    ),
                  ),
                );
                context.loaderOverlay.hide();
              }
            }
          },
          child: Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.all(10.0),
            margin: const EdgeInsets.all(5),
            decoration: roundedBoxWithShadow,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.person_sharp,
                          color: AppColor.primary,
                          size: 20,
                        ),
                        Text(
                          widget.review.reviewerName,
                          style: TextStyle(
                            fontSize: 15,
                            color: AppColor.primary,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      DateFormat('yyyy-MM-dd').format(widget.review.createTime).toString(),
                      style: const TextStyle(
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
                const SizedBox(
                  height: 10,
                ),
                Wrap(
                  spacing: 15,
                  children: [
                    for (int i = 0; i < ratingTexts.length; i++) ...[
                      Row(
                        mainAxisSize: MainAxisSize.min,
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
                            style: TextStyle(
                              color: AppColor.secondary,
                              fontSize: 13,
                            ),
                            strutStyle: const StrutStyle(
                              height: 1.5,
                            ),
                          )
                        ],
                      ),
                    ],
                  ],
                ),
                if (widget.review.description != null) ...[
                  const SizedBox(
                    height: 10,
                  ),
                  Row(
                    children: [
                      Text(
                        '${L10n.of(context)!.rComment}: ',
                        style: TextStyle(
                          color: AppColor.primary,
                          fontSize: 14,
                        ),
                        strutStyle: const StrutStyle(
                          height: 1.5,
                        ),
                      ),
                      Expanded(
                        child: Text(
                          widget.review.description!,
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 14,
                          ),
                          overflow: TextOverflow.ellipsis,
                          strutStyle: const StrutStyle(
                            height: 1.5,
                          ),
                        ),
                      )
                    ],
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
