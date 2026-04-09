import 'dart:async';

import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../l10n/l10n.dart';
import '../../models/system_notification.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/toast.dart';
import 'jury_dispute_api.dart';
import 'jury_juror_case_screen.dart';

/// 由系統通知 Tab / `type: system` 推送進入：回覆是否擔任陪審員（接受／拒絕），時限內有效。
class JuryInvitationActionScreen extends StatefulWidget {
  const JuryInvitationActionScreen({super.key, required this.systemNotification});

  final SystemNotification systemNotification;

  @override
  State<JuryInvitationActionScreen> createState() => _JuryInvitationActionScreenState();
}

class _JuryInvitationActionScreenState extends State<JuryInvitationActionScreen> {
  int? _invitationId;
  String? _kind;
  String? _deadlineStr;
  String? _caseNo;
  int? _caseIdHint;
  String? _parseError;
  /// 後端邀請狀態（進頁 GET 對齊）；null 表示未拉到或失敗。
  String? _serverInvitationStatus;
  /// 首次拉取邀請詳情中（不擋上方說明與倒計時，僅底部區域）。
  bool _invitationLoading = false;
  /// 進頁時查詢是否已是陪審員（例如已按接受後退出），避免再顯示過期「接受」並觸發 invitation_not_pending。
  bool _checkingJuror = false;
  /// 後端依會員倍率計算的可獲貢獻值；未返回時介面暫用 100。
  int? _jurorCvRewardAmount;
  /// 已送出接受/拒絕，避免連點或成功後仍重複請求。
  bool _locked = false;
  Timer? _countdownTimer;

