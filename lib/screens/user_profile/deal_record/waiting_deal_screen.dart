import 'dart:async';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:flutter_countdown_timer/index.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:photo_view/photo_view.dart';

import '../../../config/definition.dart';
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
import '../../../widgets/custom_deal_button.dart';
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

  Timer? _meetingTimer;
  bool _isTimeArrived = false; // 是否到达见面时间
  static const int _lockHours = 3; // 锁定时间（小时）
  static const int _maxModifyCount = 3;
  MeetingScheduleData? _meetingSchedule;
  bool _isMeetingLoading = true;
  String _userInputCode = ""; // 用户输入的对方验证码
  bool _isVerified = false;   // 本地验证是否通过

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
                if(!_isLocked)...[
                  PopupMenuItem(
                    value: 1,
                    onTap: () {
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
            PopupMenuItem(
              value: 2,
              onTap: widget.isOwner
                  ? () async {
                      final GlobalKey formKey = GlobalKey<FormState>();
                      await Order.getDealById(
                              context: context, ids: widget.order.id)
                          .then((deal) {
                        if ((deal as Order).acceptStatusId == null) {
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
                      ? () {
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
          ];
    buttons.add(
      const PopupMenuDivider(
        height: 0,
      ),
    );
    buttons.add(PopupMenuItem(
      value: 3,
      onTap: () async {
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
    _loadMeetingSchedule();

    endTime = (widget.order.startTime!.millisecondsSinceEpoch +
        (int.tryParse(Global.settings['finish_time']) ?? 0) * 60 * 1000);
    paymentId = widget.payment?.paymentId;
    paymentMethod = widget.payment?.paymentMethod;
    paymentTime = widget.payment?.paymentTime;
    doerFinish = widget.order.completeTime != null;
    Future.delayed(Duration.zero, () {
      covered = checkWidgetOverlap(bodyKey, floatingButtonKey);
      partnerName = AppLocalization.currentLocale == SupportedLocale.en
          ? '${widget.partner.title.name.en} ${widget.partner.lastname}'
          : '${widget.partner.lastname} (${widget.partner.title.name.get(AppLocalization.currentLocale!)})';
      setState(() {});
    });

    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> _loadMeetingSchedule() async {
    _meetingSchedule = await MeetingScheduleData.getMeetingSchedule(
        scheduleType: SCHEDULE_TYPE_DEAL, scheduleId: widget.order.id);

    _initMeetingTimer();
    setState(() {
      _isMeetingLoading = false;
      _isVerified = _meetingSchedule?.confirmAt != null;
      if (_isVerified && !_meetingSchedule!.verifyCode.contains(' ')) {
        final code = _meetingSchedule!.verifyCode;
        if (code.length == 8) {
          _meetingSchedule!.verifyCode = '${code.substring(0, 4)} ${code.substring(4, 8)}';
        }
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 当 App 从后台恢复时，重新检查一次时间
    if (state == AppLifecycleState.resumed) {
      _initMeetingTimer();
    }
  }

  @override
  void dispose() {
    controller.dispose();
    _meetingTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _initMeetingTimer() {
    if (_meetingSchedule == null) return;

    // 销毁旧的定时器防止重复
    _meetingTimer?.cancel();

    final now = DateTime.now();
    final targetTime = _meetingSchedule!.meetingTime;
    getIt.get<Logger>().d(now.isAfter(targetTime));
    if (now.isAfter(targetTime)) {
      // 场景 A：时间已经过了
      setState(() {
        _isTimeArrived = true;
      });
    } else {
      // 场景 B：时间还没到，计算还需要等多少秒
      final duration = targetTime.difference(now);

      _isTimeArrived = false;

      // 开启单次定时器，在到达时间的那一刻触发
      _meetingTimer = Timer(duration, () {
        if (mounted) {
          setState(() {
            _isTimeArrived = true;
          });
          // 可以在这里触发一个震动或轻微提示
          // HapticFeedback.vibrate();
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      onWillPop: () async {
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
                    padding: EdgeInsets.fromLTRB(8, 8, 8, covered ? 85 : 8),
                    child: Column(
                      children: [
                        LayoutBox(
                          title: widget.isOwner
                              ? widget.order.statusName
                              : widget.order.acceptStatusName,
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
                                                    widget.order.startTime) ??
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
                                          widget.order.completedRemarks ==
                                              null &&
                                          widget.order.completeTime !=
                                              null) ...[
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
                                      if (widget.order.acceptStatusId ==
                                          21) ...[
                                        const SizedBox(
                                          height: 5,
                                        ),
                                        Text(
                                          widget.isOwner
                                              ? L10n.of(context)!.doerFinishTip
                                              : L10n.of(context)!
                                                  .doerFinishTip2,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColor.secondary,
                                          ),
                                        )
                                      ],
                                      if (!widget.isOwner &&
                                          widget.order.acceptStatusId ==
                                              21) ...[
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
                            widget.order.acceptStatusId != 22 && !_isLocked) ...[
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
                                  onPressed: () {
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
                        _buildMeetingSection(),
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
      ),
    );
  }

  Widget _buildMeetingSection() {
    if (_isMeetingLoading) {
      return const Center(
          child: Padding(
              padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
    }

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // --- A. 始终显示的常驻提示 (Static Guide) ---
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.gpp_good, size: 20, color: AppColor.secondary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '若為面交請買家設定見面時間，平台保障雙方安全。到約定見面時間，系統會自動顯示對方近照及驗證碼，供雙方核對身份。',
                    style: TextStyle(
                        fontSize: 13, color: AppColor.title, height: 1.5),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          // --- B. 动态操作区 ---
          if (_meetingSchedule == null) ...[
            // 场景：未设定时间
            if (widget.isOwner)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(8),
                  child: CustomDealButton(
                    text: '設定見面時間',
                    onPressed: () => _showDateTimePicker(context),
                    color: AppColor.primary,
                    isOutlined: false,
                    fontSize: 16,
                    height: 40,
                  ),
                ),
              )

            else
              const Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 10),
                  child: Text('等待買家設定見面時間...',
                      style: TextStyle(color: Colors.grey, fontSize: 13)),
                ),
              ),
          ] else ...[
            _buildScheduleDetailContent(),
          ],
        ],
      ),
    );
  }

  Widget _buildScheduleDetailContent() {
    final now = DateTime.now();
    final bool isLocked = now.isAfter(
        _meetingSchedule!.meetingTime.subtract(const Duration(hours: 3)));
    final int remaining = _meetingSchedule!.modificationRemaining;

    return Column(
      children: [
        // 时间卡片
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 10),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey.withOpacity(0.1)),
            borderRadius: BorderRadius.circular(12),
            color: Colors.grey.withOpacity(0.02),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.access_time_filled, size: 18, color: AppColor.secondary),
                  const SizedBox(width: 8),
                  Text(
                    DateFormat('yyyy-MM-dd HH:mm').format(_meetingSchedule!.meetingTime),
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColor.title),
                  ),
                ],
              ),
              if (isLocked && !_isTimeArrived)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _buildTag('時間已鎖定', AppColor.secondary),
                ),
            ],
          ),
        ),

        // 验证码显示（到达时间后自动弹出）
        if (_isTimeArrived) ...[
          const SizedBox(height: 16),
          _buildVerifyCodeArea(),
        ],

        // 修改按钮（如果有剩余次数且未锁定）
        if (!isLocked && remaining > 0 && widget.isOwner)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: TextButton.icon(
              onPressed: () => _showDateTimePicker(context),
              icon: const Icon(Icons.history, size: 16),
              label: Text('修改時間 (剩餘 $remaining 次)'),
              style:
                  TextButton.styleFrom(minimumSize: const Size.fromHeight(40)),
            ),
          ),

        if (remaining <= 0 && widget.isOwner)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('修改次數已耗盡',
                style: TextStyle(color: Colors.red, fontSize: 12)),
          ),
      ],
    );
  }

  Widget _buildVerifyCodeArea() {
    // 根据角色获取自己的显示码（带掩码）
    final String myDisplayCode = _meetingSchedule!.verifyCode;

    return Column(
      children: [
        // 1. 身份核對框
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _isVerified ? Colors.green.withOpacity(0.05) : Colors.blue.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _isVerified ? Colors.green.withOpacity(0.2) : Colors.blue.withOpacity(0.1)),
          ),
          child: Column(
            children: [
              Text(_isVerified ? '身份核對成功' : '雙方身份核對',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: _isVerified ? Colors.green : Colors.blue)),
              const SizedBox(height: 15),

              // 自己的验证码展示
              const Text('您的验证码 (提供給對方)', style: TextStyle(fontSize: 11, color: Colors.grey)),
              const SizedBox(height: 4),
              Text(myDisplayCode, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 4)),

              const Padding(padding: EdgeInsets.symmetric(vertical: 12), child: Divider()),

              if (!_isVerified) ...[
                // 2. 输入对方的验证码
                const Text('請輸入對方手機顯示的 4 位驗證碼', style: TextStyle(fontSize: 12)),
                const SizedBox(height: 12),
                SizedBox(
                  width: 200,
                  child: TextField(
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 10),
                    decoration: InputDecoration(
                      counterText: '',
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                      hintText: '0000',
                      hintStyle: TextStyle(color: Colors.grey.withOpacity(0.3)),
                    ),
                    onChanged: (val) {
                      if (val.length == 4) _handleVerify(val);
                    },
                  ),
                ),
              ] else ...[
                // 3. 验证成功显示完整码
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.check_circle, color: Colors.green, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      '完整验证码: ${_meetingSchedule!.verifyCode}',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.green),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),

        // 对方照片 (始终显示供核对)
        if (_meetingSchedule!.partnerSelfie != null) ...[
          const SizedBox(height: 16),
          const Text('對方近照核對', style: TextStyle(fontSize: 12, color: Colors.grey)),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: appImage(_meetingSchedule!.partnerSelfie!,
                height: 200, width: double.infinity, fit: BoxFit.cover),
          ),
        ]
      ],
    );
  }

