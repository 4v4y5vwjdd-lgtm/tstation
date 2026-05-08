import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import '../../../../config/definition.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/order.dart';
import '../../../../models/partner.dart';
import '../../../../models/review.dart';
import '../../../../models/translation.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../widgets/layout_box.dart';
import '../partner_details_screen.dart';

/// 他人资料页：仅展示已发布评价的摘要（不含订单详情、聊天等）。
/// [review] 为空或未发布时仅展示 [L10n.orderNotReviewedYet]。
class DealCompletedReviewPublicScreen extends StatefulWidget {
  final Order order;
  final Review? review;
  final bool doRecord;

  const DealCompletedReviewPublicScreen({
    super.key,
    required this.order,
    required this.review,
    required this.doRecord,
  });

  @override
  State<DealCompletedReviewPublicScreen> createState() =>
      _DealCompletedReviewPublicScreenState();
}

class _DealCompletedReviewPublicScreenState
    extends State<DealCompletedReviewPublicScreen> {
  List<String> ratingTexts = [];

  Partner? get _reviewerPartner =>
      widget.doRecord ? widget.order.owner : widget.order.finalApplicant;

  String get _reviewerDisplayName =>
      _reviewerPartner?.username ?? (widget.review?.reviewerName ?? '');

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Review.getCriteria();
      if (!mounted) return;
      final criteria = widget.doRecord
          ? Review.criteriaNames!['do']!
          : Review.criteriaNames!['post']!;
      ratingTexts = [
        for (final c in criteria)
          Translation.fromFieldName('name', c)
              .get(AppLocalization.currentLocale!),
      ];
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final hasPublicReview = widget.review != null &&
        widget.review!.published &&
        widget.review!.rating != null;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          L10n.of(context)!.orderContent,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: hasPublicReview
                ? LayoutBox(
              title: L10n.of(context)!.completedDeal,
              subtitle: localTimezone(widget.review!.createTime) ?? '',
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(bottom: 5.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                '${L10n.of(context)!.reviewer}:',
                                style: TextStyle(
                                  color: AppColor.primary,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(width: 5),
                              SizedBox(
                                height: 26,
                                child: TextButton(
                                  onPressed: _reviewerPartner == null
                                      ? null
                                      : () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) =>
                                            PartnerDetailsScreen(
                                              partner:
                                              _reviewerPartner!,
                                            ),
                                      ),
                                    );
                                  },
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 5.0),
                                    minimumSize: const Size(0, 0),
                                    tapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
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
                                        _reviewerDisplayName,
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
                          Container(
                            decoration: BoxDecoration(
                              color: AppColor.secondary,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 3),
                            child: Text(
                              widget.review!.rating == 'good'
                                  ? L10n.of(context)!.good
                                  : widget.review!.rating == 'mid'
                                  ? L10n.of(context)!.mid
                                  : L10n.of(context)!.bad,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (ratingTexts.isNotEmpty &&
                        (widget.review!.criteriaScores?.isNotEmpty ??
                            false))
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Container(
                            width: 175,
                            margin: const EdgeInsets.only(bottom: 8),
                            child: AlignedGridView.count(
                              mainAxisSpacing: 8,
                              shrinkWrap: true,
                              crossAxisCount: 2,
                              itemCount:
                              widget.review!.criteriaScores!.length,
                              itemBuilder: (context, index) => Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    index < ratingTexts.length
                                        ? ratingTexts[index]
                                        : '',
                                    style: TextStyle(
                                      color: AppColor.primary,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    widget.review!
                                        .criteriaScores![index]
                                        .toString(),
                                    style: TextStyle(
                                      color: AppColor.secondary,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    else
                      const SizedBox(height: 35),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text:
                                  '${L10n.of(context)!.rComment}: ',
                                  style: TextStyle(
                                    color: AppColor.primary,
                                    fontSize: 14,
                                  ),
                                ),
                                const WidgetSpan(
                                  child: SizedBox(width: 5),
                                ),
                                TextSpan(
                                  text: widget.review!.description ??
                                      L10n.of(context)!.noRComment,
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '${L10n.of(context)!.price} ${formatPrice2(price: widget.order.price)}',
                          style: TextStyle(
                            color: AppColor.secondary,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            )
                : Padding(
              padding: const EdgeInsets.all(24),
              child: Text(
                L10n.of(context)!.orderNotReviewedYet,
                style: TextStyle(color: AppColor.paragraph, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
