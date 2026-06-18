import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_payment.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/review.dart';
import '../../../models/user.dart';
import '../../../models/translation.dart';
import '../../../styles/box_decoration.dart';
import '../../../styles/color.dart';
import '../../order/apis/mystery_order_api.dart';
import '../deal_record/static_records/completed_deal_screen.dart';
import '../deal_record/static_records/deal_completed_review_public_screen.dart';
import '../mystery_deal_record/completed_mystery_screen.dart';
import '../mystery_deal_record/mystery_completed_review_public_screen.dart';

class RatingRecord extends StatefulWidget {
  final Review review;
  final bool isPost;

  /// 正在查看的用户资料 id（用于判断是否为他人资料页的评价列表）。
  final int? viewedUserId;
  const RatingRecord({
    super.key,
    required this.review,
    required this.isPost,
    this.viewedUserId,
  });

  @override
  State<RatingRecord> createState() => _RatingRecordState();
}

class _RatingRecordState extends State<RatingRecord> {
  final List<String> ratingTexts = [];
  late Partner dealer;
  late Partner doer;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      List criteria = [];
      if (widget.isPost) {
        criteria = Review.criteriaNames!['post']!;
      } else {
        criteria = Review.criteriaNames!['do']!;
      }
      for (var c in criteria) {
        ratingTexts.add(
          Translation.fromFieldName('name', c).get(AppLocalization.currentLocale!),
        );
      }

      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        final int? myUserId = GetIt.instance.get<User>().id;
        final bool externalVisit = widget.viewedUserId != null &&
            myUserId != null &&
            widget.viewedUserId != myUserId;
        final bool showPublicSnapshot = externalVisit &&
            widget.review.published &&
            widget.review.rating != null;
        if (widget.review.type == 'deal') {
          context.loaderOverlay.show();
          final deal = await Order.getDealById(
            context: context,
            ids: widget.review.dealId,
          );
          if (!context.mounted) return;
          context.loaderOverlay.hide();
          final Order order = deal as Order;
          if (showPublicSnapshot) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => DealCompletedReviewPublicScreen(
                  order: order,
                  review: widget.review,
                  doRecord: !widget.isPost,
                ),
              ),
            );
          } else {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => CompletedDealScreen(
                  order: order,
                  review: widget.review,
                  doRecord: !widget.isPost,
                ),
              ),
            );
          }
        } else {
          context.loaderOverlay.show();
          final order = await MysteryOrderApi.getOrderById(
              orderId: widget.review.dealId);
          if (!context.mounted) return;
          context.loaderOverlay.hide();
          if (showPublicSnapshot) {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => MysteryCompletedReviewPublicScreen(
                  order: order,
                  review: widget.review,
                  doRecord: widget.isPost,
                ),
              ),
            );
          } else {
            context.loaderOverlay.show();
            final payment = await MysteryPayment.fetchPaymentDetails(
                orderId: widget.review.dealId);
            if (!context.mounted) return;
            context.loaderOverlay.hide();
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => CompletedMysteryScreen(
                  order: order,
                  review: widget.review,
                  doRecord: widget.isPost,
                  payment: payment,
                ),
              ),
            );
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
                        widget.review.criteriaScores![i].toString(),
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
            if (widget.review.orderTitle != null &&
                widget.review.orderTitle!.trim().isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                widget.review.orderTitle!,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: AppColor.title,
                ),
              ),
            ],
            if (widget.review.description != null) ...[
              const SizedBox(
                height: 10,
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '${L10n.of(context)!.rComment}: ',
                      style: TextStyle(
                        color: AppColor.primary,
                        fontSize: 14,
                      ),
                    ),
                    TextSpan(
                      text: widget.review.description!,
                      style: TextStyle(
                        color: AppColor.paragraph,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
