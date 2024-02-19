import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../../config/definition.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/order.dart';
import '../../../../models/partner.dart';
import '../../../../models/payment.dart';
import '../../../../models/review.dart';
import '../../../../models/translation.dart';
import '../../../../models/user.dart';
import '../../../../styles/box_decoration.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../widgets/deal_record.dart';
import '../../widgets/rating_bar.dart';
import '../partner_details_screen.dart';

GetIt _getIt = GetIt.instance;

class CompletedDealScreen extends StatefulWidget {
  final Order order;
  final Partner doer;
  final Partner dealer;
  final Review? review;
  final Payment? payment;
  final bool enablePaymentDetails;
  final bool doRecord;
  const CompletedDealScreen({
    super.key,
    required this.order,
    required this.doer,
    required this.dealer,
    required this.review,
    required this.payment,
    this.enablePaymentDetails = true,
    required this.doRecord,
  });

  @override
  State<CompletedDealScreen> createState() => _CompletedDealScreenState();
}

class _CompletedDealScreenState extends State<CompletedDealScreen> {
  List<String> ratingTexts = [];
  final User user = _getIt.get<User>();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      List criteria = [];

      if (widget.doRecord) {
        criteria = (await Review.getCriteria(context))['do']!;
      } else {
        criteria = (await Review.getCriteria(context))['post']!;
      }
      for (var c in criteria) {
        ratingTexts.add(
          Translation.fromFieldName('name', c).get(AppLocalization.currentLocale!),
        );
      }
      setState(() {});
      if (context.mounted) context.loaderOverlay.hide();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          widget.doRecord ? L10n.of(context)!.doRatings : L10n.of(context)!.postRatings,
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
                if (user.id == widget.order.ownerId || user.id == widget.doer.id) ...[
                  Container(
                    decoration: roundedBoxWithShadow,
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
                                    '${L10n.of(context)!.transactionNumber}: ${widget.order.id}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${L10n.of(context)!.createdAt}: ${localTimezone(widget.order.createTime)}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  if (widget.enablePaymentDetails) ...[
                                    Text(
                                      '${user.id == widget.dealer.id ? L10n.of(context)!.paymentNumber : L10n.of(context)!.receiveNumber}: ${widget.payment?.id ?? ''}',
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      user.id == widget.dealer.id
                                          ? '${L10n.of(context)!.paymentMethod}: ${widget.payment?.paymentMethod ?? ''}'
                                          : '${L10n.of(context)!.receiveMethod}: ${widget.payment?.receiveMethod ?? ''}',
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      user.id == widget.dealer.id
                                          ? '${L10n.of(context)!.paymentTime}: ${widget.payment?.paymentTime ?? ''}'
                                          : '${L10n.of(context)!.receiveTime}: ${widget.payment?.finishTime ?? ''}',
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      '${user.id == widget.dealer.id ? L10n.of(context)!.finishTime : L10n.of(context)!.finishTime}: ${widget.payment?.finishTime ?? ''}',
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ] else ...[
                                    Text(
                                      '${L10n.of(context)!.startTime}: ${widget.payment?.paymentTime ?? ''}',
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      '${L10n.of(context)!.finishTime}: ${widget.payment?.finishTime ?? ''}',
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                  Text(
                                    '${L10n.of(context)!.confirmTime}: ${widget.payment?.confirmTime ?? ''}',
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
                ],
                Container(
                  width: MediaQuery.of(context).size.width,
                  decoration: roundedBoxWithShadow,
                  child: Column(
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              localTimezone(widget.review?.createTime) ?? '',
                              style: TextStyle(
                                fontSize: 12,
                                color: AppColor.paragraph,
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
                      widget.review?.rating == null
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.doRecord
                                            ? '${L10n.of(context)!.dealer}: '
                                            : '${L10n.of(context)!.doer}: ',
                                        style: TextStyle(
                                          color: AppColor.primary,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 5,
                                      ),
                                      SizedBox(
                                        height: 26,
                                        child: TextButton(
                                          onPressed: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) => PartnerDetailsScreen(
                                                  partner: widget.doRecord ? widget.dealer : widget.doer,
                                                ),
                                              ),
                                            );
                                          },
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 5.0),
                                            minimumSize: const Size(0, 0),
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Icon(
                                                Icons.person_sharp,
                                                color: AppColor.paragraph,
                                                size: 18,
                                              ),
                                              Text(
                                                widget.doRecord ? widget.dealer.username : widget.doer.username,
                                                style: TextStyle(
                                                  color: AppColor.paragraph,
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w400,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.doRecord
                                            ? '${L10n.of(context)!.waitFor}${L10n.of(context)!.dealerReview}...'
                                            : '${L10n.of(context)!.waitFor}${L10n.of(context)!.doerReview}...',
                                        style: TextStyle(
                                          color: AppColor.primary,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            )
                          : Padding(
                              padding: const EdgeInsets.symmetric(vertical: 5),
                              child: Column(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          children: [
                                            Text(
                                              widget.doRecord
                                                  ? '${L10n.of(context)!.dealer}: '
                                                  : '${L10n.of(context)!.doer}: ',
                                              style: TextStyle(
                                                color: AppColor.primary,
                                                fontSize: 14,
                                              ),
                                            ),
                                            const SizedBox(
                                              width: 5,
                                            ),
                                            SizedBox(
                                              height: 26,
                                              child: TextButton(
                                                onPressed: () {
                                                  Navigator.of(context).push(
                                                    MaterialPageRoute(
                                                      builder: (context) => PartnerDetailsScreen(
                                                        partner: widget.doRecord ? widget.dealer : widget.doer,
                                                      ),
                                                    ),
                                                  );
                                                },
                                                style: TextButton.styleFrom(
                                                  padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 5.0),
                                                  minimumSize: const Size(0, 0),
                                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                ),
                                                child: Row(
                                                  mainAxisSize: MainAxisSize.min,
                                                  children: [
                                                    Icon(
                                                      Icons.person_sharp,
                                                      color: AppColor.paragraph,
                                                      size: 18,
                                                    ),
                                                    Text(
                                                      widget.doRecord ? widget.dealer.username : widget.doer.username,
                                                      style: TextStyle(
                                                        color: AppColor.paragraph,
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.w400,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.start,
                                          children: [
                                            Image.asset(
                                              widget.review?.rating == 'good'
                                                  ? 'assets/images/btn/king.png'
                                                  : widget.review?.rating == 'mid'
                                                      ? 'assets/images/btn/pro.png'
                                                      : 'assets/images/btn/new.png',
                                              height: 35,
                                            ),
                                            Text(
                                              widget.review?.rating == 'good'
                                                  ? L10n.of(context)!.good
                                                  : widget.review?.rating == 'mid'
                                                      ? L10n.of(context)!.mid
                                                      : L10n.of(context)!.bad,
                                              style: TextStyle(
                                                color: AppColor.primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  for (int i = 0; i < (widget.review?.criteria! ?? []).length; i++)
                                    ratingTexts.isNotEmpty
                                        ? Padding(
                                            padding: const EdgeInsets.only(left: 12.0),
                                            child: TextRatingBar(
                                              center: false,
                                              text: ratingTexts[i],
                                              initialValue: widget.review?.criteria![i].toString(),
                                              appendText: widget.review?.criteria![i].toStringAsFixed(1),
                                            ),
                                          )
                                        : const SizedBox(
                                            height: 35,
                                          ),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      crossAxisAlignment: CrossAxisAlignment.start,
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
                                        const SizedBox(
                                          width: 5,
                                        ),
                                        Expanded(
                                          child: Text(
                                            widget.review?.description ?? L10n.of(context)!.noRComment,
                                            style: TextStyle(
                                              color: AppColor.paragraph,
                                              fontSize: 14,
                                            ),
                                            strutStyle: const StrutStyle(
                                              height: 1.5,
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            )
                    ],
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Container(
                  decoration: roundedBoxWithShadow,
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
                          order: widget.order,
                          disableDate: true,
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
