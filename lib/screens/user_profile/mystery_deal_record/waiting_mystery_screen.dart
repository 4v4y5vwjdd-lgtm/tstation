import 'package:flutter/material.dart';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:flutter_countdown_timer/index.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:photo_view/photo_view.dart';
import 'package:url_launcher/url_launcher.dart' as broswer;

import '../../../config/definition.dart';
import '../../../enums/mystery_order_status.dart';
import '../../../enums/order_type.dart';
import '../../../enums/service_type.dart';
import '../../../enums/supported_locale.dart';
import '../../../l10n/l10n.dart';
import '../../../models/chat_conversation.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/mystery_order.dart';
import '../../../models/mystery_payment.dart';
import '../../../models/not_completed.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/payment.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/common.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../../../widgets/custom_deal_button.dart';
import '../../../widgets/layout_box.dart';
import '../../../widgets/mystery_details_box.dart';
import '../../../widgets/navigation.dart';
import '../../../widgets/popup_menu.dart';
import '../../../widgets/screen/order_chat_screen.dart';
import '../../../widgets/screen/view_mystery_screen.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../../order/apis/mystery_api.dart';
import '../../order/apis/mystery_debate_api.dart';
import '../../order/apis/mystery_order_api.dart';
import '../deal_record/do_mystery_screen.dart';
import '../deal_record/doer_finish_screen.dart';
import '../deal_record/partner_details_screen.dart';
import '../deal_record/partner_post_deal_screen.dart';
import '../deal_record/post_mystery_screen.dart';
import '../widgets/deal_record.dart';
import '../widgets/mystery_deal_record.dart';
import '../widgets/mystery_order_detail_card.dart';
import 'mystery_finish_screen.dart';
import 'mystery_not_complete_screen.dart';
import 'mystery_reply_screen.dart';
import 'mystery_review_screen.dart';

class WaitingMysteryScreen extends StatefulWidget {
  final MysteryOrder order;
  final Partner partner;
  final bool isApplicant;
  final bool enableReminder;
  final MysteryPayment? payment;

  const WaitingMysteryScreen({
    super.key,
    required this.order,
    required this.partner,
    required this.isApplicant,
    this.enableReminder = false,
    required this.payment,
  });

  @override
  State<WaitingMysteryScreen> createState() => _WaitingMysteryScreenState();
}

class _WaitingMysteryScreenState extends State<WaitingMysteryScreen> {
  final TextEditingController controller = TextEditingController();
  String? paymentId;
  String? paymentMethod;
  String? paymentTime;
  bool doerFinish = false;
  bool covered = false;
  String? complainCount;
  int? endTime;
  List<PopupMenuEntry> popupMenuButtons = [];
  bool countdownEnded = false;
  String? partnerName;

  final bodyKey = GlobalKey();
  final floatingButtonKey = GlobalKey();
  final User user = GetIt.instance.get<User>();

