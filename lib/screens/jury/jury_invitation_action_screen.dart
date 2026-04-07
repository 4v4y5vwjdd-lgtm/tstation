import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../l10n/l10n.dart';
import '../../models/system_notification.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import 'jury_dispute_api.dart';
import 'jury_juror_case_screen.dart';

/// 由系統通知 Tab / `type: system` 推送進入：回覆是否擔任陪審員（接受／不接受），時限內有效。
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
  int? _caseIdHint;
  String? _parseError;

  @override
  void initState() {
    super.initState();
    _parseActionData();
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
    if (_invitationId == null || _kind == null) {
      return;
    }
    if (!mounted) {
      return;
    }
    context.loaderOverlay.show();
    final inv = await JuryDisputeApi.respondInvitation(
      _invitationId!,
      accept,
      kind: _kind!,
    );
    if (mounted) {
      context.loaderOverlay.hide();
    }
    if (!mounted || inv == null) {
      return;
    }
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
    }
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context)!;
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
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l.juryInviteRewardLine,
                      style: TextStyle(fontSize: 15, color: AppColor.title, height: 1.4),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      l.juryInviteQuestion,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: AppColor.title),
                    ),
                    if (_deadlineStr != null) ...[
                      const SizedBox(height: 12),
                      Text(
                        l.juryInviteRespondBy(_deadlineStr!),
                        style: TextStyle(fontSize: 14, color: AppColor.paragraph, height: 1.4),
                      ),
                    ],
                    const Spacer(),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => _respond(true),
                        child: Text(l.juryInviteAccept),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColor.primary,
                          side: BorderSide(color: AppColor.primary),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => _respond(false),
                        child: Text(l.juryInviteDecline),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
        ),
      ),
    );
  }
}
