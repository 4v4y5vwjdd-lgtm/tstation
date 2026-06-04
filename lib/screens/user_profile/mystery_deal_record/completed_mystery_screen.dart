import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../../config/definition.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/partner.dart';
import '../../../../models/review.dart';
import '../../../../models/translation.dart';
import '../../../../models/user.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/misc.dart';
import '../../../../widgets/layout_box.dart';
import '../../../enums/order_type.dart';
import '../../../models/chat_conversation.dart';
import '../../../models/mystery_order.dart';
import '../../../models/mystery_payment.dart';
import '../../../utils/security_guard.dart';
import '../../../widgets/screen/order_chat_screen.dart';
import '../deal_record/partner_details_screen.dart';
import '../widgets/mystery_order_detail_card.dart';

GetIt _getIt = GetIt.instance;

class CompletedMysteryScreen extends StatefulWidget {
  final MysteryOrder order;
  final Review? review;
  final bool doRecord;
  final MysteryPayment? payment;

  const CompletedMysteryScreen({
    super.key,
    required this.order,
    required this.review,
    required this.doRecord,
    required this.payment,
  });

  @override
  State<CompletedMysteryScreen> createState() => _CompletedMysteryScreenState();
}

class _CompletedMysteryScreenState extends State<CompletedMysteryScreen> {
  List<String> ratingTexts = [];
  final User user = _getIt.get<User>();
  ChatConversation? _conversation;

  /// 维度名称 key：已有评价内容时按评价者（发单方 do / 申请方 post），否则按 [doRecord]。
  String _criteriaNamesKey() {
    final r = widget.review;
    final o = widget.order;
    if (r != null &&
        r.rating != null &&
        o.owner?.id != null &&
        o.applicant?.id != null) {
      return r.reviewerId == o.owner!.id ? 'do' : 'post';
    }
    return widget.doRecord ? 'do' : 'post';
  }

  /// 等待对方评价时，将要给出评价的一方（与 [doRecord]、文案「等买家/等卖家」一致）。
  Partner _pendingReviewerPartner() {
    return widget.doRecord ? widget.order.applicant! : widget.order.owner!;
  }

