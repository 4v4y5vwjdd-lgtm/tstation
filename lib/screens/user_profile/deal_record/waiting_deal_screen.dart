import 'dart:async';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:photo_view/photo_view.dart';

import '../../../config/definition.dart';
import '../../../enums/meeting_status.dart';
import '../../../enums/order_type.dart';
import '../../../enums/supported_locale.dart';
import '../../../l10n/l10n.dart';
import '../../../models/chat_conversation.dart';
import '../../../models/meeting_schedule_data.dart';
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
import '../../../widgets/composes/order_meetup_section.dart';
import '../../../widgets/layout_box.dart';
import '../../../widgets/navigation.dart';
import '../../../widgets/popup_menu.dart';
import '../../../widgets/screen/order_chat_screen.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../../authentication/authentication_screen.dart';
import '../widgets/deal_record.dart';
import 'doer_finish_screen.dart';
import 'partner_post_deal_screen.dart';
import 'reply_screen.dart';
import 'review_screen.dart';

/// For status: 14 (dealer waiting), 22 (doer doing), 23 (doer waiting confirmation) -- processing deal
class WaitingDealScreen extends StatefulWidget {
  final Order order;
  final Partner partner;
  final bool isOwner;
  final bool enableReminder;
  final Payment? payment;

  const WaitingDealScreen({
    super.key,
    required this.order,
    required this.partner,
    required this.isOwner,
    this.enableReminder = false,
    required this.payment,
  });

  @override
  State<WaitingDealScreen> createState() => _WaitingDealScreenState();
}

