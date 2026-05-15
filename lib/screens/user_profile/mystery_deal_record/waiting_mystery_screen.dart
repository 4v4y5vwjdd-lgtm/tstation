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
import '../../../enums/mystery_order_status.dart';
import '../../../enums/order_type.dart';
import '../../../enums/supported_locale.dart';
import '../../../l10n/l10n.dart';
import '../../../models/cancellation.dart';
import '../../../models/chat_conversation.dart';
import '../../../models/meeting_schedule_data.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/mystery_not_complete.dart';
import '../../../models/mystery_order.dart';
import '../../../models/mystery_payment.dart';
import '../../../models/partner.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/common.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../../../widgets/composes/mystery_expandable_info.dart';
import '../../../widgets/composes/order_meetup_section.dart';
import '../../../widgets/custom_deal_button.dart';
import '../../../widgets/layout_box.dart';
import '../../../widgets/mystery_details_box.dart';
import '../../../widgets/navigation.dart';
import '../../../widgets/popup_menu.dart';
import '../../../widgets/screen/order_chat_screen.dart';
import '../../authentication/authentication_screen.dart';
import '../../order/apis/mystery_api.dart';
import '../../order/apis/mystery_debate_api.dart';
import '../../order/apis/mystery_order_api.dart';
import '../deal_record/do_mystery_screen.dart';
import '../deal_record/partner_post_deal_screen.dart';
import 'cancelled_mystery_screen.dart';
import 'mystery_finish_screen.dart';
import 'failed_mystery_screen.dart';
import 'mystery_not_complete_screen.dart';
import '../../jury/jury_dispute_entry.dart';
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

  MeetingScheduleData? _meetingSchedule;
  bool _isTimeArrived = false;
  bool _isLocked = false;
  Timer? _timeoutTimer;
  int? finishedTime; // 自动完成时间
  bool isApiCalling = false;
  final GlobalKey<OrderMeetupSectionState> _meetupKey =
  GlobalKey<OrderMeetupSectionState>();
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
          if(!_isLocked || _isTimeout)...[
            PopupMenuItem(
              value: 1,
              onTap: () async{
                await _onDispute();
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
      ],
      if (!widget.isApplicant) ...[
        if (status == MysteryOrderStatus.executing) ...[
          PopupMenuItem(
            value: 4,
            onTap: () => _onDispute(),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  widget.order.isMystery
                      ? L10n.of(context)!.mysterySellerUnableToComplete
                      : L10n.of(context)!.proposeCancelDeal,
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
      if(_isVerify || _isTimeout)...[
        PopupMenuItem(
          value: 2,
          onTap: widget.isApplicant
              ? _onFinish
              : countdownEnded
              ? _onCompleteOrder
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
        const PopupMenuDivider(
          height: 0,
        ),
      ],
    ];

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
    if(_meetingSchedule?.confirmAt != null && widget.isApplicant && status != MysteryOrderStatus.confirm){
      buttons.addAll([
        const PopupMenuDivider(
          height: 0,
        ),
        PopupMenuItem(
          value: 4,
          onTap: _onNotComplete,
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
    endTime = ((widget.order.startAt?.millisecondsSinceEpoch ?? 0) +
        (int.tryParse(Global.settings['finish_time']) ?? 0) * 60 * 1000);

    paymentId = widget.payment?.paymentId;
    paymentMethod = widget.payment?.paymentMethod;
    paymentTime = widget.payment?.paymentTime;
    doerFinish = widget.order.completedAt != null;
    Future.delayed(Duration.zero, () {
      _checkCountdown();
      // covered = checkWidgetOverlap(bodyKey, floatingButtonKey);
      if(doerFinish){
        finishedTime = (widget.order.completedAt!.millisecondsSinceEpoch + (int.tryParse(Global.settings['complete_time']) ?? 0) * 60 * 1000);
        _checkAutoFinish();
      }
      partnerName = AppLocalization.currentLocale == SupportedLocale.en
          ? '${widget.partner.title.name.en} ${widget.partner.lastname}'
          : '${widget.partner.lastname} (${widget.partner.title.name.get(AppLocalization.currentLocale!)})';
      setState(() {});
    });
    super.initState();
  }

  void _checkAutoFinish(){
    final autoFinished = (widget.order.completedAt!.millisecondsSinceEpoch + (int.tryParse(Global.settings['completed_time']) ?? 0) * 60 * 1000);
    DateTime targetDateTime = DateTime.fromMillisecondsSinceEpoch(autoFinished);
    bool isExpired = targetDateTime.isBefore(DateTime.now());
    if(isExpired){
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _handleTaskCompletion();
      });
    }
  }

  Future<void> _handleTaskCompletion()async{
    if(isApiCalling && !mounted) return;
    setState(() {
      isApiCalling = true;
    });
    context.loaderOverlay.show();
    try {
      final newOrder = await MysteryOrderApi.autoCheckFinished(widget.order.id);
      if(newOrder == null) return;
      if(mounted)context.loaderOverlay.hide();
      bool isOwner = user.id == newOrder.owner!.id;
      Partner partner = isOwner ? newOrder.applicant! : newOrder.owner!;
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => MysteryReviewScreen(order: newOrder, partner: partner, payment: newOrder.payment, isOwner: isOwner)),
        );
      }
    } catch (e) {
      getIt.get<Logger>().e(e);
      if(mounted)context.loaderOverlay.hide();
      setState(() {
        isApiCalling = false;
      });
    }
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
                    padding: EdgeInsets.fromLTRB(8, 8, 8, covered ? 85 : 8),
                    child: Column(
                      children: [
                        MysteryExpandableInfo(order: widget.order, isApplicant: widget.isApplicant, payment: widget.payment,),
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
                          order: widget.order, isOwner: !widget.isApplicant,
                          showBackground: false,
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        if(!doerFinish)
                          OrderMeetupSection(
                            key: _meetupKey,
                            orderId: widget.order.id,
                            isOwner: widget.isApplicant,
                            scheduleType: SCHEDULE_TYPE_MYSTERY,
                            onStatusChanged: ( schedule){
                              setState(() {
                                _meetingSchedule = schedule;
                                _isLocked = _currentIsLocked;
                              });
                              _initTimeoutTimer();
                            },
                            onOrderCompleted: countdownEnded
                                ? _onCompleteOrder
                                : null,
                            onTimeArrived: (timeArrived){
                              setState(() {
                                _isTimeArrived = timeArrived;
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
    bool needsSchedule =  _isVerify || _isTimeout;
    String leftBtnText = (_isTimeout && widget.isApplicant) || (doerFinish && widget.isApplicant)
        ? L10n.of(context)!.notComplete
        : (!widget.isApplicant && widget.order.isMystery
        ? L10n.of(context)!.mysterySellerUnableToComplete
        : L10n.of(context)!.proposeCancelDeal);
    // 锁定但未超时
    VoidCallback? leftBtnAction = ((_isLocked && !_isTimeout)|| (doerFinish && !widget.isApplicant)) ? null : _handleCancelOrder;
    String rightBtnText;
    final Future<void> Function()? rightBtnAction;

    if (!needsSchedule) {
      // 未验证
      if (widget.isApplicant) {
        rightBtnText = _meetingSchedule == null
            ? L10n.of(context)!.setMeetingTime
            :( _meetingSchedule!.modificationRemaining > 0)
            ? L10n.of(context)!.modifyCancelMeeting
            : L10n.of(context)!.cancelMeeting;
        rightBtnAction = !_isTimeArrived && !_isLocked
            ?(_meetingSchedule!= null &&_meetingSchedule!.modificationRemaining <= 0 && _meetingSchedule!.cancelBy == _meetingSchedule!.userId) ? null : () async {
          if (_meetingSchedule!.modificationRemaining > 0) {
            await _meetupKey.currentState?.showDateTimePicker(context);
          } else {
            await _meetupKey.currentState?.handleCancel(widget.isApplicant);
          }
        }
            : null;
      } else {
        rightBtnText = L10n.of(context)!.cancelMeeting;
        rightBtnAction = _isLocked || _meetingSchedule?.status == MeetingStatus.cancelled
            ? null
            : () async=> await _meetupKey.currentState?.handleCancel(false);
      }
    } else {
      // 已验证

      if(_meetingSchedule?.confirmAt != null){
        leftBtnText = L10n.of(context)!.notComplete;
        leftBtnAction = _onNotComplete;
      }

      rightBtnText = widget.isApplicant ?  L10n.of(context)!.done : doerFinish ? L10n.of(context)!.remindConfirm:L10n.of(context)!.completedOrder;

      if (widget.isApplicant) {
        rightBtnAction = ()async => _onFinish();
      } else {
        if (countdownEnded) {
          rightBtnAction = () async=> doerFinish ?_onReminder() : _onCompleteOrder();
        } else {
          rightBtnText = L10n.of(context)!.cantComplete;
          rightBtnAction = null;
        }
      }
    }

    return Column(mainAxisSize: MainAxisSize.min,
      children: [
        if(_isTimeArrived && _meetingSchedule?.confirmAt == null)
          Container(
            width: double.infinity,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(
              L10n.of(context)!.meetupAutoRestoreTip(formatDuration(context, _timeoutMins)),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColor.paragraph,
                fontSize: 12,
              ),
            ),
          ),
        if(doerFinish && finishedTime != null)...[
          CountdownTimer(
            endTime: finishedTime!,
            widgetBuilder: (context, CurrentRemainingTime? time) {
              if (time == null || !widget.isApplicant) {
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
                    style:  TextStyle(fontSize: 16, color: AppColor.secondary),
                  ),
                  SizedBox(height: 6,)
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
              if((widget.isApplicant || !doerFinish) && (_meetingSchedule?.confirmAt == null || widget.isApplicant))...[
                Expanded(
                  flex: 2,
                  child: CustomDealButton(
                    text: leftBtnText,
                    onPressed: leftBtnAction,
                    color:
                    leftBtnAction != null ? AppColor.primary : AppColor.paragraph,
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
                    onPressed: () => _onConcatTap(),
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
      ],);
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

  /// 提出取消和未完成
  Future<void> _handleCancelOrder()async{
    if (!mounted) return;
    if((!_isTimeout && !doerFinish) || (doerFinish && !widget.isApplicant)){
      await _onDispute();
    }else{
      if(widget.isApplicant){
        await _onNotComplete();
      }else{
        await _onDispute();
      }
    }

  }

  Future<bool> _completedAction() async {
    context.loaderOverlay.show();
    try {
      final schedule = await MeetingScheduleData.getMeetingSchedule(
          scheduleType: SCHEDULE_TYPE_MYSTERY, scheduleId: widget.order.id);
      if (!_canCompleted(schedule)) {
        AppToast.alert(L10n.of(context)!.cantCompletedOrderTip);
        setState(() {
          _meetingSchedule = schedule;
          _isLocked = _currentIsLocked;
        });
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
    return DateTime.now().isAfter(schedule.meetingTime.add(Duration(minutes: _timeoutMins)));


  }

  bool get _currentIsLocked {
    if (_meetingSchedule == null) return false;
    if (_meetingSchedule!.isLocked) return true;
    if (_meetingSchedule!.status == MeetingStatus.confirmed) return true;
    if (_meetingSchedule!.status == MeetingStatus.pending) {
      final lockStart = _meetingSchedule!.meetingTime.subtract(Duration(minutes: _lockMins));
      return DateTime.now().isAfter(lockStart);
    }
    return false;
  }

  bool get _isVerify {
    if(_meetingSchedule == null) return true;
    if (_meetingSchedule!.status == MeetingStatus.cancelled) return true;
    return _meetingSchedule!.confirmAt != null;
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
      final paymentFuture = MysteryPayment.fetchPaymentDetails(orderId: newOrder.id);
      final notComplete = await notCompleteFuture;
      final deal = await dealFuture;
      final payment = await paymentFuture;
      if (!mounted || payment == null) return;
      genericDialog(
        context: context,
        title: L10n.of(context)!.cannotRemind,
        msg: L10n.of(context)!.dealerNotComplete,
        buttonText: L10n.of(context)!.goToReply,
        onDismissed: () async {
          final page = await JuryDisputeEntry.buildMysteryReplyOrJuryProgress(
            order: newOrder,
            partner: newOrder.applicant!,
            notCompleted: notComplete,
            isOwner: true,
            deal: deal,
            payment: payment,
          );
          if (!context.mounted) return;
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => page),
          );
        },
      );
    }
  }

  // 提出取消
  Future<void> _onDispute() async {
    context.loaderOverlay.show();
    try {
      MeetingScheduleData? schedule;
      MysteryOrder newOrder;
      try {
        final results = await Future.wait([
          MeetingScheduleData.getMeetingSchedule(
              scheduleType: SCHEDULE_TYPE_MYSTERY,
              scheduleId: widget.order.id),
          MysteryOrderApi.getOrderById(orderId: widget.order.id),
        ]);
        if (!mounted) return;
        schedule = results[0] as MeetingScheduleData?;
        newOrder = results[1] as MysteryOrder;
      } catch (e, s) {
        getIt.get<Logger>().e(e, stackTrace: s);
        return;
      }
      if (!_canCancel(schedule)) {
        AppToast.alert(L10n.of(context)!.cantCancel);
        setState(() {
          _meetingSchedule = schedule;
          _isLocked = _currentIsLocked;
        });
        return;
      }
      final status = MysteryOrderStatus.fromId(newOrder.orderStatus!);
      if (!mounted) return;
      if (status == MysteryOrderStatus.cancel) {
        genericDialog(
          context: context,
          title: L10n.of(context)!.cantCancel,
          msg: L10n.of(context)!.partnerCancelled,
          buttonText: L10n.of(context)!.checkNow,
          onDismissed: () async {
            {
              try{
                final res = await Future.wait([
                  Cancellation.fetchByOrderId(orderId: newOrder.id),
                  MysteryPayment.fetchPaymentDetails(orderId: newOrder.id)
                ]);
                Cancellation cancellation = res[0] as Cancellation;

                MysteryPayment payment = res[1] as MysteryPayment;
                if (!mounted) return;
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => CancelledMysteryScreen(
                      order: newOrder,
                      payment: payment,
                      cancellation: cancellation,
                      userId: user.id!,
                      onWillPop: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) =>
                            const DealAppLayout(index: 4),
                          ),
                              (route) => false,
                        );
                      },
                    ),
                  ),
                );
              }catch(e, s){
                getIt.get<Logger>().e(e, stackTrace: s);
              }
            }
          },
        );
      } else if (status == MysteryOrderStatus.debatable) {
        try {
          final res = await Future.wait([
            MysteryDebateApi.getDebate(orderId: newOrder.id),
            MysteryApi.getDealById(id: newOrder.mysteryId),
            MysteryPayment.fetchPaymentDetails(orderId: newOrder.id),
          ]);
          final notComplete = res[0] as MysteryNotComplete;
          final deal = res[1] as MysteryDeal;
          final payment = res[2] as MysteryPayment?;
          if (mounted && payment != null) {
            final page = await JuryDisputeEntry.buildMysteryReplyOrJuryProgress(
              order: newOrder,
              partner: deal.owner!,
              notCompleted: notComplete,
              isOwner: false,
              deal: deal,
              payment: payment,
            );
            if (!mounted) return;
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => page),
            );
          }
        } catch (e, s) {
          getIt.get<Logger>().e(e, stackTrace: s);
        }
      } else if (status == MysteryOrderStatus.executing) {
        await mysteryDisputeDialog(
          context: context,
          order: newOrder,
          partner: widget.partner,
          isOwner: newOrder.owner?.id == user.id,
          notComplete: false,
          alreadyRefreshedOrder: newOrder,
        );
      }
    } finally {
      if (mounted) context.loaderOverlay.hide();
    }
  }

  /// 确认完成
  Future<void> _onFinish() async {
    final canCompleted = await _completedAction();
    if(!canCompleted) return;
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
            if (!context.mounted) return;
            context.loaderOverlay.show();
            try {
              final updated =
              await MysteryOrderApi.settled(orderId: widget.order.id);
              if (!mounted) return;
              if (updated == null) return;
              final payment =
              await MysteryPayment.fetchPaymentDetails(orderId: updated.id);
              if (!mounted) return;

              if (context.mounted) context.loaderOverlay.hide();

              if (!mounted) return;
              if (updated.orderStatus == MysteryOrderStatus.rate.id) {
                final partner = updated.owner ?? widget.partner;
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) =>
                        MysteryReviewScreen(
                          order: updated,
                          partner: partner,
                          payment: payment,
                          isOwner: false,
                        ),
                  ),
                );
              } else {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) =>
                    const DoMysteryScreen(
                      tabIndex: 3,
                    ),
                  ),
                );
              }
            } finally {
              if (context.mounted) context.loaderOverlay.hide();
            }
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

  /// 订单完成
  Future<void> _onCompleteOrder()async{
    final canCompleted = await _completedAction();
    if(!canCompleted) return;
    if(!mounted)return;
    context.loaderOverlay.show();
    final newOrder = await MysteryOrderApi.getOrderById(orderId: widget.order.id);
    final status = MysteryOrderStatus.fromId(newOrder.orderStatus!);
    if(!mounted) return;
    if(status == MysteryOrderStatus.cancel){
      genericDialog(
        context: context,
        title: L10n.of(context)!.failedDeal2,
        msg: L10n.of(context)!.partnerCancelled,
        buttonText: L10n.of(context)!.checkNow,
        onDismissed: () async {
          {
            try{
              final res = await Future.wait([
                Cancellation.fetchByOrderId(orderId: newOrder.id),
                MysteryPayment.fetchPaymentDetails(orderId: newOrder.id)
              ]);
              Cancellation cancellation = res[0] as Cancellation;

              MysteryPayment payment = res[1] as MysteryPayment;
              if (!mounted) return;
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => CancelledMysteryScreen(
                    order: newOrder,
                    payment: payment,
                    cancellation: cancellation,
                    userId: user.id!,
                    onWillPop: () {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (context) =>
                          const DealAppLayout(index: 4),
                        ),
                            (route) => false,
                      );
                    },
                  ),
                ),
              );
            }catch(e, s){
              getIt.get<Logger>().e(e, stackTrace: s);
            }
          }
        },
      );
    }
    else if(status == MysteryOrderStatus.executing){
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) =>
              MysteryFinishScreen(id: widget.order.id),
        ),
      );
    }
    context.loaderOverlay.hide();
  }

  /// 未完成
  Future<void> _onNotComplete() async {
    context.loaderOverlay.show();

    final newOrder = await MysteryOrderApi.getOrderById(orderId: widget.order.id);
    final status = MysteryOrderStatus.fromId(newOrder.orderStatus!);
    if(status != MysteryOrderStatus.executing && status != MysteryOrderStatus.confirm){
      if(!mounted)return;
      AppToast.alert(L10n.of(context)!.orderUpdatedTip);
      if(status == MysteryOrderStatus.cancel){
        genericDialog(
          context: context,
          title: L10n.of(context)!.failedDeal2,
          msg: L10n.of(context)!.partnerCancelled,
          buttonText: L10n.of(context)!.checkNow,
          onDismissed: () async {
            {
              try{
                final res = await Future.wait([
                  Cancellation.fetchByOrderId(orderId: newOrder.id),
                  MysteryPayment.fetchPaymentDetails(orderId: newOrder.id)
                ]);
                Cancellation cancellation = res[0] as Cancellation;

                MysteryPayment payment = res[1] as MysteryPayment;
                if (!mounted) return;
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => CancelledMysteryScreen(
                      order: newOrder,
                      payment: payment,
                      cancellation: cancellation,
                      userId: user.id!,
                      onWillPop: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) =>
                            const DealAppLayout(index: 4),
                          ),
                              (route) => false,
                        );
                      },
                    ),
                  ),
                );
              }catch(e, s){
                getIt.get<Logger>().e(e, stackTrace: s);
              }
            }
          },
        );
      }
      context.loaderOverlay.hide();
      return ;
    }
    final res = await Future.wait([
      MysteryApi.getDealById(id: newOrder.mysteryId),
      MysteryPayment.fetchPaymentDetails(orderId: newOrder.id)
    ]);
    if (!mounted) return;

    final deal = res[0] as MysteryDeal;
    final payment = res[1] as MysteryPayment;
    Navigator.of(context).push(MaterialPageRoute(
        builder: (context) => MysteryNotCompleteScreen(
          order: newOrder,
          deal: deal,
          payment: payment,
        )));
    context.loaderOverlay.hide();
  }

  void _onConcatTap() async {
    bool isOwner = !widget.isApplicant;
    context.loaderOverlay.show();
    final conversation = await ChatConversation.getChatConversation(
        ownerId: isOwner ? user.id! : widget.partner.id,
        applicantId: isOwner ? widget.partner.id : user.id!,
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
  void _checkCountdown() {
    final now = DateTime.now().millisecondsSinceEpoch;
    getIt.get<Logger>().d('now: $now\nendTime: $endTime\ndiffer: ${now - endTime!}');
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

  /// 是否超时
  bool get _isTimeout {
    if(_meetingSchedule?.status == MeetingStatus.pending && _meetingSchedule!.confirmAt == null){
      return DateTime.now().isAfter(_meetingSchedule!.meetingTime.add(Duration(minutes: _timeoutMins)));
    }
    return false;
  }
  void _initTimeoutTimer() {
    _timeoutTimer?.cancel();

    if (_meetingSchedule?.meetingTime == null) return;

    final expireTime = _meetingSchedule!.meetingTime.add( Duration(minutes: _timeoutMins));
    final remaining = expireTime.difference(DateTime.now());

    if (remaining.isNegative) {
      setState(() {

      });
      return;
    } else {

      _timeoutTimer = Timer(remaining, () {
        if (mounted) setState(() {});
      });
    }
  }
  int get _lockMins => int.tryParse(Global.settings['meetup_lock_time']?.toString() ?? '') ?? 180;
  int get _timeoutMins => int.tryParse(Global.settings['meetup_timeout']?.toString() ?? '') ?? 60;
}