  List<PopupMenuEntry<dynamic>> _buildPopupButtons() {
    final status = MysteryOrderStatus.fromId(widget.order.orderStatus!);
    List<PopupMenuEntry<dynamic>> buttons = widget.enableReminder
        ? [
            PopupMenuItem(
              value: 0,
              onTap: () => _onReminder(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    L10n.of(context)!.remindConfirm,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ]
        : [
            if (widget.isApplicant) ...[
              if (status == MysteryOrderStatus.confirm) ...[
                PopupMenuItem(
                  value: 0,
                  onTap: () {
                    _onNotComplete();
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        L10n.of(context)!.notComplete,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const PopupMenuDivider(
                  height: 0,
                ),
              ] else ...[
                PopupMenuItem(
                  value: 1,
                  onTap: () {
                    _onDispute();
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        L10n.of(context)!.proposeCancelDeal,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const PopupMenuDivider(
                  height: 0,
                ),
              ],
            ],
            PopupMenuItem(
              value: 2,
              onTap: widget.isApplicant
                  ? _onFinish
                  : countdownEnded
                      ? () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                                  MysteryFinishScreen(id: widget.order.id),
                            ),
                          );
                        }
                      : null,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    widget.isApplicant
                        ? L10n.of(context)!.done
                        : countdownEnded
                            ? L10n.of(context)!.completedOrder
                            : L10n.of(context)!.cantComplete,
                    style: TextStyle(
                      color: widget.isApplicant
                          ? Colors.black
                          : countdownEnded
                              ? Colors.black
                              : AppColor.paragraph.withOpacity(0.3),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ];
    buttons.add(
      const PopupMenuDivider(
        height: 0,
      ),
    );
    buttons.add(
      PopupMenuItem(
        value: 3,
        onTap: _onConcatTap,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Text(
              L10n.of(context)!.contact,
              style: const TextStyle(
                color: Colors.black,
                fontSize: 13,
              ),
            ),
          ],
        ),
      ),
    );
    return buttons;
  }

  @override
  void initState() {
    endTime = ((widget.order.startAt?.millisecondsSinceEpoch ?? 0) +
        (int.tryParse(Global.settings['finish_time']) ?? 0) * 60 * 1000);
    paymentId = widget.payment?.paymentId;
    paymentMethod = widget.payment?.paymentMethod;
    paymentTime = widget.payment?.paymentTime;
    doerFinish = widget.order.completedAt != null;
    Future.delayed(Duration.zero, () {
      covered = checkWidgetOverlap(bodyKey, floatingButtonKey);
      partnerName = AppLocalization.currentLocale == SupportedLocale.en
          ? '${widget.partner.title.name.en} ${widget.partner.lastname}'
          : '${widget.partner.lastname} (${widget.partner.title.name.get(AppLocalization.currentLocale!)})';
      setState(() {});
    });
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      onWillPop: () async {
        /*Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) {
            return widget.isApplicant
                ? const DoMysteryScreen(tabIndex: 2)
                : widget.order.orderStatus == MysteryOrderStatus.executing.id
                ? const PostMysteryScreen(tabIndex: 2)
                : const PostMysteryScreen(tabIndex: 2);
          }),
        );*/
        Navigator.of(context).pop();
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primary,
          elevation: 0.0,
          actions: <Widget>[
            PopupMenu(
              items: _buildPopupButtons().reversed.toList(),
            ),
          ],
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              /*Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) {
                  return widget.isApplicant
                      ? const DoMysteryScreen(tabIndex: 2)
                      : widget.order.orderStatus == MysteryOrderStatus.executing.id
                      ? const PostMysteryScreen(tabIndex: 2)
                      : const PostMysteryScreen(tabIndex: 2);
                }),
              );*/
              Navigator.of(context).pop();
            },
          ),
          title: Text(
            L10n.of(context)!.orderInfo,
            style: const TextStyle(
              fontSize: 18.0,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        resizeToAvoidBottomInset: false,
        body: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height,
              child: ScrollConfiguration(
                behavior: DisableScrollGlow(),
                child: SingleChildScrollView(
                  child: Padding(
                    key: bodyKey,
                    padding: EdgeInsets.fromLTRB(8, 8, 8, covered ? 85 : 8),
                    child: Column(
                      children: [
                        LayoutBox(
                          title: MysteryOrderStatus.fromId(
                                  widget.order.orderStatus!)
                              .getLocalizedLabel(context),
                          subtitleWidget: CustomDealButton(
                            text: L10n.of(context)!.contact,
                            onPressed: _onConcatTap,
                            color: AppColor.primary,
                            isOutlined: false,
                          ),
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                            child: Row(
                              children: [
                                Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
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
                                            '${widget.payment?.orderId}',
                                            style: TextStyle(
                                              color: AppColor.paragraph,
                                              fontSize: 14,
                                              height: 1.4,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (widget.isApplicant) ...[
                                        const SizedBox(
                                          height: 5,
                                        ),
                                        Row(
                                          children: [
                                            Text(
                                              '${L10n.of(context)!.paymentNumber}: ',
                                              style: TextStyle(
                                                color: AppColor.title,
                                                fontSize: 14,
                                              ),
                                            ),
                                            Text(
                                              paymentId ?? '',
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
                                              '${L10n.of(context)!.paymentMethod}: ',
                                              style: TextStyle(
                                                color: AppColor.title,
                                                fontSize: 14,
                                              ),
                                            ),
                                            Text(
                                              paymentMethod ?? '',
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
                                              localTimezone(
                                                      widget.payment?.paidAt) ??
                                                  paymentTime ??
                                                  '',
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
                                            localTimezone(
                                                    widget.order.createdAt) ??
                                                '',
                                            style: TextStyle(
                                              color: AppColor.paragraph,
                                              fontSize: 14,
                                              height: 1.4,
                                            ),
                                          ),
                                        ],
                                      ),
                                      if (widget.isApplicant &&
                                          widget.order.evident == null &&
                                          widget.order.completedRemark ==
                                              null &&
                                          widget.order.completedAt != null) ...[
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
                                              localTimezone(
                                                  widget.order.completedAt)!,
                                              style: TextStyle(
                                                color: AppColor.paragraph,
                                                fontSize: 14,
                                                height: 1.4,
                                              ),
                                            ),
                                          ],
                                        )
                                      ],
                                      if (widget.order.orderStatus ==
                                          MysteryOrderStatus.executing.id) ...[
                                        const SizedBox(
                                          height: 5,
                                        ),
                                        Text(
                                          widget.isApplicant
                                              ? L10n.of(context)!
                                                  .doerFinishOrderTip
                                              : L10n.of(context)!
                                                  .doerFinishOrderTip2,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColor.secondary,
                                          ),
                                        )
                                      ],
                                      if (!widget.isApplicant &&
                                          widget.order.orderStatus ==
                                              MysteryOrderStatus
                                                  .executing.id) ...[
                                        DateTime.now().isBefore(DateTime
                                                .fromMillisecondsSinceEpoch(
                                                    endTime!))
                                            ? Padding(
                                                padding: const EdgeInsets.only(
                                                    top: 5.0),
                                                child: SizedBox(
                                                  width: MediaQuery.of(context)
                                                          .size
                                                          .width *
                                                      0.9,
                                                  child: Text(
                                                    L10n.of(context)!
                                                        .finishTimeLimit(
                                                            Global.settings[
                                                                'finish_time']),
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: AppColor.secondary,
                                                    ),
                                                    maxLines: 2,
                                                  ),
                                                ),
                                              )
                                            : Container()
                                      ],
                                    ])
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        //  完成留言
                        if (widget.order.evident != null ||
                            widget.order.completedRemark != null) ...[
                          LayoutBox(
                            title: L10n.of(context)!.completedOrder,
                            child: Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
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
                                        localTimezone(
                                                widget.order.completedAt) ??
                                            '',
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
                                  Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text:
                                              '${L10n.of(context)!.detailComment}: ',
                                          style: TextStyle(
                                            color: AppColor.title,
                                            fontSize: 14,
                                          ),
                                        ),
                                        TextSpan(
                                          text: widget.order.completedRemark,
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 14,
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                  if (widget.order.evident != null) ...[
                                    const SizedBox(
                                      height: 5,
                                    ),
                                    Text(
                                      '${L10n.of(context)!.finishImage}: ',
                                      style: TextStyle(
                                        color: AppColor.title,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 8,
                                    ),
                                    GestureDetector(
                                      onTap: () {
                                        Navigator.of(context).push(
                                          PageRouteBuilder(
                                            opaque: false,
                                            barrierColor:
                                                Colors.black.withOpacity(0.7),
                                            pageBuilder: (context, animation,
                                                    secondaryAnimation) =>
                                                Stack(
                                              children: [
                                                PhotoView.customChild(
                                                  backgroundDecoration:
                                                      const BoxDecoration(
                                                          color: Colors
                                                              .transparent),
                                                  minScale: 0.7,
                                                  maxScale: 3.5,
                                                  child: Stack(
                                                    children: [
                                                      GestureDetector(
                                                        onTap: () =>
                                                            Navigator.of(
                                                                    context)
                                                                .pop(),
                                                        child: Container(
                                                            color: Colors
                                                                .transparent),
                                                      ),
                                                      Center(
                                                        child: appImage(
                                                          widget.order.evident
                                                              .toString(),
                                                        ),
                                                      )
                                                    ],
                                                  ),
                                                ),
                                                Positioned(
                                                  top: 20,
                                                  right: 10,
                                                  child: TextButton(
                                                    onPressed: () {
                                                      Navigator.of(context)
                                                          .pop();
                                                    },
                                                    style: TextButton.styleFrom(
                                                      tapTargetSize:
                                                          MaterialTapTargetSize
                                                              .shrinkWrap,
                                                      minimumSize:
                                                          const Size(0, 0),
                                                    ),
                                                    child: const Icon(
                                                      Icons.close,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                )
                                              ],
                                            ),
                                          ),
                                        );
                                      },
                                      child: Container(
                                        height: 100,
                                        width: 100,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: Colors.grey,
                                            width: 1.0,
                                          ),
                                          borderRadius: const BorderRadius.all(
                                              Radius.circular(8.0)),
                                          image: DecorationImage(
                                            image: appNetworkImage(widget
                                                .order.evident
                                                .toString()),
                                            fit: BoxFit.cover,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                        ],
                        MysteryDetailsBox(
                            order: widget.order, isOwner: !widget.isApplicant),
                        const SizedBox(
                          height: 10,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              key: floatingButtonKey,
              bottom: 20,
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.8,
                child: widget.enableReminder
                    ? widget.isApplicant
                        ? null
                        : FloatingActionButton.extended(
                            // Disable scaling animation
                            heroTag: null,
                            elevation: 0,
                            highlightElevation: 0,
                            backgroundColor: AppColor.primary.withOpacity(0.7),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5)),
                            label: Text(
                              L10n.of(context)!.remindConfirm,
                              style: const TextStyle(color: Colors.white),
                            ),
                            onPressed: () => _onReminder(),
                          )
                    : widget.isApplicant
                        ? FloatingActionButton.extended(
                            // Disable scaling animation
                            heroTag: null,
                            elevation: 0,
                            highlightElevation: 0,
                            backgroundColor: AppColor.primary.withOpacity(0.7),
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(5)),
                            label: Text(
                              L10n.of(context)!.done,
                              style: const TextStyle(
                                color: Colors.white,
                              ),
                            ),
                            onPressed: _onFinish,
                          )
                        : CountdownTimer(
                            endTime: endTime,
                            onEnd: () {
                              countdownEnded = true;
                            },
                            widgetBuilder: (context, time) =>
                                FloatingActionButton.extended(
                              // Disable scaling animation
                              heroTag: null,
                              elevation: 0,
                              highlightElevation: 0,
                              backgroundColor: time == null
                                  ? AppColor.primary
                                  : AppColor.paragraph.withOpacity(0.2),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(5)),
                              label: Text(
                                time == null
                                    ? L10n.of(context)!.completedOrder
                                    : '${time.min == null ? '00' : time.min.toString().padLeft(2, '0')} : ${time.sec.toString().padLeft(2, '0')}',
                                style: TextStyle(
                                  color: time == null
                                      ? Colors.white
                                      : AppColor.paragraph.withOpacity(0.5),
                                ),
                              ),
                              onPressed: () async {
                                if (time == null) {
                                  //  盲盒发布者完成页面
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (context) => MysteryFinishScreen(
                                          id: widget.order.id),
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onReminder() async {
    final newOrder =
        await MysteryOrderApi.getOrderById(orderId: widget.order.id);
    final orderStatus = newOrder.orderStatus != null
        ? MysteryOrderStatus.fromId(newOrder.orderStatus!)
        : null;
    if (orderStatus == MysteryOrderStatus.executing ||
        orderStatus == MysteryOrderStatus.confirm) {
      final res = await MysteryOrderApi.doReminder(orderId: newOrder.id);
      if (!mounted) return;
      genericDialog(
        context: context,
        title: L10n.of(context)!.reminded,
        msg: res,
      );
    } else if (orderStatus == MysteryOrderStatus.complete) {
      if (!mounted) return;
      genericDialog(
        context: context,
        title: L10n.of(context)!.cannotRemind,
        msg: L10n.of(context)!.dealerConfirmed,
        buttonText: L10n.of(context)!.goToReview,
        onDismissed: () async {
          final payment =
              await MysteryPayment.fetchPaymentDetails(orderId: newOrder.id);
          if (!mounted) return;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => MysteryReviewScreen(
                order: newOrder,
                partner: newOrder.applicant!,
                payment: payment,
                isOwner: true,
              ),
            ),
          );
        },
      );
    } else if (orderStatus == MysteryOrderStatus.debatable) {
      final notCompleteFuture =
          MysteryDebateApi.getDebate(orderId: newOrder.id);
      final dealFuture = MysteryApi.getDealById(id: newOrder.mysteryId);
      final notComplete = await notCompleteFuture;
      final deal = await dealFuture;
      if (!mounted) return;
      genericDialog(
        context: context,
        title: L10n.of(context)!.cannotRemind,
        msg: L10n.of(context)!.dealerNotComplete,
        buttonText: L10n.of(context)!.goToReply,
        onDismissed: () async {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => MysteryReplyScreen(
                order: newOrder,
                partner: newOrder.applicant!,
                notCompleted: notComplete,
                isOwner: true,
                deal: deal,
              ),
            ),
          );
        },
      );
    }
  }

  // 提出取消
  void _onDispute() {
    mysteryDisputeDialog(
      context: context,
      order: widget.order,
      partner: widget.partner,
      isOwner: widget.order.owner?.id == user.id,
      notComplete: false,
    );
  }

  Future<void> _onFinish() async {
    final newOrder =
        await MysteryOrderApi.getOrderById(orderId: widget.order.id);
    final status = MysteryOrderStatus.fromId(newOrder.orderStatus!);
    if (!mounted) return;
    if (status == MysteryOrderStatus.confirm ||
        status == MysteryOrderStatus.executing) {
      showPaymentVerifyDialog(
          context: context,
          title: L10n.of(context)!.completeOrder,
          onVerified: (password) async {
            await MysteryOrderApi.settled(orderId: widget.order.id)
                .then((order) {
              if (mounted) {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) => DoMysteryScreen(
                          tabIndex: 3,
                        )));
              }
            });
          });
    } else {
      genericDialog(
        context: context,
        title: L10n.of(context)!.cannotFinishDeal,
        msg: L10n.of(context)!.doerCancelled,
        onDismissed: () {
          Navigator.of(context)
              .push(
            MaterialPageRoute(
              builder: (context) => PartnerPostDealScreen(
                tabIndex: 1,
                partnerId: user.id!,
              ),
            ),
          )
              .then((value) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => const DealAppLayout(index: 4),
              ),
              (route) => false,
            );
          });
        },
      );
    }
  }

  Future<void> _onNotComplete() async {
    context.loaderOverlay.show();
    final res = await Future.wait([
      MysteryApi.getDealById(id: widget.order.mysteryId),
      MysteryPayment.fetchPaymentDetails(orderId: widget.order.id)
    ]);
    if (!mounted) return;
    context.loaderOverlay.hide();
    final deal = res[0] as MysteryDeal;
    final payment = res[1] as MysteryPayment;
    Navigator.of(context).push(MaterialPageRoute(
        builder: (context) => MysteryNotCompleteScreen(
              order: widget.order,
              deal: deal,
              payment: payment,
            )));
  }

  void _onConcatTap() async {
    context.loaderOverlay.show();
    final conversation = await ChatConversation.getChatConversation(
        ownerId: widget.order.owner!.id,
        applicantId: widget.partner.id,
        dealId: widget.order.mysteryId,
        type: OrderType.mystery.name);
    if (mounted) {
      context.loaderOverlay.hide();
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => OrderChatScreen(
                conversationUuid: conversation?.uuid,
                type: OrderType.mystery,
                dealId: widget.order.mysteryId,
                partner: widget.partner,
                isOwner: !widget.isApplicant,
              )));
    }
  }
}