  @override
  void initState() {
    super.initState();
    _parseActionData();
    _countdownTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!mounted || _deadlineStr == null) {
        return;
      }
      setState(() {});
      _maybeStopCountdownTimer();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_parseError != null || _invitationId == null || _kind == null) {
        await _bootstrapIfAlreadyJuror();
        return;
      }
      setState(() => _invitationLoading = true);
      final inv = await JuryDisputeApi.getInvitation(_invitationId!, kind: _kind!);
      if (!mounted) {
        return;
      }
      setState(() {
        _invitationLoading = false;
        if (inv != null) {
          _serverInvitationStatus = inv['status']?.toString();
          final dl = inv['respond_deadline_at']?.toString();
          if (dl != null && dl.isNotEmpty) {
            _deadlineStr = dl;
          }
          _jurorCvRewardAmount = _parseJurorCvRewardAmount(inv['juror_cv_reward_amount']);
          if (_serverInvitationStatus == 'accepted') {
            _checkingJuror = true;
          }
        }
      });
      _maybeStopCountdownTimer();
      await _bootstrapIfAlreadyJuror();
    });
  }

  @override
  void dispose() {
    _countdownTimer?.cancel();
    super.dispose();
  }

  static int? _parseJurorCvRewardAmount(dynamic v) {
    if (v == null) {
      return null;
    }
    if (v is int) {
      return v > 0 ? v : null;
    }
    if (v is num) {
      final n = v.toInt();
      return n > 0 ? n : null;
    }
    final n = int.tryParse(v.toString());
    if (n == null || n <= 0) {
      return null;
    }
    return n;
  }

  int get _inviteCvRewardPoints => _jurorCvRewardAmount ?? 100;

  static String _formatHms(Duration d) {
    if (d.isNegative) {
      return '00:00:00';
    }
    final t = d.inSeconds;
    final h = t ~/ 3600;
    final m = (t % 3600) ~/ 60;
    final s = t % 60;
    return '${h.toString().padLeft(2, '0')}:${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }

  String _countdownDisplay() {
    final raw = _deadlineStr;
    if (raw == null || raw.isEmpty) {
      return '00:00:00';
    }
    final end = DateTime.tryParse(raw);
    if (end == null) {
      return '00:00:00';
    }
    return _formatHms(end.difference(DateTime.now()));
  }

  /// 回复时限已过（本地比對通知/接口里的 deadline）。
  bool get _isPastRespondDeadline {
    final raw = _deadlineStr;
    if (raw == null || raw.isEmpty) {
      return false;
    }
    final end = DateTime.tryParse(raw);
    if (end == null) {
      return false;
    }
    return !end.isAfter(DateTime.now());
  }

  bool get _inviteDeclinedUi => _serverInvitationStatus == 'declined';

  /// 已過期：後端狀態為 invite_expired，或待回覆但已超時；不含已拒絕。
  bool get _inviteExpiredUi {
    if (_inviteDeclinedUi) {
      return false;
    }
    if (_serverInvitationStatus == 'invite_expired') {
      return true;
    }
    if (_serverInvitationStatus == 'vote_waived') {
      return true;
    }
    if (_serverInvitationStatus == 'pending' && _isPastRespondDeadline) {
      return true;
    }
    if (_serverInvitationStatus == null && _isPastRespondDeadline) {
      return true;
    }
    return false;
  }

  bool get _showRespondButtons {
    if (_invitationLoading) {
      return false;
    }
    if (_inviteDeclinedUi || _inviteExpiredUi) {
      return false;
    }
    final st = _serverInvitationStatus;
    if (st == 'accepted' || st == 'vote_waived') {
      return false;
    }
    if (st != null && st != 'pending') {
      return false;
    }
    return !_isPastRespondDeadline;
  }

  /// 已拒絕／已過期／已無需操作時不顯示倒計時行，並停止 [Timer]。
  bool get _showCountdownLine =>
      !_inviteDeclinedUi && !_inviteExpiredUi && (_showRespondButtons || _invitationLoading);

  void _maybeStopCountdownTimer() {
    if (_showCountdownLine) {
      return;
    }
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  Future<void> _bootstrapIfAlreadyJuror() async {
    if (_parseError != null || _caseIdHint == null || _caseIdHint! < 1 || _kind == null) {
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() => _checkingJuror = true);
    final navigated = await _navigateToJurorCaseIfApplicable();
    if (!mounted) {
      return;
    }
    if (!navigated) {
      setState(() => _checkingJuror = false);
    }
  }

  /// 若當前用戶對該 [case_id] 已是接受狀態的陪審員，則進入投票／材料頁。
  Future<bool> _navigateToJurorCaseIfApplicable() async {
    if (_caseIdHint == null || _caseIdHint! < 1 || _kind == null || !mounted) {
      return false;
    }
    final role = await JuryDisputeApi.getCaseDetailRole(_caseIdHint!, kind: _kind!);
    if (!mounted || role != 'juror') {
      return false;
    }
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (context) => JuryJurorCaseScreen(
          caseId: _caseIdHint!,
          kind: _kind!,
        ),
      ),
    );
    return true;
  }

  void _parseActionData() {
    final map = widget.systemNotification.actionData;
    if (map == null || map.isEmpty) {
      setState(() => _parseError = 'empty');
      return;
    }
    try {
      final id = map['invitation_id'];
      final kind = map['kind']?.toString();
      final dl = map['respond_deadline_at']?.toString();
      final cid = map['case_id'];
      final cno = map['case_no']?.toString();
      if (id == null || kind == null || kind.isEmpty || dl == null || dl.isEmpty) {
        setState(() => _parseError = 'bad');
        return;
      }
      final invId = id is int ? id : int.tryParse(id.toString());
      final caseId = cid is int ? cid : int.tryParse('$cid');
      setState(() {
        _invitationId = invId;
        _kind = kind;
        _deadlineStr = dl;
        _caseNo = (cno != null && cno.isNotEmpty) ? cno : null;
        _caseIdHint = caseId;
        _parseError = invId == null ? 'bad' : null;
      });
    } catch (_) {
      setState(() => _parseError = 'bad');
    }
  }

  int? _caseIdFromResponse(Map<String, dynamic>? inv) {
    if (inv == null) {
      return null;
    }
    final c = inv['case_id'];
    if (c is int) {
      return c;
    }
    return int.tryParse('$c');
  }

  Future<void> _respond(bool accept) async {
    if (_invitationId == null || _kind == null || _locked) {
      return;
    }
    if (!_showRespondButtons) {
      return;
    }
    if (!mounted) {
      return;
    }
    final l = L10n.of(context)!;
    setState(() => _locked = true);

    void unlockIfStillHere() {
      if (!mounted) {
        return;
      }
      setState(() => _locked = false);
    }

    late final ({Map<String, dynamic>? invitation, String? failMessage}) out;
    try {
      context.loaderOverlay.show();
      out = await JuryDisputeApi.respondInvitation(
        _invitationId!,
        accept,
        kind: _kind!,
      );
    } catch (_) {
      unlockIfStillHere();
      return;
    } finally {
      if (mounted) {
        context.loaderOverlay.hide();
      }
    }
    if (!mounted) {
      return;
    }

    if (out.invitation != null) {
      final inv = out.invitation!;
      await SystemNotification.read(id: widget.systemNotification.id);
      if (!mounted) {
        return;
      }
      if (accept) {
        final caseId = _caseIdFromResponse(inv) ?? _caseIdHint;
        if (caseId != null && caseId > 0) {
          await Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (context) => JuryJurorCaseScreen(
                caseId: caseId,
                kind: _kind!,
              ),
            ),
          );
          return;
        }
      } else {
        if (mounted) {
          Navigator.of(context).pop();
        }
        return;
      }
      Navigator.of(context).pop();
      return;
    }

    final fail = (out.failMessage ?? '').trim();
    // 已接受/已拒絕後再點：後端回 invitation_not_pending
    if (fail == JuryDisputeApi.invitationNotPending) {
      await SystemNotification.read(id: widget.systemNotification.id);
      if (!mounted) {
        return;
      }
      AppToast.info(l.juryInviteAlreadyResponded);
      Navigator.of(context).pop();
      return;
    }
    if (fail == JuryDisputeApi.invitationExpired) {
      if (!mounted) {
        return;
      }
      AppToast.info(l.juryInviteExpired);
      Navigator.of(context).pop();
      return;
    }

    // 例如已接受後退出再進：改嘗試進案件頁
    if (await _navigateToJurorCaseIfApplicable()) {
      return;
    }
    if (fail.isNotEmpty && mounted) {
      AppToast.alert(fail);
    }
    unlockIfStillHere();
  }

  Widget _buildFooterActions(L10n l) {
    if (_invitationLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 20),
        child: Center(
          child: SizedBox(
            width: 28,
            height: 28,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }

    if (_inviteDeclinedUi) {
      return Text(
        l.juryInviteDeclined,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColor.title,
          height: 1.45,
        ),
      );
    }

    if (_inviteExpiredUi) {
      return Text(
        l.juryInviteExpired,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColor.title,
          height: 1.45,
        ),
      );
    }

    if (_showRespondButtons) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColor.primary,
                side: BorderSide(color: AppColor.primary),
                padding: const EdgeInsets.symmetric(vertical: 14),
                disabledForegroundColor: AppColor.paragraph.withOpacity(0.45),
              ),
              onPressed: (_locked || _checkingJuror) ? null : () => _respond(false),
              child: Text(l.juryInviteDecline),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                disabledBackgroundColor: AppColor.paragraph.withOpacity(0.35),
              ),
              onPressed: (_locked || _checkingJuror) ? null : () => _respond(true),
              child: Text(l.juryInviteAccept),
            ),
          ),
        ],
      );
    }

    return Text(
      l.juryInviteAlreadyResponded,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontSize: 15,
        color: AppColor.paragraph,
        height: 1.45,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context)!;
    final caseNoDisplay = _caseNo ?? '—';
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l.juryInviteActionTitle,
          style: const TextStyle(fontSize: 18, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: _parseError != null
              ? Text(l.juryInviteBadNotice, style: TextStyle(color: AppColor.paragraph))
              : _checkingJuror
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.only(top: 48),
                        child: CircularProgressIndicator(),
                      ),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          l.juryInviteCaseNo(caseNoDisplay),
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColor.title, height: 1.4),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l.juryInviteBodyLine1(_inviteCvRewardPoints),
                          style: TextStyle(fontSize: 15, color: AppColor.title, height: 1.4),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          l.juryInviteRewardRulesTitle,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColor.title,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l.juryInviteRewardRulesBody,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.paragraph,
                            height: 1.45,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l.juryInviteExampleCaption,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColor.title,
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          l.juryInviteExampleBody,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.paragraph,
                            height: 1.45,
                          ),
                        ),
                        if (_showCountdownLine) ...[
                          const SizedBox(height: 16),
                          Text(
                            l.juryInviteBodyLine2,
                            style: TextStyle(fontSize: 15, color: AppColor.title, height: 1.4),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            l.juryInviteCountdown(_countdownDisplay()),
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColor.title,
                              height: 1.3,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ],
                        const Spacer(),
                        _buildFooterActions(l),
                        const SizedBox(height: 24),
                      ],
                    ),
        ),
      ),
    );
  }
}
