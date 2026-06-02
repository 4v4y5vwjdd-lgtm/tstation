import 'dart:async';

import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../l10n/l10n.dart';
import '../../models/system_notification.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/dialog.dart';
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
  /// 後端邀請狀態（進頁 GET 對齊）；null 表示尚未同步完成。
  String? _serverInvitationStatus;
  /// 後台同步邀請詳情中；不阻塞整頁，僅影響按鈕是否可點。
  bool _invitationSyncing = false;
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
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncCountdownTimer();
      _refreshInvitationFromServer();
    });
  }

  Future<void> _refreshInvitationFromServer() async {
    if (_parseError != null || _invitationId == null || _kind == null) {
      if (!mounted) {
        return;
      }
      if (_parseError == null) {
        await _bootstrapIfAlreadyJuror();
      }
      return;
    }

    final caseId = _caseIdHint;
    final kind = _kind!;

    if (!mounted) {
      return;
    }
    setState(() => _invitationSyncing = true);

    final inv = await JuryDisputeApi.getInvitation(_invitationId!, kind: kind);

    if (!mounted) {
      return;
    }

    String? status;
    if (inv != null) {
      status = inv['status']?.toString();
      final dl = inv['respond_deadline_at']?.toString();
      if (dl != null && dl.isNotEmpty) {
        _deadlineStr = dl;
      }
      _jurorCvRewardAmount = _parseJurorCvRewardAmount(inv['juror_cv_reward_amount']);
    }

    if (status == 'accepted' || status == 'vote_waived') {
      final cid = _caseIdFromResponse(inv) ?? caseId;
      if (cid != null && cid > 0) {
        if (!mounted) {
          return;
        }
        setState(() => _checkingJuror = true);
        final initialCase = await JuryDisputeApi.getCaseDetail(cid, kind: kind);
        if (!mounted) {
          return;
        }
        final navigated = await _openJurorCaseScreen(
          caseId: cid,
          knownRole: 'juror',
          initialCase: initialCase,
        );
        if (!mounted) {
          return;
        }
        if (navigated) {
          unawaited(SystemNotification.read(id: widget.systemNotification.id));
        } else {
          setState(() => _checkingJuror = false);
        }
        return;
      }
    }

    // invitation 拉取失敗時，兜底查 role（例如已接受後再點通知）。
    if (inv == null && caseId != null && caseId > 0) {
      final role = await JuryDisputeApi.getCaseDetailRole(caseId, kind: kind);
      if (!mounted) {
        return;
      }
      if (role == 'juror') {
        setState(() => _checkingJuror = true);
        final initialCase = await JuryDisputeApi.getCaseDetail(caseId, kind: kind);
        if (!mounted) {
          return;
        }
        final navigated = await _openJurorCaseScreen(
          caseId: caseId,
          knownRole: role,
          initialCase: initialCase,
        );
        if (!mounted) {
          return;
        }
        if (navigated) {
          unawaited(SystemNotification.read(id: widget.systemNotification.id));
        } else {
          setState(() => _checkingJuror = false);
        }
        return;
      }
    }

    if (!mounted) {
      return;
    }
    setState(() {
      _invitationSyncing = false;
      _serverInvitationStatus = status;
    });
    _syncCountdownTimer();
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

  bool get _showRespondButtonRow {
    if (_inviteDeclinedUi || _inviteExpiredUi || _checkingJuror) {
      return false;
    }
    if (_serverInvitationStatus == 'accepted' || _serverInvitationStatus == 'vote_waived') {
      return false;
    }
    if (_serverInvitationStatus == 'pending') {
      return !_isPastRespondDeadline;
    }
    // 同步前：用通知 deadline 先展示倒計時與禁用按鈕
    return _serverInvitationStatus == null && !_isPastRespondDeadline;
  }

  bool get _respondButtonsEnabled {
    return _serverInvitationStatus == 'pending' &&
        !_isPastRespondDeadline &&
        !_locked &&
        !_checkingJuror &&
        !_invitationSyncing;
  }

  /// 僅在內容穩定、且確實需要倒計時時顯示（轉跳陪審案件頁時不顯示，避免倒計時空轉）。
  /// 按下接受／拒絕送出後 [_locked] 為 true：立刻隱藏倒計時並停 Timer，避免等接口期間仍在跳秒。
  bool get _showCountdownLine =>
      !_locked &&
          !_inviteDeclinedUi &&
          !_inviteExpiredUi &&
          !_checkingJuror &&
          _showRespondButtonRow;

  void _maybeStopCountdownTimer() {
    if (_showCountdownLine) {
      return;
    }
    _countdownTimer?.cancel();
    _countdownTimer = null;
  }

  void _syncCountdownTimer() {
    _maybeStopCountdownTimer();
    if (!_showCountdownLine || _deadlineStr == null || _deadlineStr!.isEmpty) {
      return;
    }
    _countdownTimer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      if (!mounted) {
        return;
      }
      if (!_showCountdownLine) {
        _maybeStopCountdownTimer();
        return;
      }
      setState(() {});
    });
  }

  Future<void> _bootstrapIfAlreadyJuror() async {
    if (_parseError != null || _caseIdHint == null || _caseIdHint! < 1 || _kind == null) {
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() => _checkingJuror = true);
    final navigated = await _openJurorCaseScreen();
    if (!mounted) {
      return;
    }
    if (!navigated) {
      setState(() => _checkingJuror = false);
    }
    _syncCountdownTimer();
  }

  /// 進入陪審員案件頁；[knownRole] 為 `juror` 時跳過 role GET。
  Future<bool> _openJurorCaseScreen({
    int? caseId,
    String? knownRole,
    Map<String, dynamic>? initialCase,
  }) async {
    final cid = caseId ?? _caseIdHint;
    if (cid == null || cid < 1 || _kind == null || !mounted) {
      return false;
    }
    var role = knownRole;
    if (role != 'juror') {
      role = await JuryDisputeApi.getCaseDetailRole(cid, kind: _kind!);
      if (!mounted || role != 'juror') {
        return false;
      }
    }
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (context) => JuryJurorCaseScreen(
          caseId: cid,
          kind: _kind!,
          initialCase: initialCase,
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
    if (!_respondButtonsEnabled) {
      return;
    }
    if (!mounted) {
      return;
    }
    final l = L10n.of(context)!;
    setState(() => _locked = true);
    _maybeStopCountdownTimer();

    void unlockIfStillHere() {
      if (!mounted) {
        return;
      }
      setState(() => _locked = false);
      _syncCountdownTimer();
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
          final initialCase = await JuryDisputeApi.getCaseDetail(caseId, kind: _kind!);
          if (!mounted) {
            return;
          }
          await Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (context) => JuryJurorCaseScreen(
                caseId: caseId,
                kind: _kind!,
                initialCase: initialCase,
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
    if (await _openJurorCaseScreen()) {
      return;
    }
    if (fail.isNotEmpty && mounted) {
      AppToast.alert(fail);
    }
    unlockIfStillHere();
  }

  Future<void> _onAcceptPressed() async {
    if (_locked || _checkingJuror || !_respondButtonsEnabled) {
      return;
    }
    final l = L10n.of(context)!;
    final ok = await showMaterialConfirmDialog(
      context,
      title: l.juryInviteAcceptConfirmTitle,
      message: l.juryInviteAcceptConfirmMsg,
    );
    if (!mounted || !ok) {
      return;
    }
    await _respond(true);
  }

  Future<void> _onDeclinePressed() async {
    if (_locked || _checkingJuror || !_respondButtonsEnabled) {
      return;
    }
    final l = L10n.of(context)!;
    final ok = await showMaterialConfirmDialog(
      context,
      title: l.juryInviteDeclineConfirmTitle,
      message: l.juryInviteDeclineConfirmMsg,
    );
    if (!mounted || !ok) {
      return;
    }
    await _respond(false);
  }

  Widget? _buildBottomPanel(L10n l) {
    if (_checkingJuror) {
      return SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColor.primary),
              ),
              const SizedBox(width: 10),
              Text(
                l.juryInviteEnteringCase,
                style: TextStyle(fontSize: 15, color: AppColor.paragraph, height: 1.45),
              ),
            ],
          ),
        ),
      );
    }

    late final Widget content;
    if (_inviteDeclinedUi) {
      content = Text(
        l.juryInviteDeclined,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColor.title,
          height: 1.45,
        ),
      );
    } else if (_inviteExpiredUi) {
      content = Text(
        l.juryInviteExpired,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
          color: AppColor.title,
          height: 1.45,
        ),
      );
    } else if (_showRespondButtonRow) {
      content = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_showCountdownLine) ...[
            Text(
              l.juryInviteBodyLine2,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: AppColor.error,
                height: 1.4,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l.juryInviteCountdown(_countdownDisplay()),
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppColor.title,
                height: 1.3,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (_invitationSyncing)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 18),
              child: Center(
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColor.primary,
                  ),
                ),
              ),
            )
          else
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColor.primary,
                      side: BorderSide(color: AppColor.primary),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      disabledForegroundColor: AppColor.paragraph.withOpacity(0.45),
                    ),
                    onPressed: _respondButtonsEnabled ? _onDeclinePressed : null,
                    child: Text(l.juryInviteDecline),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColor.primary,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      disabledBackgroundColor: AppColor.paragraph.withOpacity(0.35),
                    ),
                    onPressed: _respondButtonsEnabled ? _onAcceptPressed : null,
                    child: Text(l.accept),
                  ),
                ),
              ],
            ),
        ],
      );
    } else if (_serverInvitationStatus != null) {
      content = Text(
        l.juryInviteAlreadyResponded,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 15,
          color: AppColor.paragraph,
          height: 1.45,
        ),
      );
    } else {
      content = Text(
        l.juryInviteBadNotice,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontSize: 15,
          color: AppColor.paragraph,
          height: 1.45,
        ),
      );
    }

    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: content,
      ),
    );
  }

  Widget _buildScrollBody(L10n l, String caseNoDisplay) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Column(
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
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context)!;
    final caseNoDisplay = _caseNo ?? '—';
    final bottomPanel = _buildBottomPanel(l);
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
        child: _parseError != null
            ? Padding(
          padding: const EdgeInsets.all(16),
          child: Text(l.juryInviteBadNotice, style: TextStyle(color: AppColor.paragraph)),
        )
            : Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: _buildScrollBody(l, caseNoDisplay)),
            if (bottomPanel != null) bottomPanel,
          ],
        ),
      ),
    );
  }
}
