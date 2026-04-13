import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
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
import '../../../models/chat_conversation.dart';
import '../../../models/meeting_schedule_data.dart';
import '../../../models/mystery_deal.dart';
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

  MeetingScheduleData? _meetingSchedule;
  bool _isLocked = false;
  final _lockHours = 3;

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
          if(!_isLocked)...[

            PopupMenuItem(
              value: 1,
              onTap: () async{
                final cancel  = await _cancelAction();
                if(!cancel) return;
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
          ]
        ],
      ],
      if(_isVerify)...[
        PopupMenuItem(
          value: 2,
          onTap: widget.isApplicant
              ? _onFinish
              : countdownEnded
              ? () async{
            final canCompleted = await _completedAction();
            if(!canCompleted) return;
            if(!mounted)return;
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
        const PopupMenuDivider(
          height: 0,
        ),
      ]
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
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width - 16,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${L10n.of(context)!.orderNumber}: ',
                                        style: TextStyle(
                                          color: AppColor.title,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          '${widget.payment?.orderId}',
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 14,
                                            height: 1.4,
                                          ),
                                          softWrap: true,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (widget.isApplicant) ...[
                                    const SizedBox(
                                      height: 5,
                                    ),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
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
                                            softWrap: true,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 5,
                                    ),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${L10n.of(context)!.paymentMethod}: ',
                                          style: TextStyle(
                                            color: AppColor.title,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            paymentMethod ?? '',
                                            style: TextStyle(
                                              color: AppColor.paragraph,
                                              fontSize: 14,
                                            ),
                                            softWrap: true,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 5,
                                    ),
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${L10n.of(context)!.paymentTime}: ',
                                          style: TextStyle(
                                            color: AppColor.title,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            localTimezone(
                                                widget.payment?.paidAt) ??
                                                paymentTime ??
                                                '',
                                            style: TextStyle(
                                              color: AppColor.paragraph,
                                              fontSize: 14,
                                              height: 1.4,
                                            ),
                                            softWrap: true,
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${L10n.of(context)!.startTime}: ',
                                        style: TextStyle(
                                          color: AppColor.title,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          localTimezone(
                                              widget.order.createdAt) ??
                                              '',
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 14,
                                            height: 1.4,
                                          ),
                                          softWrap: true,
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
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${L10n.of(context)!.finishTime}: ',
                                          style: TextStyle(
                                            color: AppColor.title,
                                            fontSize: 14,
                                          ),
                                        ),
                                        Expanded(
                                          child: Text(
                                            localTimezone(
                                                widget.order.completedAt)!,
                                            style: TextStyle(
                                              color: AppColor.paragraph,
                                              fontSize: 14,
                                              height: 1.4,
                                            ),
                                            softWrap: true,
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
                                          softWrap: true,
                                        ),
                                      ),
                                    )
                                        : Container()
                                  ],
                                ],
                              ),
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
                        if(!doerFinish)
                          OrderMeetupSection(
                            orderId: widget.order.id,
                            isOwner: widget.isApplicant,
                            scheduleType: SCHEDULE_TYPE_MYSTERY,
                            onStatusChanged: ( schedule){
                              setState(() {
                                _meetingSchedule = schedule;
                                _isLocked = _currentIsLocked;
                              });
                            },
                            onOrderCompleted: countdownEnded
                                ? ()async {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) =>
                                      MysteryFinishScreen(id: widget.order.id),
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
          ],
        ),
      ),
    );
  }


  bool _canCancel(MeetingScheduleData? schedule){

    if (schedule == null) return true;
    if (schedule.isLocked) return false;
    if (schedule.status == MeetingStatus.confirmed) return false;
    if(schedule.status == MeetingStatus.cancelled) return true;
    if (schedule.status == MeetingStatus.pending) {
      final lockStart = schedule.meetingTime.subtract(Duration(hours: _lockHours));
      return !DateTime.now().isAfter(lockStart);
    }
    return false;
  }

  Future<bool> _cancelAction()async{
    context.loaderOverlay.show();
    try{
      final schedule = await MeetingScheduleData.getMeetingSchedule(scheduleType: SCHEDULE_TYPE_MYSTERY, scheduleId: widget.order.id);
      if(!_canCancel(schedule)){
        AppToast.alert('无法取消');
        setState(() {
          _meetingSchedule =schedule;
          _isLocked = _currentIsLocked;
        });
        return false;
      }
      return true;
    }catch(e, s){
      getIt.get<Logger>().e(e, stackTrace: s);
      return false;
    }finally{
      if(mounted)context.loaderOverlay.hide();
    }
  }

  Future<bool> _completedAction()async{
    context.loaderOverlay.show();
    try{
      final schedule = await MeetingScheduleData.getMeetingSchedule(scheduleType: SCHEDULE_TYPE_MYSTERY, scheduleId: widget.order.id);
      if(!_canCompleted(schedule)){
        AppToast.alert('无法完成订单, 请先完成面交验证');
        setState(() {
          _meetingSchedule =schedule;
          _isLocked = _currentIsLocked;
        });
        return false;
      }
      return true;
    }catch(e, s){
      getIt.get<Logger>().e(e, stackTrace: s);
      AppToast.alert('错误, 请重试');
      return false;
    }finally{
      if(mounted)context.loaderOverlay.hide();
    }
  }

  bool _canCompleted(MeetingScheduleData? schedule){
    if(schedule == null) return true;
    if(schedule.status == MeetingStatus.cancelled) return true;
    if(schedule.status == MeetingStatus.pending) return false;
    if(schedule.confirmAt != null) return true;
    return false;
  }

  bool get _currentIsLocked {
    if (_meetingSchedule == null) return false;
    if (_meetingSchedule!.isLocked) return true;
    if (_meetingSchedule!.status == MeetingStatus.confirmed) return true;
    if (_meetingSchedule!.status == MeetingStatus.pending) {
      final lockStart = _meetingSchedule!.meetingTime.subtract(Duration(hours: _lockHours));
      return DateTime.now().isAfter(lockStart);
    }
    return false;
  }

  bool get _isVerify {
    if(_meetingSchedule == null) return true;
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
            await MysteryOrderApi.settled(orderId: widget.order.id)
                .then((order) {
              if (mounted) {
                final navigator = Navigator.of(context);
                navigator.pop();
                navigator.pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => const DoMysteryScreen(
                      tabIndex: 3,
                    ),
                  ),
                );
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
