import 'dart:async';
import 'dart:io' show Platform;

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_countdown_timer/current_remaining_time.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:get_it/get_it.dart';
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
import '../../../widgets/composes/order_expandable_info.dart';
import '../../../widgets/composes/order_meetup_section.dart';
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
import '../../jury/jury_dispute_entry.dart';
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

  MeetingScheduleData? _meetingSchedule;
  bool _isLocked = false;
  bool _isTimeArrived = false;
  Timer? _timeoutTimer;
  int? finishedTime;
  bool isApiCalling = false;
  final GlobalKey<OrderMeetupSectionState> _meetupKey =
      GlobalKey<OrderMeetupSectionState>();

  List<PopupMenuEntry<dynamic>> _buildPopupButtons() {
    List<PopupMenuEntry<dynamic>> buttons = widget.enableReminder
        ? [
            PopupMenuItem(
              value: 0,
              onTap: _handleReminder,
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
                if (!_isLocked || _isTimeout) ...[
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
            if (_isVerify || _isTimeout) ...[
              PopupMenuItem(
                value: 2,
                onTap: widget.isOwner
                    ? () async {
                        await _handleFinished();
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
    if (_meetingSchedule?.confirmAt != null &&
        widget.isOwner &&
        widget.order.acceptStatusId != 22) {
      buttons.addAll([
        const PopupMenuDivider(
          height: 0,
        ),
        PopupMenuItem(
          value: 4,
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
      ]);
    }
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
      if (doerFinish) {
        finishedTime = (widget.order.completeTime!.millisecondsSinceEpoch +
            (int.tryParse(Global.settings['complete_time']) ?? 0) * 60 * 1000);
        _checkAutoFinish();
      }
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
        applicantId: widget.order.finalApplicant!.id,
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
              Navigator.of(context).pop();
            },
          ),
          title: Text(
            L10n.of(context)!.orderContent,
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
                        OrderExpandableInfo(
                          order: widget.order,
                          isOwner: widget.isOwner,
                          payment: widget.payment,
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
                            priceColor: AppColor.primary,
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
                              _initTimeoutTimer();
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
                            onTimeArrived: (isTimeArrived) {
                              setState(() {
                                _isTimeArrived = isTimeArrived;
                              });
                            },
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        bottomNavigationBar: _buildBottomStickyBar(),
      ),
    );
  }

  Widget _buildBottomStickyBar() {
    bool needsSchedule = _isVerify || _isTimeout;
    String leftBtnText =
        ((_isTimeout && widget.isOwner) || (doerFinish && widget.isOwner))
            ? L10n.of(context)!.notComplete
            : L10n.of(context)!.proposeCancelDeal;
    // 锁定但未超时
    VoidCallback? leftBtnAction =
        ((_isLocked && !_isTimeout) || (!widget.isOwner && doerFinish))
            ? null
            : _handleCancelOrder;
    String rightBtnText;
    final Future<void> Function()? rightBtnAction;

    if (!needsSchedule) {
      // 未验证
      if (widget.isOwner) {
        rightBtnText = _meetingSchedule == null
            ? L10n.of(context)!.setMeetingTime
            : (_meetingSchedule!.modificationRemaining > 0)
                ? L10n.of(context)!.modifyCancelMeeting
                : L10n.of(context)!.cancelMeeting;
        rightBtnAction = !_isTimeArrived && !_isLocked
            ? (_meetingSchedule != null &&
                    _meetingSchedule!.modificationRemaining <= 0 &&
                    _meetingSchedule!.cancelBy == _meetingSchedule!.userId)
                ? null
                : () async {
                    if (_meetingSchedule!.modificationRemaining > 0) {
                      await _meetupKey.currentState
                          ?.showDateTimePicker(context);
                    } else {
                      await _meetupKey.currentState
                          ?.handleCancel(widget.isOwner);
                    }
                  }
            : null;
      } else {
        rightBtnText = L10n.of(context)!.cancelMeeting;
        rightBtnAction = (_isLocked ||
                _meetingSchedule?.status == MeetingStatus.cancelled)
            ? null
            : () async => await _meetupKey.currentState?.handleCancel(false);
      }
    } else {
      // 已验证
      if (_meetingSchedule?.confirmAt != null) {
        leftBtnText = L10n.of(context)!.notComplete;
        leftBtnAction = () async {
          dealDisputeDialog(
            context: context,
            order: widget.order,
            partner: widget.partner,
            isOwner: widget.isOwner,
            notComplete: true,
          );
        };
      }
      rightBtnText = widget.isOwner
          ? L10n.of(context)!.done
          : doerFinish
              ? L10n.of(context)!.remindConfirm
              : L10n.of(context)!.completeDeal;

      if (widget.isOwner) {
        rightBtnAction = () async => _handleConfirmTask();
      } else {
        if (countdownEnded) {
          rightBtnAction =
              () async => doerFinish ? _handleReminder() : _handleConfirmTask();
        } else {
          rightBtnText = L10n.of(context)!.cantComplete;
          rightBtnAction = null;
        }
      }
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (_isTimeArrived && _meetingSchedule?.confirmAt == null)
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              L10n.of(context)!
                  .meetupAutoRestoreTip(formatDuration(context, _timeoutMins)),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColor.paragraph,
                fontSize: 12,
              ),
            ),
          ),
        if (doerFinish && finishedTime != null) ...[
          CountdownTimer(
            endTime: finishedTime!,
            widgetBuilder: (context, CurrentRemainingTime? time) {
              if (time == null || !widget.isOwner) {
                return const SizedBox.shrink();
              }

              // 格式化显示：小时:分:秒
              String hours = (time.hours ?? 0).toString().padLeft(2, '0');
              String mins = (time.min ?? 0).toString().padLeft(2, '0');
              String secs = (time.sec ?? 0).toString().padLeft(2, '0');
              String timeStr = '$hours:$mins:$secs';
              return Column(
                children: [
                  Text(
                    L10n.of(context)!.afterCompleted(timeStr),
                    style: TextStyle(fontSize: 16, color: AppColor.secondary),
                  ),
                  SizedBox(
                    height: 6,
                  )
                ],
              );
            },
            onEnd: () {
              // 倒计时结束，触发完成逻辑
              Future.microtask(() => _handleTaskCompletion());
            },
          )
        ],
        Container(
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
              if ((widget.isOwner || !doerFinish) &&
                  (_meetingSchedule?.confirmAt == null || widget.isOwner)) ...[
                Expanded(
                  flex: 2,
                  child: CustomDealButton(
                    text: leftBtnText,
                    onPressed: leftBtnAction,
                    color: leftBtnAction != null
                        ? AppColor.primary
                        : AppColor.paragraph,
                    isOutlined: false,
                    height: 40,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                  flex: 2,
                  child: CustomDealButton(
                    text: L10n.of(context)!.contact,
                    onPressed: () => _toChat(),
                    color: AppColor.primary,
                    isOutlined: false,
                    height: 40,
                    fontSize: 14,
                  )),
              const SizedBox(width: 8),
              Expanded(
                  flex: 3,
                  child: CustomDealButton(
                    text: rightBtnText,
                    onPressed: rightBtnAction,
                    color: rightBtnAction != null
                        ? AppColor.secondary
                        : AppColor.paragraph,
                    isOutlined: false,
                    height: 40,
                    fontSize: 14,
                  )),
            ],
          ),
        )
      ],
    );
  }

  Future<void> _handleCancelOrder() async {
    getIt.get<Logger>().d(!_isTimeout || (doerFinish && !widget.isOwner));
    if ((!_isTimeout && !doerFinish) || (doerFinish && !widget.isOwner)) {
      final canCancel = await _cancelAction();
      if (!canCancel) return;
      if (!mounted) return;
      // 提出取消
      dealDisputeDialog(
        context: context,
        order: widget.order,
        partner: widget.partner,
        isOwner: widget.isOwner,
        notComplete: false,
      );
    } else {
      // 未完成
      if (widget.isOwner) {
        dealDisputeDialog(
          context: context,
          order: widget.order,
          partner: widget.partner,
          isOwner: widget.isOwner,
          notComplete: true,
        );
      } else {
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
    }
  }

  Future<void> _handleReminder() async {
    try {
      await Order.getDealById(context: context, ids: widget.order.id)
          .then((deal) async {
        if ((deal as Order).statusId == 14 && deal.acceptStatusId == 22) {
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
              final page = await JuryDisputeEntry.buildDealReplyOrJuryProgress(
                order: deal,
                partner: deal.owner!,
                payment: deal.payment,
                isOwner: false,
                notCompleted: notCompleted!,
              );
              if (!context.mounted) return;
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => page),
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
    } catch (e, s) {
      getIt.get<Logger>().e(e, stackTrace: s);
      if (mounted) {
        AppToast.alert(L10n.of(context)!.unknownError);
      }
    }
  }

// 確認完成的跳轉邏輯
  void _handleConfirmTask() async {
    if (widget.isOwner) {
      await _handleFinished();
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

  Future<void> _handleFinished() async {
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
  }

  /// 面交时间是否已锁定
  bool get _currentIsLocked {
    if (_meetingSchedule == null) return false;
    if (_meetingSchedule!.isLocked) return true;
    if (_meetingSchedule!.status == MeetingStatus.confirmed) return true;
    if (_meetingSchedule!.status == MeetingStatus.pending) {
      final lockStart =
          _meetingSchedule!.meetingTime.subtract(Duration(minutes: _lockMins));
      return DateTime.now().isAfter(lockStart);
    }
    return false;
  }

  bool _canCancel(MeetingScheduleData? schedule) {
    if (schedule == null) return true;
    if (schedule.status == MeetingStatus.cancelled) return true;
    if (schedule.confirmAt == null) {
      final lockStart =
          schedule.meetingTime.subtract(Duration(minutes: _lockMins));
      final timeout = schedule.meetingTime.add(Duration(minutes: _timeoutMins));
      final now = DateTime.now();
      return !now.isAfter(lockStart) || now.isAfter(timeout);
    }
    return false;
  }

  Future<bool> _cancelAction() async {
    context.loaderOverlay.show();
    try {
      final schedule = await MeetingScheduleData.getMeetingSchedule(
          scheduleType: SCHEDULE_TYPE_DEAL, scheduleId: widget.order.id);
      if (!_canCancel(schedule)) {
        AppToast.alert(L10n.of(context)!.cantCancel);
        setState(() {
          _meetingSchedule = schedule;
          _isLocked = _currentIsLocked;
        });
        _meetupKey.currentState?.loadMeetingSchedule();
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
        AppToast.alert(L10n.of(context)!.cantCompletedOrderTip);
        setState(() {
          _meetingSchedule = schedule;
          _isLocked = _currentIsLocked;
        });
        _meetupKey.currentState?.loadMeetingSchedule();
        return false;
      }
      return true;
    } catch (e, s) {
      getIt.get<Logger>().e(e, stackTrace: s);
      AppToast.alert(L10n.of(context)!.errorRetry);
      return false;
    } finally {
      if (mounted) context.loaderOverlay.hide();
    }
  }

  bool _canCompleted(MeetingScheduleData? schedule) {
    if (schedule == null) return true;
    if (schedule.status == MeetingStatus.cancelled) return true;
    if (schedule.confirmAt != null) return true;
    // 超时
    return DateTime.now()
        .isAfter(schedule.meetingTime.add(Duration(minutes: _timeoutMins)));
  }

  /// 是否已经验证
  bool get _isVerify {
    if (_meetingSchedule == null) return true;
    if (_meetingSchedule!.status == MeetingStatus.cancelled) return true;
    return _meetingSchedule!.confirmAt != null;
  }

  /// 是否超时
  bool get _isTimeout {
    if (_meetingSchedule?.status == MeetingStatus.pending &&
        _meetingSchedule!.confirmAt == null) {
      return DateTime.now().isAfter(
          _meetingSchedule!.meetingTime.add(Duration(minutes: _timeoutMins)));
    }
    return false;
  }

  void _checkCountdown() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now >= endTime!) {
      setState(() {
        countdownEnded = true;
      });
    } else {
      setState(() {
        countdownEnded = false;
      });
      Future.delayed(Duration(milliseconds: endTime! - now), () {
        if (mounted) {
          setState(() {
            countdownEnded = true;
          });
        }
      });
    }
  }

  void _checkAutoFinish() {
    final autoFinished = (widget.order.completeTime!.millisecondsSinceEpoch +
        (int.tryParse(Global.settings['completed_time']) ?? 0) * 60 * 1000);
    DateTime targetDateTime = DateTime.fromMillisecondsSinceEpoch(autoFinished);
    bool isExpired = targetDateTime.isBefore(DateTime.now());
    if (isExpired) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleTaskCompletion();
      });
    }
  }

  Future<void> _handleTaskCompletion() async {
    if (isApiCalling && !mounted) return;
    setState(() {
      isApiCalling = true;
    });
    context.loaderOverlay.show();
    try {
      final newDeal = await Order.autoCheckFinished(widget.order.id);
      if (newDeal == null) return;
      if (mounted) context.loaderOverlay.hide();
      bool isOwner = user.id == newDeal.owner!.id;
      Partner partner = isOwner ? newDeal.finalApplicant! : newDeal.owner!;
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (context) => ReviewScreen(
                  order: newDeal,
                  partner: partner,
                  payment: newDeal.payment,
                  isOwner: isOwner)),
        );
      }
    } catch (e) {
      getIt.get<Logger>().e(e);
      if (mounted) context.loaderOverlay.hide();
      setState(() {
        isApiCalling = false;
      });
    }
  }

  void _initTimeoutTimer() {
    _timeoutTimer?.cancel();

    if (_meetingSchedule?.meetingTime == null) return;

    final expireTime =
        _meetingSchedule!.meetingTime.add(Duration(minutes: _timeoutMins));
    final remaining = expireTime.difference(DateTime.now());

    if (remaining.isNegative) {
      setState(() {});
      return;
    } else {
      _timeoutTimer = Timer(remaining, () {
        if (mounted) setState(() {});
      });
    }
  }

  int get _lockMins =>
      int.tryParse(Global.settings['meetup_lock_time']?.toString() ?? '') ??
      180;

  int get _timeoutMins =>
      int.tryParse(Global.settings['meetup_timeout']?.toString() ?? '') ?? 60;
}
