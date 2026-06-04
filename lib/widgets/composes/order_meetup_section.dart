import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:screen_protector/screen_protector.dart';

import '../../config/definition.dart';
import '../../enums/meeting_status.dart';
import '../../enums/mystery_order_status.dart';
import '../../l10n/l10n.dart';
import '../../models/meeting_schedule_data.dart';
import '../../models/order.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../screens/order/apis/mystery_order_api.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../../utils/dialog.dart';
import '../../utils/misc.dart';
import '../../utils/toast.dart';
import '../custom_deal_button.dart';
import 'zoomable_preview_image.dart';

final _logger = getIt.get<Logger>();

class OrderMeetupSection extends StatefulWidget {
  final int orderId;
  final bool isOwner;
  final String scheduleType;

  final Function(MeetingScheduleData? schedule)? onStatusChanged;
  final Future<void> Function()? onOrderCompleted;
  final Function(bool isTimeArrived)? onTimeArrived;

  const OrderMeetupSection(
      {super.key,
      required this.orderId,
      required this.isOwner,
      required this.scheduleType,
      this.onStatusChanged,
      this.onOrderCompleted,
      this.onTimeArrived});

  @override
  State<OrderMeetupSection> createState() => OrderMeetupSectionState();
}

class OrderMeetupSectionState extends State<OrderMeetupSection>
    with WidgetsBindingObserver {
  MeetingScheduleData? _meetingSchedule;
  bool _isMeetingLoading = true;
  bool _isTimeArrived = false;
  bool _isVerified = false;
  Timer? _meetingTimer;
  Timer? _lockCheckTimer;
  Future<String?>? _selfieFuture;
  bool _isSelfieLoading = false; // 按钮加载状态
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    loadMeetingSchedule();
  }

  @override
  void dispose() {
    _meetingTimer?.cancel();
    _lockCheckTimer?.cancel();
    _preventScreenshotOff();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    /*if (state == AppLifecycleState.resumed) {
      loadMeetingSchedule();
    }*/
  }

  // --- 逻辑处理 ---

  Future<void> _preventScreenshotOn() async {
    await ScreenProtector.preventScreenshotOn();
  }

  void _preventScreenshotOff() async {
    await ScreenProtector.preventScreenshotOff();
  }

  Future<void> loadMeetingSchedule() async {
    final schedule = await MeetingScheduleData.getMeetingSchedule(
        scheduleType: widget.scheduleType, scheduleId: widget.orderId);

    if (mounted) {
      setState(() {
        _meetingSchedule = schedule;
        _isMeetingLoading = false;

        _isVerified = _meetingSchedule?.confirmAt != null ||
            _meetingSchedule?.status == MeetingStatus.confirmed;

        if (_isVerified &&
            _meetingSchedule != null &&
            !_meetingSchedule!.verifyCode.contains(' ')) {
          final code = _meetingSchedule!.verifyCode;
          if (code.length == 8) {
            _meetingSchedule!.verifyCode =
                '${code.substring(0, 4)} ${code.substring(4, 8)}';
          }
        }
      });
      _initMeetingTimer();
      widget.onStatusChanged?.call(_meetingSchedule);
    }
  }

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

  void _initMeetingTimer() {
    if (_meetingSchedule == null) return;

    if (_meetingSchedule!.status == MeetingStatus.cancelled ||
        _meetingSchedule!.status == MeetingStatus.expired ||
        _meetingSchedule!.status == MeetingStatus.close) {
      return;
    }
    _meetingTimer?.cancel();
    _lockCheckTimer?.cancel();

    final now = DateTime.now();
    final meetingTime = _meetingSchedule!.meetingTime;
    final lockTime = meetingTime.subtract(Duration(minutes: _lockMins));

    if (now.isAfter(meetingTime)) {
      setState(() => _isTimeArrived = true);
      widget.onTimeArrived?.call(true);
    } else {
      setState(() => _isTimeArrived = false);
      widget.onTimeArrived?.call(false);
      _meetingTimer = Timer(meetingTime.difference(now), () {
        if (mounted) setState(() => _isTimeArrived = true);
        widget.onTimeArrived?.call(true);
      });
    }

    // 判定锁定倒计时
    if (now.isBefore(lockTime)) {
      _lockCheckTimer = Timer(lockTime.difference(now), () {
        if (mounted) {
          setState(() {});
          widget.onStatusChanged?.call(_meetingSchedule);
        }
      });
    }
  }

  // Doer 发起取消
  Future<void> handleCancel(bool isOwner) async {
    if ((!isOwner) && _meetingSchedule!.doerCancelRemaining <= 0) {
      AppToast.alert(L10n.of(context)!.cancelTimeExhausted);
      return;
    }

    final action = await canAction();
    if (!action) {
      if (mounted) AppToast.alert(L10n.of(context)!.orderUpdatedTip);
      return;
    }
    if (!mounted) return;
    twoBtnDialog(
        context: context,
        title: L10n.of(context)!.cancelMeeting,
        msg: L10n.of(context)!.cancelMeetingTip,
        onSubmit: () async {
          // 关闭确认弹窗
          Navigator.of(context).pop();
          context.loaderOverlay.show();
          var res = false;
          try {
            res = await MeetingScheduleData.cancel(
                scheduleType: widget.scheduleType, scheduleId: widget.orderId);
          } catch (e, s) {
            _logger.e(e, stackTrace: s);
          } finally {
            if (mounted) context.loaderOverlay.hide();
          }
          if (res) {
            if (mounted) {
              AppToast.success(L10n.of(context)!.cancelledMeeting);
            }
            await loadMeetingSchedule();
          }
        });
  }

  void _handleVerify(String input) async {
    // 1. 立即收起键盘
    closeKeyboard();
    context.loaderOverlay.show();

    try {
      final action = await canAction();
      if (!action) {
        if(!mounted) return;
        AppToast.alert(L10n.of(context)!.orderUpdatedTip);
        return;
      }

      final response = await MeetingScheduleData.confirmed(
          scheduleType: widget.scheduleType,
          scheduleId: widget.orderId,
          input: input);
      if(!mounted) return;
      if (response != null) {
        final updatedSchedule = response;
        AppToast.success(L10n.of(context)!.completeVerify);

        setState(() {
          _isVerified = true;
          _isMeetingLoading = false;
          _meetingSchedule = updatedSchedule;

          if (widget.isOwner) {
            final myPart = _meetingSchedule!.verifyCode.substring(0, 4);

            _meetingSchedule!.verifyCode = '$myPart $input';
          } else {

            final myPart = _meetingSchedule!.verifyCode.substring(4, _meetingSchedule!.verifyCode.length);
            _meetingSchedule!.verifyCode = '$input $myPart';
            // _logger.d('${_meetingSchedule!.verifyCode}  mypart: $myPart, input: $input');
          }
          _initMeetingTimer();
          widget.onStatusChanged?.call(_meetingSchedule);
        });

      } else {
        AppToast.alert(L10n.of(context)!.verifyCodeFailed);
      }
    } catch(e){
      AppToast.alert(L10n.of(context)!.unknownError);
      _logger.e(e);
    }finally {
      if (mounted) {
        context.loaderOverlay.hide();
      }
    }
  }



  // --- UI 构建 ---

  @override
  Widget build(BuildContext context) {
    if (_isMeetingLoading) {
      return const Center(
          child: Padding(
              padding: EdgeInsets.all(20), child: CircularProgressIndicator()));
    }

    bool isWaitingForSetup = _meetingSchedule == null ||
        _meetingSchedule!.status == MeetingStatus.cancelled;

    return Container(
      padding: const EdgeInsets.all(12),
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
          _buildStaticGuide(),
          const SizedBox(height: 16),
          isWaitingForSetup ? _buildEmptyState() : _buildActiveState(),
        ],
      ),
    );
  }

  Widget _buildStaticGuide() {
    return Column(
      children: [
        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(Icons.gpp_good,
                  size: 20,
                  color: AppColor.secondary),
              const SizedBox(width: 4),
              Text(
                L10n.of(context)!.escortReservationFunction,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppColor.title,
                ),
              ),
            ],
          )
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Expanded(
              child: Text(
                L10n.of(context)!.meetingTip,
                style: TextStyle(
                  fontSize: 13,
                  color: AppColor.paragraph,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    if (widget.isOwner) {
      bool isCancelledByDoer =
          _meetingSchedule?.status == MeetingStatus.cancelled &&
              _meetingSchedule?.cancelBy == _meetingSchedule?.doerId;
      return Column(
        children: [
          if (isCancelledByDoer)
            Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text(L10n.of(context)!.canceledMeetingTip,
                  style: TextStyle(
                      color: AppColor.secondary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ),
          if (_meetingSchedule == null ||
              _meetingSchedule!.modificationRemaining > 0)
            Center(
              child: CustomDealButton(
                text: isCancelledByDoer
                    ? L10n.of(context)!.resetMeeting
                    : L10n.of(context)!.setMeetingTime,
                onPressed: () => showDateTimePicker(context),
                color: AppColor.primary,
                height: 40,
              ),
            ),
        ],
      );
    }
    return Center(
      child: Text('${L10n.of(context)!.waitMeeting}...',
          style: TextStyle(color: AppColor.paragraph, fontSize: 13)),
    );
  }

  Widget _buildActiveState() {
    final bool isLocked = _currentIsLocked;

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 16),
          decoration: BoxDecoration(
            color: AppColor.paragraph.withOpacity(0.05),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            children: [
              Text(
                  DateFormat('yyyy-MM-dd HH:mm')
                      .format(_meetingSchedule!.meetingTime),
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold)),
              if (isLocked && !_isTimeArrived)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: _buildTag(
                      L10n.of(context)!
                          .meetingTimeLock(formatDuration(context, _lockMins)),
                      AppColor.secondary),
                ),
            ],
          ),
        ),
        if (_isTimeArrived) ...[
          const SizedBox(height: 16),
          _buildVerifyCodeArea(),
        ],
        if (!isLocked && !_isVerified)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (widget.isOwner &&
                    _meetingSchedule!.modificationRemaining > 0)
                  TextButton.icon(
                    onPressed: () => showDateTimePicker(context),
                    icon: const Icon(Icons.edit, size: 16),
                    label: Text(
                        '${L10n.of(context)!.modifyMeeting} (${L10n.of(context)!.leftTime(_meetingSchedule!.modificationRemaining)})'),
                  ),
                if (!widget.isOwner)
                  _meetingSchedule!.doerCancelRemaining > 0
                      ? TextButton.icon(
                          onPressed: () async => handleCancel(false),
                          icon: Icon(Icons.cancel_outlined,
                              size: 16, color: AppColor.secondary),
                          label: Text(
                              '${L10n.of(context)!.cancelMeeting} (${L10n.of(context)!.leftTime(_meetingSchedule!.doerCancelRemaining)})',
                              style: TextStyle(color: AppColor.secondary)),
                        )
                      : Text(L10n.of(context)!.cancelTimeExhausted,
                          style:
                              TextStyle(color: AppColor.title, fontSize: 12)),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildVerifyCodeArea() {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _isVerified
                ? AppColor.success.withOpacity(0.05)
                : AppColor.url.withOpacity(0.05),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: _isVerified
                    ? AppColor.success
                    : AppColor.url.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              Text(
                  _isVerified
                      ? L10n.of(context)!.verifySuccess
                      : L10n.of(context)!.verifyOther,
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _isVerified ? AppColor.success : AppColor.url)),
              const SizedBox(height: 12),
              Text(L10n.of(context)!.yourVerifyCode,
                  style: TextStyle(fontSize: 11, color: AppColor.paragraph)),
              Text(_meetingSchedule!.verifyCode,
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                      color: AppColor.primary)),
              if (_isVerified) ...[
                const Divider(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.check_circle, color: AppColor.success, size: 20),
                    SizedBox(width: 8),
                    Text(L10n.of(context)!.completedVerify,
                        style: TextStyle(
                            color: AppColor.success,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                  ],
                ),
              ] else ...[
                const Divider(height: 24),
                Text(L10n.of(context)!.inputPartnerCode,
                    style: TextStyle(fontSize: 12)),
                const SizedBox(height: 8),
                SizedBox(
                  width: 160,
                  child: TextField(
                    keyboardType: TextInputType.number,
                    maxLength: 4,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 8),
                    decoration: const InputDecoration(
                        counterText: '', border: OutlineInputBorder()),
                    onChanged: (val) =>
                        val.length == 4 ? _handleVerify(val) : null,
                  ),
                ),
              ],
            ],
          ),
        ),
        if (_shouldShowViewButton) ...[
          const SizedBox(height: 12),
          // 添加提示文字
          _buildTip(),
          const SizedBox(height: 8),
          Center(
            child: ElevatedButton.icon(
              onPressed: _isSelfieLoading ? null : _handleLoadSelfie,
              icon: _isSelfieLoading
                  ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white, // 加载时转圈也用白色
                ),
              )
                  : const Icon(Icons.face_retouching_natural, size: 20, color: Colors.white),
              label: Text(
                _isSelfieLoading ? 'Loading...' : L10n.of(context)!.toViewSelfie,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white, // 白字
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.secondary, // 红底 (使用你的红色变量)
                foregroundColor: Colors.white,       // 点击时的水波纹颜色
                elevation: 0,                        // 如果不需要阴影可以设为 0
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                minimumSize: const Size(120, 48),    // 保持厚实感
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8), // 方圆效果 (8-10 比较合适)
                ),
              ).copyWith(
                // 处理禁用状态（Loading时）的颜色，防止变灰太难看
                backgroundColor: WidgetStateProperty.resolveWith((states) {
                  if (states.contains(WidgetState.disabled)) {
                    return AppColor.secondary.withOpacity(0.6); // 禁用时稍微浅一点的红色
                  }
                  return AppColor.secondary;
                }),
              ),
            ),
          ),
          SizedBox(height: 150,)
        ],
        if (_selfieFuture != null) ...[
          const SizedBox(height: 12),
          // 添加提示文字
          _buildTip(),
          const SizedBox(height: 8),
          FutureBuilder<String?>(
            future: _selfieFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return _buildPhotoPlaceholder(const CircularProgressIndicator(strokeWidth: 2));
              }
              if (snapshot.hasError || snapshot.data == null) {
                return _buildPhotoPlaceholder(const Icon(Icons.broken_image, color: Colors.grey));
              }

              return Column(
                children: [
                  ZoomablePreviewImage(
                    imageUrl: snapshot.data!,
                    height: 180,
                    width: double.infinity,
                    onDisplayed: (){MeetingScheduleData.markSelfieViewed(scheduleType: widget.scheduleType, scheduleId: widget.orderId);},
                    canZoom: false,
                    needZoom: false,
                  ),
                ],
              );
            },
          ),
          SizedBox(height: 150,),
        ]
      ],
    );
  }
  Widget _buildTip(){
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [

        Expanded(child: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            style: TextStyle(fontSize: 14, color: AppColor.paragraph, height: 1.5),
            children: [
              TextSpan(text: L10n.of(context)!.selfiePrivacyTipPart1),
              TextSpan(
                text: L10n.of(context)!.selfiePrivacyTipHighlight,
                style: TextStyle(
                  color: AppColor.secondary, // 红色
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              TextSpan(text: L10n.of(context)!.selfiePrivacyTipPart2),
            ],
          ),
        ))
      ],
    );
  }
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
  Widget _buildPhotoPlaceholder(Widget child) {
    return Container(
      height: 180,
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColor.paragraph,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Center(child: child),
    );
  }

  Future<void> showDateTimePicker(BuildContext context) async {
    final int remaining =
        _meetingSchedule?.modificationRemaining ?? _maxModifyCount;

    final DateTime? pickedDate =
        await _showCustomDatePicker(context, remaining);
    if (pickedDate == null || !context.mounted) return;

    final now = DateTime.now().add(Duration(minutes: 1));
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: now.hour, minute: now.minute),
      initialEntryMode: TimePickerEntryMode.input,
      helpText: L10n.of(context)!.setMeetingTime2,
    );

    if (pickedTime == null) return;

    final selectedDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    _showConfirmDialog(selectedDateTime);
  }

  Future<DateTime?> _showCustomDatePicker(
      BuildContext context, int remaining) async {
    DateTime selectedDate = DateTime.now().add(const Duration(hours: 1));

    return showDialog<DateTime>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              titlePadding: const EdgeInsets.fromLTRB(16, 12, 8, 0),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${L10n.of(context)!.setMeetingDate} (${L10n.of(context)!.leftTime(remaining)})',
                      style: const TextStyle(
                          fontSize: 14, fontWeight: FontWeight.w600),
                    ),
                  ),
                  if (_meetingSchedule?.status == MeetingStatus.pending)
                    CustomDealButton(
                      text: L10n.of(context)!.cancelMeeting,
                      onPressed: () async {
                        Navigator.of(context).pop();
                        await handleCancel(widget.isOwner);
                      },
                      color: AppColor.primary,
                      isOutlined: false,
                    )
                  /*TextButton(
                    onPressed: () async{
                      await handleCancel(widget.isOwner);
                    },
                    child:  Text(L10n.of(context)!.cancelMeeting),
                  ),*/
                ],
              ),
              content: SizedBox(
                width: 500,
                height: 320,
                child: CalendarDatePicker(
                  initialDate: selectedDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 30)),
                  onDateChanged: (date) {
                    setDialogState(() {
                      selectedDate = date;
                    });
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: Text(L10n.of(context)!.cancel),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.of(dialogContext).pop(selectedDate),
                  child: Text(L10n.of(context)!.next),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showConfirmDialog(DateTime selectedTime) {
    final timeStr = DateFormat('yyyy-MM-dd HH:mm').format(selectedTime);
    final bool isRecreating =
        _meetingSchedule?.status == MeetingStatus.cancelled &&
            _meetingSchedule?.cancelBy == _meetingSchedule?.doerId;
    final int usedCount = _meetingSchedule?.modificationCount ?? 0;

    int remainingAfter;
    if (isRecreating) {
      remainingAfter = _maxModifyCount - usedCount;
    } else {
      remainingAfter = _maxModifyCount - usedCount - 1;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          L10n.of(context)!.confirmMeeting,
          style: TextStyle(
            color: AppColor.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${L10n.of(context)!.setMeetingTime}：',
              style: TextStyle(color: AppColor.paragraph, fontSize: 14),
            ),
            const SizedBox(height: 4),
            Text(
              timeStr,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColor.secondary,
                fontSize: 18,
              ),
            ),
            Divider(height: 30, color: AppColor.paragraph.withOpacity(0.2)),
            Text(
              L10n.of(context)!.leftModify(remainingAfter),
              style: TextStyle(
                fontSize: 13,
                color:
                    remainingAfter > 0 ? AppColor.primary : AppColor.secondary,
                fontWeight:
                    remainingAfter > 0 ? FontWeight.normal : FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              L10n.of(context)!.modifyTime,
              style: TextStyle(
                fontSize: 11,
                color: AppColor.paragraph,
                fontStyle: FontStyle.italic,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              L10n.of(context)!.back,
              style: TextStyle(color: AppColor.paragraph),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColor.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              final now = DateTime.now();
              final bool isWithinLockTime =
                  selectedTime.isBefore(now.add(Duration(minutes: _lockMins)));
              if (isWithinLockTime) {
                showPaymentVerifyDialog(
                    context: context,
                    title: L10n.of(context)!.lockTimeWarningTitle(
                        formatDuration(context, _lockMins)),
                    onVerified: (password) {
                      Navigator.pop(context);
                      _submitMeetingTime(selectedTime);
                    });
              } else {
                Navigator.pop(context);
                _submitMeetingTime(selectedTime);
              }
            },
            child: Text(L10n.of(context)!.confirmMeeting),
          ),
        ],
      ),
    );
  }

  Future<void> _handleLoadSelfie() async {
    setState(() => _isSelfieLoading = true);
    await _preventScreenshotOn();
    try {
      final String? url = await _fetchPartnerSelfieApi();
      _logger.e(url);
      if (url != null && url.isNotEmpty) {
        setState(() {
          _selfieFuture = Future.value(url);
        });
      } else {
      }
    } catch (e) {
      if(mounted) AppToast.alert(L10n.of(context)!.unknownError);
    } finally {
      if (mounted) setState(() => _isSelfieLoading = false);
    }
  }

  Future<void> _submitMeetingTime(DateTime selectedTime) async {
    context.loaderOverlay.show();
    try {
      final action = await canAction();
      if (!action) {
        AppToast.alert(L10n.of(context)!.orderUpdatedTip);
        return;
      }

      final res = await MeetingScheduleData.setMeetingSchedule(
        scheduleType: widget.scheduleType,
        scheduleId: widget.orderId,
        meetingTime: selectedTime,
      );
      if (res != null) {
        if (mounted) {
          AppToast.success(L10n.of(context)!.meetingSuccess);
        }
        setState(() {
          _meetingSchedule = res;
          _isMeetingLoading = false;
        });
        _initMeetingTimer();
        widget.onStatusChanged?.call(_meetingSchedule);
      }
    } finally {
      if (mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  Future<bool> canAction() async {
    if (widget.scheduleType == SCHEDULE_TYPE_DEAL) {
      final order =
          await Order.getDealById(context: context, ids: widget.orderId)
              as Order;
      return order.statusId == 14 && order.acceptStatusId == 21;
    } else {
      final order = await MysteryOrderApi.getOrderById(orderId: widget.orderId);
      final status = MysteryOrderStatus.fromId(order.orderStatus!);
      return status == MysteryOrderStatus.executing;
    }
  }

  Future<String?> _fetchPartnerSelfieApi()async{
    var queries = {
      'schedule_type': widget.scheduleType,
      'schedule_id': widget.orderId.toString(),
    };
    try{
      final res = await Api().get(path: 'api/meeting/selfie', queries: queries);
      if(res?.success ?? false){
        _logger.e(res);
        return res!.data!['partner_selfie'];
      }
    }catch(e){
      _logger.e(e);
    }
    return null;
  }

  int get _maxModifyCount =>
      int.tryParse(
          Global.settings['meeting_max_modify_count']?.toString() ?? '') ??
      2;

  int get _lockMins =>
      int.tryParse(Global.settings['meetup_lock_time']?.toString() ?? '') ??
      180;

  bool get _shouldShowViewButton {
    if (_meetingSchedule == null) return false;

    return _meetingSchedule!.confirmAt != null &&
        _meetingSchedule!.viewedPartnerSelfie == null &&
        _selfieFuture == null;
  }
}