// 处理验证逻辑
  void _handleVerify(String input) async {
    context.loaderOverlay.show();
    try {
      // 调用后端接口
      final response = await MeetingScheduleData.confirmed(scheduleType: SCHEDULE_TYPE_DEAL, scheduleId: widget.order.id, input: input);
      final res = await MeetingScheduleData.getMeetingSchedule(scheduleType: SCHEDULE_TYPE_DEAL, scheduleId: widget.order.id);
      if (response != null) {
        AppToast.success('验证成功');
        setState(() {
          _isVerified = true;
          _meetingSchedule = res;
          // 更新模型中的完整验证码
          if (widget.isOwner) {

            final myPart = _meetingSchedule!.verifyCode.substring(0, 4);
            _meetingSchedule!.verifyCode = '$myPart $input';
          } else {

            final myPart = _meetingSchedule!.verifyCode.substring(5, 9);
            _meetingSchedule!.verifyCode = '$input $myPart';
          }
        });
      } else {
        AppToast.alert('验证码不匹配，请重新核对');
      }
    } catch (e) {
      AppToast.alert('网络请求失败');
    } finally {
      context.loaderOverlay.hide();
    }
  }

  bool get _isLocked {
    if (_meetingSchedule == null) return false;

    final now = DateTime.now();
    // 计算锁定开始的时间点：约定时间减去 3 小时
    final lockStart = _meetingSchedule!.meetingTime.subtract(const Duration(hours: 3));

    // 如果当前时间在锁定点之后，则返回 true
    return now.isAfter(lockStart);
  }

  // 状态标签
  Widget _buildTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(4)),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 11, fontWeight: FontWeight.bold)),
    );
  }

  Future<void> _showDateTimePicker(BuildContext context) async {
    final int remaining =
        _meetingSchedule?.modificationRemaining ?? _maxModifyCount;

    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(hours: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      helpText: '設定見面日期 (剩餘 $remaining 次)',
      cancelText: '取消',
      confirmText: '下一步',
    );

    if (pickedDate == null || !mounted) return;
    final now = DateTime.now();
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: now.hour, minute: now.minute),
      initialEntryMode: TimePickerEntryMode.input,
      helpText: '設定見面時間',
    );

    if (pickedTime == null) return;

    final selectedDateTime = DateTime(pickedDate.year, pickedDate.month,
        pickedDate.day, pickedTime.hour, pickedTime.minute);

    _showConfirmDialog(selectedDateTime);
  }

  void _showConfirmDialog(DateTime selectedTime) {
    final timeStr = DateFormat('yyyy-MM-dd HH:mm').format(selectedTime);
    final int usedCount = _meetingSchedule?.modificationCount ?? 0;
    final bool isFirstTime = _meetingSchedule == null;

    final int remainingAfter = isFirstTime
        ? _maxModifyCount
        : (_maxModifyCount - usedCount - 1);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('確認提交時間'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('約定時間：'),
            Text(timeStr,
                style:  TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColor.secondary,
                    fontSize: 18)),
            const Divider(height: 30),
            if(isFirstTime)...[
              Text('• 首次設定不計入修改次數', style: TextStyle(fontSize: 13, color: AppColor.primary)),
              Text('• 設定後您還有 $_maxModifyCount 次修改機會', style: const TextStyle(fontSize: 13)),
            ]else...[
              Text('• 累計已修改：$usedCount 次', style: const TextStyle(fontSize: 13)),
              Text(
                remainingAfter > 0
                    ? '• 提交後剩餘：$remainingAfter 次機會'
                    : '• 注意：這是最後一次修改機會！',
                style: TextStyle(
                    fontSize: 13,
                    color: remainingAfter > 0 ? Colors.black : Colors.red,
                    fontWeight:
                    remainingAfter > 0 ? FontWeight.normal : FontWeight.bold),
              ),
            ]
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context), child: const Text('返回')),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _submitMeetingTime(selectedTime);
            },
            child: const Text('確認發送'),
          ),
        ],
      ),
    );
  }

  Future<void> _submitMeetingTime(DateTime selectedTime) async {
    context.loaderOverlay.show();
    try {
      final res = await MeetingScheduleData.setMeetingSchedule(
        scheduleType: SCHEDULE_TYPE_DEAL,
        scheduleId: widget.order.id,
        meetingTime: selectedTime,
      );
      if (res != null) {
        AppToast.success('设定成功');
        setState(() {
          _meetingSchedule = res;
          _isMeetingLoading = false;
        });
      }
    } finally {
      if (mounted) {
        context.loaderOverlay.hide();
      }
    }
  }
}
