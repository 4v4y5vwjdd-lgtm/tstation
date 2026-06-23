import 'dart:async';

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../models/user.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../styles/color.dart';
import 'jury_dispute_api.dart';
import 'jury_juror_case_screen.dart';

/// 「我的」頁：陪審員已接受邀請後的進行中案件入口（檔案 + 倒計時 → 陪審案件投票頁）。
class JuryActiveDutyPanel extends StatefulWidget {
  const JuryActiveDutyPanel({super.key});

  @override
  State<JuryActiveDutyPanel> createState() => JuryActiveDutyPanelState();
}

class JuryActiveDutyPanelState extends State<JuryActiveDutyPanel> {
  List<Map<String, dynamic>> _duties = const [];
  bool _loading = true;
  Timer? _ticker;

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted || !_needsSecondTick) {
        return;
      }
      setState(() {});
    });
    reload();
  }

  bool get _needsSecondTick {
    for (final d in _duties) {
      if (d['case_status']?.toString() != 'voting') {
        continue;
      }
      if (_jsonTruthy(d['has_voted'])) {
        continue;
      }
      final raw = d['vote_deadline_at']?.toString();
      if (raw != null && raw.isNotEmpty) {
        return true;
      }
    }
    return false;
  }

  List<Map<String, dynamic>> get _visibleDuties =>
      _duties.where(_shouldShowDutyCard).toList();

  /// 投票中且已過個人投票時限、仍未投票 → 不再展示（與後端 waive 邏輯一致）。
  bool _shouldShowDutyCard(Map<String, dynamic> duty) {
    if (_jsonTruthy(duty['has_voted'])) {
      return true;
    }
    return !_isPastVoteDeadline(duty);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Future<void> reload() async {
    final user = getIt.get<User>();
    if (!user.isLoggedIn) {
      if (!mounted) {
        return;
      }
      setState(() {
        _duties = const [];
        _loading = false;
      });
      return;
    }
    final rows = await JuryDisputeApi.listMyActiveDuties();
    if (!mounted) {
      return;
    }
    setState(() {
      _duties = rows;
      _loading = false;
    });
  }

  static bool _jsonTruthy(dynamic v) {
    if (v == true || v == 1) {
      return true;
    }
    if (v is String) {
      final s = v.trim().toLowerCase();
      return s == '1' || s == 'true' || s == 'yes';
    }
    return false;
  }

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

  bool _shouldShowVoteCountdown(Map<String, dynamic> duty) {
    if (!_shouldShowDutyCard(duty)) {
      return false;
    }
    if (duty['case_status']?.toString() != 'voting') {
      return false;
    }
    if (_jsonTruthy(duty['has_voted'])) {
      return false;
    }
    final raw = duty['vote_deadline_at']?.toString();
    if (raw == null || raw.isEmpty) {
      return false;
    }
    return !_isPastVoteDeadline(duty);
  }

  String _countdownText(Map<String, dynamic> duty) {
    final raw = duty['vote_deadline_at']?.toString();
    if (raw == null || raw.isEmpty) {
      return '00:00:00';
    }
    final end = DateTime.tryParse(raw);
    if (end == null) {
      return '00:00:00';
    }
    return _formatHms(end.difference(DateTime.now()));
  }

  String _subtitle(L10n l, Map<String, dynamic> duty) {
    if (_jsonTruthy(duty['has_voted'])) {
      return l.juryProfileDutyVoted;
    }
    if (_shouldShowVoteCountdown(duty)) {
      return l.juryProfileDutyVoteCountdown(_countdownText(duty));
    }
    return l.juryProfileDutyNotVoted;
  }

  bool _isPastVoteDeadline(Map<String, dynamic> duty) {
    if (duty['case_status']?.toString() != 'voting') {
      return false;
    }
    final raw = duty['vote_deadline_at']?.toString();
    if (raw == null || raw.isEmpty) {
      return false;
    }
    final end = DateTime.tryParse(raw);
    if (end == null) {
      return false;
    }
    return !end.isAfter(DateTime.now());
  }

  Future<void> _openDuty(Map<String, dynamic> duty) async {
    final kind = duty['kind']?.toString() ?? 'mystery';
    final raw = duty['case_id'];
    final caseId = raw is int ? raw : int.tryParse('$raw');
    if (caseId == null || caseId < 1 || !mounted) {
      return;
    }
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (context) => JuryJurorCaseScreen(caseId: caseId, kind: kind),
      ),
    );
    if (mounted) {
      await reload();
    }
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visibleDuties;
    if (_loading || visible.isEmpty) {
      return const SizedBox.shrink();
    }
    final l = L10n.of(context)!;
    return Column(
      children: visible.map((duty) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(15, 8, 15, 0),
          child: Material(
            color: const Color(0xFFE8F4FD),
            borderRadius: BorderRadius.circular(10),
            child: InkWell(
              borderRadius: BorderRadius.circular(10),
              onTap: () => _openDuty(duty),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF90CAF9)),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        l.juryProfileDutyTitle,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColor.title,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _subtitle(l, duty),
                        textAlign: TextAlign.end,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: const Color(0xFF1565C0),
                          height: 1.35,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