  /// 已展示的评价记录者（[widget.review] 须已有 [Review.rating]）。
  Partner _publishedReviewerPartner() {
    final r = widget.review!;
    final o = widget.order;
    if (r.reviewerId == o.owner?.id && o.owner != null) return o.owner!;
    return o.applicant!;
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      List criteria = [];
      _conversation = await ChatConversation.getFinishedChatConversation(
          ownerId: widget.order.owner!.id,
          applicantId: widget.order.applicantId,
          dealId: widget.order.mysteryId,
          orderId: widget.order.id,
          type: OrderType.mystery.name);
      criteria = Review.criteriaNames![_criteriaNamesKey()]!;
      for (var c in criteria) {
        ratingTexts.add(
          Translation.fromFieldName('name', c).get(AppLocalization.currentLocale!),
        );
      }
      setState(() {});
      if (mounted) context.loaderOverlay.hide();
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
          L10n.of(context)!.orderContent,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
        // 隱藏：訂單詳情內進入聊天
        // actions: [
        //   if (_conversation != null)
        //     IconButton(
        //       icon: const Icon(Icons.chat_bubble_outline),
        //       onPressed: () async{
        //         await openChat(context);
        //       },
        //     )
        // ],
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                LayoutBox(
                  title: L10n.of(context)!.completedDeal,
                  subtitle: localTimezone(widget.review?.createTime) ?? '',
                  child: widget.review?.rating == null || !(widget.review?.published ?? false)
                      ? Padding(
                    padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              '${L10n.of(context)!.reviewer}: ',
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
                                        partner: _pendingReviewerPartner(),
                                      ),
                                    ),
                                  );
                                },
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(horizontal: 5.0),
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
                                      _pendingReviewerPartner().username,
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
                    padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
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
                                              partner: _publishedReviewerPartner(),
                                            ),
                                          ),
                                        );
                                      },
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.symmetric(horizontal: 5.0),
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
                                            widget.review!.reviewerName,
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
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                child: Text(
                                  widget.review?.rating == 'good'
                                      ? L10n.of(context)!.good
                                      : widget.review?.rating == 'mid'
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
                        (ratingTexts.isNotEmpty &&
                            (widget.review?.criteriaScores?.isNotEmpty ??
                                false))
                            ? Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: SizedBox(
                            width: 175,
                            child: _ReviewCriteriaScoreTable(
                              labels: ratingTexts,
                              scores: widget.review!.criteriaScores!,
                            ),
                          ),
                        )
                            : const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              L10n.of(context)!.rComment,
                              style: TextStyle(
                                color: AppColor.primary,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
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
                        const SizedBox(height: 6),
                        Text(
                          widget.review?.description ?? L10n.of(context)!.noRComment,
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 14,
                            height: 1.45,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                LayoutBox(
                  title: null,
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                L10n.of(context)!.dealDetail,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: AppColor.title,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            if (widget.review?.rating == null ||
                                !(widget.review?.published ?? false))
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
                      ),
                      if (user.id == widget.order.owner?.id || user.id == widget.order.applicant?.id)
                        Padding(
                          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.orderNumber}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    widget.order.orderNo ?? widget.payment?.orderId ?? '${widget.order.id}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                              if (user.id == widget.order.owner?.id) ...[
                                const SizedBox(
                                  height: 5,
                                ),
                                Row(
                                  children: [
                                    Text(
                                      '${L10n.of(context)!.paymentMethod}: ',
                                      style: TextStyle(
                                        color: AppColor.title,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      widget.payment?.paymentMethod ?? '',
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(
                                  height: 5,
                                ),
                                Row(
                                  children: [
                                    Text(
                                      '${L10n.of(context)!.paymentTime}: ',
                                      style: TextStyle(
                                        color: AppColor.title,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      localTimezone( widget.payment?.paidAt) ??  widget.payment?.paymentTime ?? '',
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                )
                              ],
                              const SizedBox(
                                height: 5,
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.startTime}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    localTimezone(widget.order.createdAt) ?? '',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.finishTime}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    localTimezone(widget.order.completedAt) ?? '',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.confirmTime}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    localTimezone(widget.order.completedAt) ?? '',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      MysteryOrderDetailCard(
                        order: widget.order,
                        isPublisher: widget.order.owner?.id == user.id,
                        showBackground: false,
                      ),
                      // 隱藏：底部「聊天記錄」
                      // if (_conversation != null)...[
                      //   const SizedBox(height: 10),
                      //
                      //   Padding(padding: EdgeInsets.symmetric(horizontal: 20),
                      //     child: SizedBox(
                      //       height: 50,
                      //       width: double.infinity,
                      //       child: OutlinedButton.icon(
                      //         icon: const Icon(Icons.chat_bubble_outline),
                      //         label: Text(L10n.of(context)!.chatHistory),
                      //         onPressed: ()async=> await openChat(context),
                      //         style: OutlinedButton.styleFrom(
                      //           backgroundColor: AppColor.primary,   // 背景色
                      //           foregroundColor: Colors.white,       // 文字和图标颜色
                      //           side: BorderSide.none,               // 去掉边框
                      //           shape: RoundedRectangleBorder(
                      //             borderRadius: BorderRadius.circular(8),
                      //           ),
                      //         ),
                      //       ),
                      //     ),),
                      // ]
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
  Future<void> openChat(BuildContext context)async{
    bool  isOwner = widget.order.owner?.id == user.id;
    if (context.mounted) {
      SecurityGuard.push(context, MaterialPageRoute(
          builder: (_) => OrderChatScreen(
            conversationUuid: _conversation?.uuid,
            type: OrderType.mystery,
            dealId: widget.order.id,
            partner: isOwner ? widget.order.owner! : widget.order.applicant!,
            isOwner: widget.order.owner?.id == user.id,
            canSend: false,
          )));
    }
  }
}

class _ReviewCriteriaScoreTable extends StatelessWidget {
  final List<String> labels;
  final List<int> scores;

  const _ReviewCriteriaScoreTable({
    required this.labels,
    required this.scores,
  });

  @override
  Widget build(BuildContext context) {
    if (scores.isEmpty) return const SizedBox.shrink();

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < scores.length; i += 2)
          Padding(
            padding: EdgeInsets.only(bottom: i + 2 < scores.length ? 8 : 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: _pairCell(i),
                  ),
                ),
                if (i + 1 < scores.length)
                  Expanded(
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: _pairCell(i + 1),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _pairCell(int index) {
    final label = index < labels.length ? labels[index] : '';
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Flexible(
          fit: FlexFit.loose,
          child: Text(
            label,
            style: TextStyle(
              color: AppColor.primary,
              fontSize: 14,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: 5),
        Text(
          scores[index].toString(),
          style: TextStyle(
            color: AppColor.secondary,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
      ],
    );
  }
}
