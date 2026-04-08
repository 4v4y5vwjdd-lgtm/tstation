import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../enums/meeting_status.dart';
import '../../enums/mystery_order_status.dart';
import '../../l10n/l10n.dart';
import '../../models/meeting_schedule_data.dart';
import '../../models/order.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../screens/order/apis/mystery_order_api.dart';
import '../../styles/color.dart';
import '../../utils/common.dart';
import '../../utils/toast.dart';
import '../custom_deal_button.dart';

class OrderMeetupSection extends StatefulWidget {
  final int orderId;
  final bool isOwner;
  final String scheduleType;

  final Function(MeetingScheduleData? schedule)? onStatusChanged;
  final Future<void> Function()? onOrderCompleted;

  const OrderMeetupSection(
      {super.key,
      required this.orderId,
      required this.isOwner,
      required this.scheduleType,
      this.onStatusChanged,
      this.onOrderCompleted});

  @override
  State<OrderMeetupSection> createState() => OrderMeetupSectionState();
}

class OrderMeetupSectionState extends State<OrderMeetupSection>
    with WidgetsBindingObserver {
  static const int _maxModifyCount = 3;
  static const int _lockHours = 3;
  MeetingScheduleData? _meetingSchedule;
  bool _isMeetingLoading = true;
  bool _isTimeArrived = false;
  bool _isVerified = false;
  Timer? _meetingTimer;
  Timer? _lockCheckTimer;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadMeetingSchedule();
  }

  @override
  void dispose() {
    _meetingTimer?.cancel();
    _lockCheckTimer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _loadMeetingSchedule();
    }
  }

  // --- 逻辑处理 ---

  Future<void> _loadMeetingSchedule() async {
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
      final lockStart = _meetingSchedule!.meetingTime
          .subtract(const Duration(hours: _lockHours));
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
    final lockTime = meetingTime.subtract(const Duration(hours: _lockHours));

    if (now.isAfter(meetingTime)) {
      setState(() => _isTimeArrived = true);
    } else {
      setState(() => _isTimeArrived = false);
      _meetingTimer = Timer(meetingTime.difference(now), () {
        if (mounted) setState(() => _isTimeArrived = true);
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
  Future<void> handleDoerCancel() async {
    if (_meetingSchedule!.doerCancelRemaining <= 0) {
      AppToast.alert('您的取消次數已用完');
      return;
    }

    final action = await canAction();
    if (!action) {
      AppToast.alert('訂單狀態已更新，操作已取消');
      return;
    }

    final confirmCancel = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('取消見面預約',
            style: TextStyle(
                color: AppColor.primary, fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('確定要取消本次見面嗎？'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppColor.secondary.withOpacity(0.05),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '• ${L10n.of(context)!.meetingCancelTip}',
                    style: TextStyle(
                        color: AppColor.secondary,
                        fontSize: 13,
                        fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '• 您目前還剩：${_meetingSchedule!.doerCancelRemaining} 次',
                    style: TextStyle(color: AppColor.paragraph, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('返回', style: TextStyle(color: AppColor.paragraph)),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('確定取消',
                style: TextStyle(
                    color: AppColor.secondary, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );

    if (confirmCancel != true) return;

    context.loaderOverlay.show();
    final res = await MeetingScheduleData.cancel(
        scheduleType: widget.scheduleType, scheduleId: widget.orderId);
    context.loaderOverlay.hide();

    if (res) {
      AppToast.success('已取消本次預約');
      await _loadMeetingSchedule();

      if (mounted) {
        showDialog(
          context: context,
          barrierDismissible: false,
          builder: (context) => AlertDialog(
            title: const Text('任務狀態確認'),
            content: const Text('您已取消見面預約。請問您是否已經實際完成了本次任務？'),
            actions: [
              // 分支：尚未完成 -> 直接关闭，回到订单页
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('任務尚未完成'),
              ),
              ElevatedButton(
                style:
                    ElevatedButton.styleFrom(backgroundColor: AppColor.primary),
                onPressed: () async {
                  Navigator.pop(context);
                  if (widget.onOrderCompleted != null) {
                    context.loaderOverlay.show();
                    try {
                      await widget.onOrderCompleted!.call();
                    } catch (e, s) {
                      getIt.get<Logger>().e(e, stackTrace: s);
                    } finally {
                      if (context.mounted) context.loaderOverlay.hide();
                    }
                  }
                },
                child: const Text('已完成任務'),
              ),
            ],
          ),
        );
      }
    }
  }

  void _handleVerify(String input) async {
    context.loaderOverlay.show();

    try {
      final action = await canAction();
      if (!action) {
        AppToast.alert('訂單狀態已更新，操作已取消');
        return;
      }

      final response = await MeetingScheduleData.confirmed(
          scheduleType: widget.scheduleType,
          scheduleId: widget.orderId,
          input: input);

      if (response) {
        final updatedSchedule = await MeetingScheduleData.getMeetingSchedule(
            scheduleType: widget.scheduleType, scheduleId: widget.orderId);

        AppToast.success('验证成功');

        setState(() {
          _isVerified = true;

          _meetingSchedule = updatedSchedule;

          if (widget.isOwner) {
            final myPart = _meetingSchedule!.verifyCode.substring(0, 4);

            _meetingSchedule!.verifyCode = '$myPart $input';
          } else {
            final myPart = _meetingSchedule!.verifyCode.substring(5, 9);

            _meetingSchedule!.verifyCode = '$input $myPart';
          }
        });
        await MeetingScheduleData.markSelfieViewed(
            scheduleType: widget.scheduleType, scheduleId: widget.orderId);
        widget.onStatusChanged?.call(_meetingSchedule);
      } else {
        AppToast.alert('验证码不匹配，请重新核对');
      }
    } finally {
      if (mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  Future<void> _handleCompleteAuth() async {
    try {
      context.loaderOverlay.show();
      await MeetingScheduleData.markSelfieViewed(
          scheduleType: widget.scheduleType, scheduleId: widget.orderId);
      _loadMeetingSchedule();
    } finally {
      if (mounted) context.loaderOverlay.hide();
    }

    AppToast.success('認證已完成');
  }

  bool get isShowConfirmed {
    if (_meetingSchedule == null) return false;
    return (_meetingSchedule!.confirmAt != null &&
        _meetingSchedule!.partnerSelfie != null);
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
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.gpp_good, size: 20, color: AppColor.secondary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            L10n.of(context)!.meetingTip,
            style:
                TextStyle(fontSize: 13, color: AppColor.paragraph, height: 1.4),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    if (widget.isOwner) {
      bool isCancelledByDoer =
          _meetingSchedule?.status == MeetingStatus.cancelled;
      return Column(
        children: [
          if (isCancelledByDoer)
            Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: Text('對方已取消之前的預約，請重新商議時間',
                  style: TextStyle(
                      color: AppColor.secondary,
                      fontSize: 12,
                      fontWeight: FontWeight.bold)),
            ),
          Center(
            child: CustomDealButton(
              text: isCancelledByDoer ? '重新發起面交' : '設定見面時間',
              onPressed: () => showDateTimePicker(context),
              color: AppColor.primary,
              height: 40,
            ),
          ),
        ],
      );
    }
    return Center(
      child: Text('等待買家設定見面時間...',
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
                  child: _buildTag('時間已鎖定 (禁止變更)', AppColor.secondary),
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
                        '修改時間 (剩 ${_meetingSchedule!.modificationRemaining} 次)'),
                  ),
                if (!widget.isOwner)
                  _meetingSchedule!.doerCancelRemaining > 0
                      ? TextButton.icon(
                          onPressed: handleDoerCancel,
                          icon: Icon(Icons.cancel_outlined,
                              size: 16, color: AppColor.secondary),
                          label: Text(
                              '取消見面 (剩 ${_meetingSchedule!.doerCancelRemaining} 次)',
                              style: TextStyle(color: AppColor.secondary)),
                        )
                      : Text('取消次數已用完',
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
              Text(_isVerified ? '身份核對成功' : '雙方身份核對',
                  style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: _isVerified ? AppColor.success : AppColor.url)),
              const SizedBox(height: 12),
              Text('您的验证码 (提供給對方)',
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
                    const SizedBox(width: 8),
                    Text('已完成認證',
                        style: TextStyle(
                            color: AppColor.success,
                            fontWeight: FontWeight.bold,
                            fontSize: 16)),
                  ],
                ),
              ] else ...[
                const Divider(height: 24),
                const Text('請輸入對方手機顯示的 4 位驗證碼', style: TextStyle(fontSize: 12)),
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
              if (isShowConfirmed) ...[
                const Divider(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primary,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                    ),
                    onPressed: _handleCompleteAuth,
                    child: const Text('完成認證',
                        style: TextStyle(color: Colors.white)),
                  ),
                ),
              ]
            ],
          ),
        ),
        if (_meetingSchedule!.partnerSelfie != null) ...[
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: appImage(_meetingSchedule!.partnerSelfie!,
                height: 180, width: double.infinity, fit: BoxFit.cover),
          ),
        ]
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

  Future<void> showDateTimePicker(BuildContext context) async {
    print('showDateTimePicker');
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

    if (pickedDate == null || !context.mounted) return;
    final now = DateTime.now().add(Duration(minutes: 1));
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
    final bool isFirstTime = _meetingSchedule == null;
    final bool isRecreating =
        _meetingSchedule?.status == MeetingStatus.cancelled;
    final int usedCount = _meetingSchedule?.modificationCount ?? 0;

    int remainingAfter;
    if (isFirstTime || isRecreating) {
      remainingAfter = _maxModifyCount - usedCount;
    } else {
      remainingAfter = _maxModifyCount - usedCount - 1;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          '確認提交時間',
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
              '約定時間：',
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
            if (isFirstTime || isRecreating) ...[
              Text(
                '• 這是您的首次預約設定',
                style: TextStyle(
                  fontSize: 13,
                  color: AppColor.url,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                '• 提交後您還有 2 次修改機會',
                style: TextStyle(fontSize: 13, color: AppColor.paragraph),
              ),
            ] else ...[
              Text(
                '• 累計已修改：$usedCount 次',
                style: TextStyle(fontSize: 13, color: AppColor.paragraph),
              ),
              const SizedBox(height: 4),
              Text(
                remainingAfter > 0
                    ? '• 提交後剩餘：$remainingAfter 次修改機會'
                    : '• 注意：這是最後一次修改機會！',
                style: TextStyle(
                  fontSize: 13,
                  color: remainingAfter > 0
                      ? AppColor.primary
                      : AppColor.secondary,
                  fontWeight:
                      remainingAfter > 0 ? FontWeight.normal : FontWeight.bold,
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text(
              '※ 雙方各有 2 次變更/取消預約的權利',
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
              '返回',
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
      final action = await canAction();
      if (!action) {
        AppToast.alert('訂單狀態已更新，操作已取消');
        return;
      }

      final res = await MeetingScheduleData.setMeetingSchedule(
        scheduleType: widget.scheduleType,
        scheduleId: widget.orderId,
        meetingTime: selectedTime,
      );
      if (res != null) {
        AppToast.success('设定成功');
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
}
