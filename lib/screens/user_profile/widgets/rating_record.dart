import 'package:flutter/material.dart';

import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/payment.dart';
import '../../../models/review.dart';
import '../../../models/translation.dart';
import '../../../styles/box_decoration.dart';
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
  final List<String> ratingTexts = [];
  Payment? payment;
  Future? future;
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
              dealer = (await Order.fetchOwnerData(id: snapshot.data!.id))[0];
              doer = (await Order.fetchApplicantsData(id: snapshot.data!.id))[0][0];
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
            height: 130,
            padding: const EdgeInsets.all(10.0),
            margin: const EdgeInsets.all(5),
            decoration: roundedBoxWithShadow,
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
                      child: IntrinsicHeight(
                        child: Row(
                          children: [
                            VerticalDivider(
                              thickness: 1.5,
                              width: 0,
                              color: AppColor.secondary,
                            ),
                            const SizedBox(
                              width: 5,
                            ),
                            Icon(
                              Icons.person_sharp,
                              color: AppColor.primary,
                              size: 20,
                            ),
                            Text(
                              widget.review.reviewerName,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.primary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    snapshot.data != null
                        ? Padding(
                            padding: const EdgeInsets.only(top: 3.0),
                            child: UnderlineText(
                              text: widget.isPost
                                  ? snapshot.data!.statusName!.replaceAll(RegExp(r'\.'), '')
                                  : snapshot.data!.acceptStatusName!.replaceAll(RegExp(r'\.'), ''),
                              style: TextStyle(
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
                              fontSize: AppLocalization.currentLocale == SupportedLocale.en ? 11 : 12,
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
                              color: AppColor.primary,
                              fontSize: AppLocalization.currentLocale == SupportedLocale.en ? 11 : 12,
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
                        widget.review.description ?? L10n.of(context)!.noRComment,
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
                )
              ],
            ),
          ),
        );
      },
    );
  }
}
