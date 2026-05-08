import 'package:flutter/material.dart';

import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../../config/definition.dart';
import '../../../../l10n/l10n.dart';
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
      if (widget.doRecord) {
        criteria = Review.criteriaNames!['do']!;
      } else {
        criteria = Review.criteriaNames!['post']!;
      }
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
        actions: [
          if (_conversation != null)
            IconButton(
              icon: const Icon(Icons.chat_bubble_outline),
              onPressed: () async{
                await openChat(context);
              },
            )
        ],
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
                                        partner: (widget.doRecord ? widget.order.owner : widget.order.applicant)!,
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
                                      (widget.doRecord ? widget.order.owner?.username : widget.order.applicant?.username)!,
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
                                              partner: (widget.doRecord ? widget.order.owner : widget.order.applicant)!,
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
                                            (widget.doRecord ? widget.order.owner?.username : widget.order.applicant?.username)!,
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
                        ratingTexts.isNotEmpty
                            ? Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Container(
                              width: 175,
                              margin: const EdgeInsets.only(bottom: 8),
                              child: AlignedGridView.count(
                                mainAxisSpacing: 8,
                                shrinkWrap: true,
                                crossAxisCount: 2,
                                itemCount: widget.review?.criteriaScores?.length,
                                itemBuilder: (context, index) => Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      ratingTexts[index],
                                      style: TextStyle(
                                        color: AppColor.primary,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 5,
                                    ),
                                    Text(
                                      (widget.review?.criteriaScores?[index] ?? 0).toString(),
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
                            : const SizedBox(
                          height: 35,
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
                              const WidgetSpan(
                                child: SizedBox(
                                  width: 5,
                                ),
                              ),
                              TextSpan(
                                text: widget.review?.description ?? L10n.of(context)!.noRComment,
                                style: TextStyle(
                                  color: AppColor.paragraph,
                                  fontSize: 14,
                                ),
                              ),
                            ],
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
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text:
                                    '${L10n.of(context)!.price} ',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColor.secondary,
                                    ),
                                  ),
                                  TextSpan(
                                    text: formatPrice2(
                                        price: widget.order.price),
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.secondary,
                                    ),
                                  ),
                                ],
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
                                    widget.payment?.orderId ?? '${widget.order.id}',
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
                      MysteryOrderDetailCard(order: widget.order, isPublisher: widget.order.owner?.id == user.id),
                      if (_conversation != null)...[
                        const SizedBox(height: 10),

                        Padding(padding: EdgeInsets.symmetric(horizontal: 20),
                          child: SizedBox(
                            height: 50,
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              icon: const Icon(Icons.chat_bubble_outline),
                              label: Text(L10n.of(context)!.chatHistory),
                              onPressed: ()async=> await openChat(context),
                              style: OutlinedButton.styleFrom(
                                backgroundColor: AppColor.primary,   // 背景色
                                foregroundColor: Colors.white,       // 文字和图标颜色
                                side: BorderSide.none,               // 去掉边框
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                              ),
                            ),
                          ),),
                      ]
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
      Navigator.of(context).push(MaterialPageRoute(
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