class _WaitingDealScreenState extends State<WaitingDealScreen>
    with WidgetsBindingObserver {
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

  final _lockHours = 3;
  MeetingScheduleData? _meetingSchedule;
  bool _isLocked = false;

  final GlobalKey<OrderMeetupSectionState> _meetupKey =
      GlobalKey<OrderMeetupSectionState>();

  List<PopupMenuEntry<dynamic>> _buildPopupButtons() {
    List<PopupMenuEntry<dynamic>> buttons = widget.enableReminder
        ? [
            PopupMenuItem(
              value: 0,
              onTap: () async {
                await Order.getDealById(context: context, ids: widget.order.id)
                    .then((deal) async {
                  if ((deal as Order).statusId == 14 &&
                      deal.acceptStatusId == 22) {
                    await Order.finishDealreminder(id: deal.id).then(
                      (res) => genericDialog(
                        context: context,
                        title: L10n.of(context)!.reminded,
                        msg: res,
                      ),
                    );
                  } else if (deal.acceptStatusId == 32) {
                    NotCompleted? notCompleted =
                        await Order.fetchNotCompleted(id: deal.id);
                    if (!mounted) return;
                    genericDialog(
                      context: context,
                      title: L10n.of(context)!.cannotRemind,
                      msg: L10n.of(context)!.dealerNotComplete,
                      buttonText: L10n.of(context)!.goToReply,
                      onDismissed: () async {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => ReplyScreen(
                              order: deal,
                              partner: deal.owner!,
                              payment: deal.payment,
                              isOwner: false,
                              notCompleted: notCompleted!,
                            ),
                          ),
                        );
                      },
                    );
                  } else if (deal.statusId == 15) {
                    if (!mounted) return;
                    genericDialog(
                      context: context,
                      title: L10n.of(context)!.cannotRemind,
                      msg: L10n.of(context)!.dealerConfirmed,
                      buttonText: L10n.of(context)!.goToReview,
                      onDismissed: () async {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => ReviewScreen(
                              order: deal,
                              partner: deal.owner!,
                              payment: deal.payment,
                              isOwner: false,
                            ),
                          ),
                        );
                      },
                    );
                  }
                });
              },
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
            if (widget.isOwner) ...[
              if (widget.order.acceptStatusId == 22) ...[
                PopupMenuItem(
                  value: 0,
                  onTap: () {
                    dealDisputeDialog(
                      context: context,
                      order: widget.order,
                      partner: widget.partner,
                      isOwner: widget.isOwner,
                      notComplete: true,
                    );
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
                if (!_isLocked) ...[
                  PopupMenuItem(
                    value: 1,
                    onTap: () async {
                      final canCancel = await _cancelAction();
                      if (!canCancel) return;
                      if (!mounted) return;
                      dealDisputeDialog(
                        context: context,
                        order: widget.order,
                        partner: widget.partner,
                        isOwner: widget.isOwner,
                        notComplete: false,
                      );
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
                ]
              ],
            ],
            if (_isVerify) ...[
              PopupMenuItem(
                value: 2,
                onTap: widget.isOwner
                    ? () async {
                        final completed = await _completedAction();
                        if (!completed) return;
                        if (!mounted) return;
                        final GlobalKey formKey = GlobalKey<FormState>();
                        await Order.getDealById(
                                context: context, ids: widget.order.id)
                            .then((deal) {
                          if ((deal as Order).acceptStatusId == null) {
                            if (!mounted) return;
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
                                      builder: (context) =>
                                          const DealAppLayout(index: 4),
                                    ),
                                    (route) => false,
                                  );
                                });
                              },
                            );
                          } else {
                            if (!mounted) return;
                            finishDealDialog(
                              context: context,
                              order: deal,
                              partner: deal.finalApplicant!,
                              formKey: formKey as GlobalKey<FormState>,
                              controller: controller,
                            );
                          }
                        });
                      }
                    : countdownEnded
                        ? () async {
                            final canCompleted = await _completedAction();
                            if (!canCompleted) return;
                            if (!context.mounted) return;
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    DoerFinishScreen(id: widget.order.id),
                              ),
                            );
                          }
                        : null,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      widget.isOwner
                          ? L10n.of(context)!.done
                          : countdownEnded
                              ? L10n.of(context)!.completeDeal
                              : L10n.of(context)!.cantComplete,
                      style: TextStyle(
                        color: widget.isOwner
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
              const PopupMenuDivider(
                height: 0,
              ),
            ]
          ];
    buttons.add(PopupMenuItem(
      value: 3,
      onTap: () async {
        await _toChat();
      },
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
    ));
    return buttons;
  }

  @override
  void initState() {
    endTime = (widget.order.startTime!.millisecondsSinceEpoch +
        (int.tryParse(Global.settings['finish_time']) ?? 0) * 60 * 1000);
    paymentId = widget.payment?.paymentId;
    paymentMethod = widget.payment?.paymentMethod;
    paymentTime = widget.payment?.paymentTime;
    doerFinish = widget.order.completeTime != null;
    Future.delayed(Duration.zero, () {
      _checkCountdown();

      // covered = checkWidgetOverlap(bodyKey, floatingButtonKey);
      partnerName = AppLocalization.currentLocale == SupportedLocale.en
          ? '${widget.partner.title.name.en} ${widget.partner.lastname}'
          : '${widget.partner.lastname} (${widget.partner.title.name.get(AppLocalization.currentLocale!)})';
      setState(() {});
    });

    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> _toChat() async {
    context.loaderOverlay.show();
    final conversation = await ChatConversation.getChatConversation(
        ownerId: widget.order.owner!.id,
        applicantId: widget.partner.id,
        dealId: widget.order.id,
        type: OrderType.deal.name);
    if (mounted) {
      context.loaderOverlay.hide();
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => OrderChatScreen(
                conversationUuid: conversation?.uuid,
                type: OrderType.deal,
                dealId: widget.order.id,
                partner: widget.partner,
                isOwner: widget.isOwner,
              )));
    }
  }

  @override
  void dispose() {
    controller.dispose();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      onWillPop: () async {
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
                  return widget.isOwner
                      ? const PostDealRecordsScreen(tabIndex: 2)
                      : widget.order.acceptStatusId == 21
                          ? const DoDealRecordsScreen(tabIndex: 1)
                          : const DoDealRecordsScreen(tabIndex: 2);
                }),
              );*/
              Navigator.of(context).pop();
            },
          ),
          title: Text(
            widget.isOwner
                ? L10n.of(context)!.postDeal
                : L10n.of(context)!.doDeal,
            style: const TextStyle(
              fontSize: 18.0,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        resizeToAvoidBottomInset: true,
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
                    padding: EdgeInsets.fromLTRB(8, 8, 8, 8),
                    child: Column(
                      children: [
                        LayoutBox(
                          title: widget.isOwner
                              ? widget.order.statusName
                              : widget.order.acceptStatusName,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        '${L10n.of(context)!.transactionNumber}: ',
                                        style: TextStyle(
                                          color: AppColor.title,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        //  改为order_id
                                        '${widget.payment?.orderId}',
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (widget.isOwner) ...[
                                    const SizedBox(
                                      height: 5,
                                    ),
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${L10n.of(context)!.paymentNumber}: ',
                                          style: TextStyle(
                                            color: AppColor.title,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Expanded(
                                            child: Text(
                                          paymentId ?? '',
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 14,
                                            height: 1.4,
                                          ),
                                        )),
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
                                        localTimezone(widget.order.startTime) ??
                                            '',
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (widget.isOwner &&
                                      widget.order.evident == null &&
                                      widget.order.completedRemarks == null &&
                                      widget.order.completeTime != null) ...[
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
                                              widget.order.completeTime)!,
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 14,
                                            height: 1.4,
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                  if (widget.order.acceptStatusId == 21) ...[
                                    const SizedBox(
                                      height: 5,
                                    ),
                                    Text(
                                      widget.isOwner
                                          ? L10n.of(context)!.doerFinishTip
                                          : L10n.of(context)!.doerFinishTip2,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppColor.secondary,
                                      ),
                                    )
                                  ],
                                  if (!widget.isOwner &&
                                      widget.order.acceptStatusId == 21) ...[
                                    DateTime.now().isBefore(
                                            DateTime.fromMillisecondsSinceEpoch(
                                                endTime!))
                                        ? Padding(
                                            padding:
                                                const EdgeInsets.only(top: 5.0),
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
                                ]),
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        if (widget.order.evident != null ||
                            widget.order.completedRemarks != null) ...[
                          LayoutBox(
                            title: L10n.of(context)!.completeDeal,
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
                                                widget.order.completeTime) ??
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
                                          text: widget.order.completedRemarks,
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
                                    // TODO 显示完成证明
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
                                                        ),
                                                      ],
                                                    )),
                                                Positioned(
                                                  top: 20,
                                                  right: 10,
                                                  child: TextButton(
                                                      onPressed: () {
                                                        Navigator.of(context)
                                                            .pop();
                                                      },
                                                      style:
                                                          TextButton.styleFrom(
                                                        tapTargetSize:
                                                            MaterialTapTargetSize
                                                                .shrinkWrap,
                                                        minimumSize:
                                                            const Size(0, 0),
                                                      ),
                                                      child: SafeArea(
                                                        child: const Icon(
                                                          Icons.close,
                                                          color: Colors.white,
                                                        ),
                                                      )),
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
                        LayoutBox(
                          title: L10n.of(context)!.dealDetail,
                          child: DealRecord(
                            order: widget.order,
                            disableDate: true,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      ViewOrderScreen(order: widget.order),
                                ),
                              );
                            },
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        if (!widget.isOwner &&
                            widget.order.acceptStatusId != 22 &&
                            !_isLocked) ...[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Text(
                                    L10n.of(context)!.cancelDealTip,
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 5),
                                OutlinedButton(
                                  style: ButtonStyle(
                                    padding: WidgetStateProperty.all(
                                      EdgeInsets.zero,
                                    ),
                                    tapTargetSize:
                                        MaterialTapTargetSize.shrinkWrap,
                                    minimumSize:
                                        WidgetStateProperty.all(Size.zero),
                                    side: WidgetStateProperty.all(
                                      BorderSide(
                                        color: AppColor.paragraph,
                                      ),
                                    ),
                                    shape: WidgetStateProperty.all(
                                      RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                    ),
                                  ),
                                  onPressed: () async {
                                    final canCancel = await _cancelAction();
                                    if (!canCancel) return;
                                    if (!context.mounted) return;
                                    dealDisputeDialog(
                                      context: context,
                                      order: widget.order,
                                      partner: widget.partner,
                                      isOwner: false,
                                      notComplete: false,
                                    );
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 3.0,
                                      horizontal: 8,
                                    ),
                                    child: Text(
                                      L10n.of(context)!.proposeCancelDeal,
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        if (!doerFinish)
                          OrderMeetupSection(
                            key: _meetupKey,
                            orderId: widget.order.id,
                            isOwner: widget.isOwner,
                            scheduleType: SCHEDULE_TYPE_DEAL,
                            onStatusChanged: (schedule) {
                              setState(() {
                                _meetingSchedule = schedule;
                                _isLocked = _currentIsLocked;
                              });
                            },
                            onOrderCompleted: countdownEnded
                                ? () async {
                                    final canCompleted =
                                        await _completedAction();
                                    if (!canCompleted) return;
                                    if (!context.mounted) return;
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => DoerFinishScreen(
                                            id: widget.order.id),
                                      ),
                                    );
                                  }
                                : null,
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            // Positioned(
            //   key: floatingButtonKey,
            //   bottom: 20,
            //   child: SizedBox(
            //     width: MediaQuery.of(context).size.width * 0.8,
            //     child: widget.enableReminder
            //         ? widget.isOwner
            //             ? null
            //             : FloatingActionButton.extended(
            //                 // Disable scaling animation
            //                 heroTag: null,
            //                 elevation: 0,
            //                 highlightElevation: 0,
            //                 backgroundColor: AppColor.primary.withOpacity(0.7),
            //                 shape: RoundedRectangleBorder(
            //                     borderRadius: BorderRadius.circular(5)),
            //                 label: Text(
            //                   L10n.of(context)!.remindConfirm,
            //                   style: const TextStyle(color: Colors.white),
            //                 ),
            //                 onPressed: () async {
            //                   await Order.getDealById(
            //                           context: context, ids: widget.order.id)
            //                       .then((deal) async {
            //                     if ((deal as Order).statusId == 14 &&
            //                         deal.acceptStatusId == 22) {
            //                       await Order.finishDealreminder(id: deal.id)
            //                           .then(
            //                         (res) => genericDialog(
            //                           context: context,
            //                           title: L10n.of(context)!.reminded,
            //                           msg: res,
            //                         ),
            //                       );
            //                     } else if (deal.acceptStatusId == 32) {
            //                       NotCompleted? notCompleted =
            //                           await Order.fetchNotCompleted(
            //                               id: deal.id);
            //                       if (!context.mounted) return;
            //                       genericDialog(
            //                         context: context,
            //                         title: L10n.of(context)!.cannotRemind,
            //                         msg: L10n.of(context)!.dealerNotComplete,
            //                         buttonText: L10n.of(context)!.goToReply,
            //                         onDismissed: () async {
            //                           Navigator.of(context).pushReplacement(
            //                             MaterialPageRoute(
            //                               builder: (context) => ReplyScreen(
            //                                 order: deal,
            //                                 partner: deal.owner!,
            //                                 payment: deal.payment,
            //                                 isOwner: false,
            //                                 notCompleted: notCompleted!,
            //                               ),
            //                             ),
            //                           );
            //                         },
            //                       );
            //                     } else if (deal.statusId == 15) {
            //                       if (!context.mounted) return;
            //                       genericDialog(
            //                         context: context,
            //                         title: L10n.of(context)!.cannotRemind,
            //                         msg: L10n.of(context)!.dealerConfirmed,
            //                         buttonText: L10n.of(context)!.goToReview,
            //                         onDismissed: () async {
            //                           Navigator.of(context).pushReplacement(
            //                             MaterialPageRoute(
            //                               builder: (context) => ReviewScreen(
            //                                 order: deal,
            //                                 partner: deal.owner!,
            //                                 payment: deal.payment,
            //                                 isOwner: false,
            //                               ),
            //                             ),
            //                           );
            //                         },
            //                       );
            //                     }
            //                   });
            //                 },
            //               )
            //         : widget.isOwner
            //             ? FloatingActionButton.extended(
            //                 // Disable scaling animation
            //                 heroTag: null,
            //                 elevation: 0,
            //                 highlightElevation: 0,
            //                 backgroundColor: AppColor.primary.withOpacity(0.7),
            //                 shape: RoundedRectangleBorder(
            //                     borderRadius: BorderRadius.circular(5)),
            //                 label: Text(
            //                   L10n.of(context)!.done,
            //                   style: const TextStyle(
            //                     color: Colors.white,
            //                   ),
            //                 ),
            //                 onPressed: () async {
            //                   final GlobalKey formKey = GlobalKey<FormState>();
            //                   finishDealDialog(
            //                     context: context,
            //                     order: widget.order,
            //                     partner: widget.order.finalApplicant!,
            //                     formKey: formKey as GlobalKey<FormState>,
            //                     controller: controller,
            //                   );
            //                 },
            //               )
            //             : CountdownTimer(
            //                 endTime: endTime,
            //                 onEnd: () {
            //                   countdownEnded = true;
            //                 },
            //                 widgetBuilder: (context, time) =>
            //                     FloatingActionButton.extended(
            //                   // Disable scaling animation
            //                   heroTag: null,
            //                   elevation: 0,
            //                   highlightElevation: 0,
            //                   backgroundColor: time == null
            //                       ? AppColor.primary
            //                       : AppColor.paragraph.withOpacity(0.2),
            //                   shape: RoundedRectangleBorder(
            //                       borderRadius: BorderRadius.circular(5)),
            //                   label: Text(
            //                     time == null
            //                         ? L10n.of(context)!.completeDeal
            //                         : '${time.min == null ? '00' : time.min.toString().padLeft(2, '0')} : ${time.sec.toString().padLeft(2, '0')}',
            //                     style: TextStyle(
            //                       color: time == null
            //                           ? Colors.white
            //                           : AppColor.paragraph.withOpacity(0.5),
            //                     ),
            //                   ),
            //                   onPressed: () async {
            //                     if (time == null) {
            //                       Navigator.of(context).push(
            //                         MaterialPageRoute(
            //                           builder: (context) =>
            //                               DoerFinishScreen(id: widget.order.id),
            //                         ),
            //                       );
            //                     }
            //                   },
            //                 ),
            //               ),
            //   ),
            // ),
          ],
        ),
        bottomNavigationBar: _buildBottomStickyBar(),
      ),
    );
  }

  Widget _buildBottomStickyBar() {
    bool needsSchedule = _meetingSchedule == null ||
        _meetingSchedule!.status == MeetingStatus.cancelled;

    String leftBtnText = '取消';
    VoidCallback? leftBtnAction = _isLocked ? null : _handleCancelOrder;


    String rightBtnText;
    final Future<void> Function()? rightBtnAction;

    if (!needsSchedule) {
      if (widget.isOwner) {
        rightBtnText = '預約時間';
        rightBtnAction =
            () async
            {
              await _meetupKey.currentState?.showDateTimePicker(context);};
      } else {
        rightBtnText = '取消預約';
        rightBtnAction = _isLocked
            ? null
            : () async=> await _meetupKey.currentState?.handleDoerCancel();
      }
    } else {
      rightBtnText = '確認完成';

      if (widget.isOwner) {
        rightBtnAction = ()async => _handleConfirmTask();
      } else {
        if (countdownEnded) {
          rightBtnAction = () async=> _handleConfirmTask();
        } else {
          rightBtnText = L10n.of(context)!.cantComplete;
          rightBtnAction = null;
        }
      }
    }

    return Container(
      padding: EdgeInsets.fromLTRB(
          16, 10, 16, MediaQuery.of(context).padding.bottom + 10),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2))
        ],
      ),
      child: Row(
        children: [
          Expanded(
            flex: 2,
            child: OutlinedButton(
              onPressed: leftBtnAction,
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                    color: leftBtnAction == null
                        ? Colors.grey.shade300
                        : AppColor.paragraph),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(leftBtnText,
                  style: TextStyle(
                      color: leftBtnAction == null
                          ? Colors.grey
                          : AppColor.paragraph)),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: ElevatedButton.icon(
              onPressed: () => _toChat(),
              icon: const Icon(Icons.chat_bubble_outline, size: 18),
              label: Text(L10n.of(context)!.contact),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.url,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: ElevatedButton(
              onPressed: rightBtnAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: rightBtnAction == null
                    ? Colors.grey.shade400
                    : AppColor.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8)),
              ),
              child: Text(rightBtnText),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleCancelOrder() async {
    final canCancel = await _cancelAction();
    if (!canCancel) return;
    if (!mounted) return;
    dealDisputeDialog(
      context: context,
      order: widget.order,
      partner: widget.partner,
      isOwner: widget.isOwner,
      notComplete: false,
    );
  }

// 處理右下角按鈕點擊
  void _handleBottomRightAction(bool needsSchedule) {
    if (needsSchedule) {
      _meetupKey.currentState?.showDateTimePicker(context);
    } else {
      // 否則跳轉至完成頁面
      _handleConfirmTask();
    }
  }

// 確認完成的跳轉邏輯
  void _handleConfirmTask() async {
    if (widget.isOwner) {
      final completed = await _completedAction();
      if (!completed) return;
      if (!mounted) return;
      final GlobalKey formKey = GlobalKey<FormState>();
      await Order.getDealById(context: context, ids: widget.order.id)
          .then((deal) {
        if ((deal as Order).acceptStatusId == null) {
          if (!mounted) return;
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
        } else {
          if (!mounted) return;
          finishDealDialog(
            context: context,
            order: deal,
            partner: deal.finalApplicant!,
            formKey: formKey as GlobalKey<FormState>,
            controller: controller,
          );
        }
      });
    } else {
      final canCompleted = await _completedAction();
      if (!canCompleted) return;
      if (!context.mounted) return;
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => DoerFinishScreen(id: widget.order.id),
        ),
      );
    }
  }

  bool get _currentIsLocked {
    if (_meetingSchedule == null) return false;
    if (_meetingSchedule!.isLocked) return true;
    if (_meetingSchedule!.status == MeetingStatus.confirmed) return true;
    if (_meetingSchedule!.status == MeetingStatus.pending) {
      final lockStart =
          _meetingSchedule!.meetingTime.subtract(Duration(hours: _lockHours));
      return DateTime.now().isAfter(lockStart);
    }
    return false;
  }

  bool _canCancel(MeetingScheduleData? schedule) {
    if (schedule == null) return true;
    if (schedule.isLocked) return false;
    if (schedule.status == MeetingStatus.confirmed) return false;
    if (schedule.status == MeetingStatus.cancelled) return true;
    if (schedule.status == MeetingStatus.pending) {
      final lockStart =
          schedule.meetingTime.subtract(Duration(hours: _lockHours));
      return !DateTime.now().isAfter(lockStart);
    }
    return false;
  }

  Future<bool> _cancelAction() async {
    context.loaderOverlay.show();
    try {
      final schedule = await MeetingScheduleData.getMeetingSchedule(
          scheduleType: SCHEDULE_TYPE_DEAL, scheduleId: widget.order.id);
      if (!_canCancel(schedule)) {
        AppToast.alert('无法取消');
        setState(() {
          _meetingSchedule = schedule;
          _isLocked = _currentIsLocked;
        });
        return false;
      }
      return true;
    } catch (e, s) {
      getIt.get<Logger>().e(e, stackTrace: s);
      return false;
    } finally {
      if (mounted) context.loaderOverlay.hide();
    }
  }

  Future<bool> _completedAction() async {
    context.loaderOverlay.show();
    try {
      final schedule = await MeetingScheduleData.getMeetingSchedule(
          scheduleType: SCHEDULE_TYPE_DEAL, scheduleId: widget.order.id);
      if (!_canCompleted(schedule)) {
        AppToast.alert('无法完成订单, 请先完成面交验证');
        setState(() {
          _meetingSchedule = schedule;
          _isLocked = _currentIsLocked;
        });
        return false;
      }
      return true;
    } catch (e, s) {
      getIt.get<Logger>().e(e, stackTrace: s);
      AppToast.alert('错误, 请重试');
      return false;
    } finally {
      if (mounted) context.loaderOverlay.hide();
    }
  }

  bool _canCompleted(MeetingScheduleData? schedule) {
    if (schedule == null) return true;
    if (schedule.status == MeetingStatus.cancelled) return true;
    if (schedule.status == MeetingStatus.pending) return false;
    if (schedule.confirmAt != null) return true;
    return false;
  }

  bool get _isVerify {
    if (_meetingSchedule == null) return true;
    if (_meetingSchedule!.status == MeetingStatus.cancelled) return true;
    return _meetingSchedule!.confirmAt != null;
  }

  void _checkCountdown() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now >= endTime!) {
      countdownEnded = true;
    } else {
      countdownEnded = false;
      Future.delayed(Duration(milliseconds: endTime! - now), () {
        if (mounted) {
          setState(() {
            countdownEnded = true;
          });
        }
      });
    }
  }
}
