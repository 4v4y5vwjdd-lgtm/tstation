import 'dart:async';
import 'dart:math' show min;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/common.dart';
import '../../utils/dialog.dart';
import '../../utils/jury_date_format.dart';
import '../../utils/toast.dart';
import 'jury_dispute_api.dart';

class JuryJurorCaseScreen extends StatefulWidget {
  const JuryJurorCaseScreen({super.key, required this.caseId, this.kind = 'mystery'});

  final int caseId;

  /// `mystery` → `/api/jury/mystery/*`，`deal` → `/api/jury/deal/*`
  final String kind;

  @override
  State<JuryJurorCaseScreen> createState() => _JuryJurorCaseScreenState();
}

class _JuryJurorCaseScreenState extends State<JuryJurorCaseScreen> {
  Map<String, dynamic>? _case;
  bool _loading = true;
  String? _voteChoice;
  final TextEditingController _voteReasonController = TextEditingController();
  Timer? _deadlineTicker;

  static const Color _pageBg = Color(0xFFF0F2F5);
  static const int _reasonMin = 20;
  static const int _reasonMax = 100;

  @override
  void initState() {
    super.initState();
    _voteReasonController.addListener(_onReasonChanged);
    _deadlineTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _shouldShowVoteCountdown) {
        setState(() {});
      }
    });
    _load();
  }

  void _onReasonChanged() {
    if (mounted) {
      setState(() {});
    }
  }

  bool get _shouldShowVoteCountdown {
    if (_case == null || _case!['status'] != 'voting') {
      return false;
    }
    final raw = _case!['my_vote_deadline_at'] ?? _case!['vote_deadline_at'];
    return raw != null && raw.toString().isNotEmpty;
  }

  @override
  void dispose() {
    _deadlineTicker?.cancel();
    _voteReasonController.removeListener(_onReasonChanged);
    _voteReasonController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final c = await JuryDisputeApi.getCaseDetail(widget.caseId, kind: widget.kind);
    if (!mounted) {
      return;
    }
    setState(() {
      _case = c;
      _loading = false;
    });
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

  String _voteCountdownDisplay() {
    final raw = _case?['my_vote_deadline_at'] ?? _case?['vote_deadline_at'];
    if (raw == null) {
      return '00:00:00';
    }
    final end = DateTime.tryParse(raw.toString());
    if (end == null) {
      return '00:00:00';
    }
    return _formatHms(end.difference(DateTime.now()));
  }

  /// 投票時限已過（與後端 `vote_deadline_passed` 一致）；未投票時改為僅展示說明，不可再提交。
  bool get _isPastVoteDeadline {
    if (_case == null || _case!['status'] != 'voting') {
      return false;
    }
    if (_case!['has_voted'] == true) {
      return false;
    }
    final raw = _case!['my_vote_deadline_at'] ?? _case!['vote_deadline_at'];
    if (raw == null || raw.toString().isEmpty) {
      return false;
    }
    final end = DateTime.tryParse(raw.toString());
    if (end == null) {
      return false;
    }
    return !end.isAfter(DateTime.now());
  }

  bool get _canSubmitVote {
    final r = _voteReasonController.text.trim();
    return _voteChoice != null && r.length >= _reasonMin && r.length <= _reasonMax;
  }

  Future<void> _onSubmitVotePressed(L10n l) async {
    if (_isPastVoteDeadline) {
      return;
    }
    final reason = _voteReasonController.text.trim();
    if (reason.length < _reasonMin) {
      AppToast.info(l.juryVoteReasonTooShort);
      return;
    }
    if (reason.length > _reasonMax) {
      AppToast.info(l.juryVoteReasonTooLong);
      return;
    }
    final v = _voteChoice;
    if (v == null) {
      return;
    }
    final partyLabel = v == 'dealer' ? l.juryRoleDealerShort : l.juryRoleApplicantShort;
    final confirmed = await showJuryVoteConfirmDialog(context, partyLabel);
    if (confirmed != true || !mounted) {
      return;
    }
    final updated = await JuryDisputeApi.submitVote(
      widget.caseId,
      v,
      kind: widget.kind,
      voteReason: reason,
    );
    if (!mounted) {
      return;
    }
    if (updated != null) {
      setState(() => _case = updated);
    } else {
      await _load();
    }
  }

  L10n _l10n(BuildContext context) {
    final fromContext = L10n.of(context);
    if (fromContext != null) {
      return fromContext;
    }
    final sl = AppLocalization.currentLocale ?? AppLocalization.defaultLocale;
    return lookupL10n(sl.locale);
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColor.paragraph.withOpacity(0.1)),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ],
    );
  }

  Widget _sectionHeading(L10n l, {required IconData icon, required String title}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 22, color: AppColor.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColor.title,
              height: 1.3,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = _l10n(context);
    return Scaffold(
      backgroundColor: _pageBg,
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l.juryCaseTitle,
          style: const TextStyle(fontSize: 18, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: RefreshIndicator(
          onRefresh: _load,
          child: _loading
              ? ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: const [
              SizedBox(height: 120),
              Center(child: CircularProgressIndicator()),
            ],
          )
              : ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              if (_case == null)
                Text(l.noResult, style: TextStyle(color: AppColor.paragraph))
              else ...[
                _buildCaseNoCard(l),
                const SizedBox(height: 12),
                _buildTaskSection(context, l),
                const SizedBox(height: 12),
                _buildCompletionCard(context, l),
                const SizedBox(height: 12),
                _buildTimelineCard(context, l),
                if (_shouldShowVoteCountdown) ...[
                  const SizedBox(height: 12),
                  _buildVoteCountdownBanner(l),
                ],
                if (_case!['status'] == 'closed' && _case!['result'] != null) ...[
                  const SizedBox(height: 12),
                  _buildVerdictCard(l),
                ],
                if (_case!['status'] == 'voting' && _case!['has_voted'] != true && !_isPastVoteDeadline) ...[
                  const SizedBox(height: 16),
                  _buildVoteCard(l),
                ],
                if (_case!['has_voted'] == true && _case!['status'] == 'voting')
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        decoration: BoxDecoration(
                          color: AppColor.primary.withOpacity(0.08),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.check_circle_outline, color: AppColor.primary, size: 20),
                            const SizedBox(width: 8),
                            Text(
                              l.juryVoted,
                              style: TextStyle(
                                color: AppColor.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                if (_case!['status'] == 'recruiting')
                  Padding(
                    padding: const EdgeInsets.only(top: 20),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE3F2FD),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFF1565C0).withOpacity(0.2)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.hourglass_empty, size: 22, color: Color(0xFF1565C0)),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              l.juryStatusRecruiting,
                              style: TextStyle(
                                color: AppColor.paragraph,
                                fontSize: 14,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCaseNoCard(L10n l) {
    final raw = _case!['case_no']?.toString().trim();
    if (raw == null || raw.isEmpty) {
      return const SizedBox.shrink();
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Text(
        l.juryInviteCaseNo(raw),
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w600,
          color: AppColor.title,
          height: 1.35,
        ),
      ),
    );
  }

  Widget _buildTaskSection(BuildContext context, L10n l) {
    final ctx = _case!['context'];
    final ctxMap = ctx is Map ? ctx : null;
    final listing = ctxMap != null ? (ctxMap['listing_details']?.toString() ?? '').trim() : '';
    final ac = ctxMap != null ? (ctxMap['application_content']?.toString() ?? '').trim() : '';
    final arRaw = ctxMap?['application_require']?.toString();
    final ar = arRaw != null ? arRaw.trim() : '';
    final title = (_case!['deal_title']?.toString() ?? '').trim();
    final style = TextStyle(color: AppColor.paragraph, fontSize: 14, height: 1.45);
    final captionStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: AppColor.title,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading(l, icon: Icons.folder_outlined, title: l.jurySectionTaskData),
          const SizedBox(height: 14),
          Text(l.juryTaskTitleLabel, style: captionStyle),
          const SizedBox(height: 6),
          Text(
            title.isEmpty ? '—' : title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColor.title,
              height: 1.35,
            ),
          ),
          if (listing.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(l.juryTaskDescLabel, style: captionStyle),
            const SizedBox(height: 6),
            _ExpandablePlainText(text: listing, style: style, l: l),
          ],
          if (ac.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(l.juryPartyCaseApplicationContentCaption, style: captionStyle),
            const SizedBox(height: 6),
            _ExpandablePlainText(text: ac, style: style, l: l),
          ],
          if (ar.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(l.juryPartyCaseApplicationRequireCaption, style: captionStyle),
            const SizedBox(height: 6),
            _ExpandablePlainText(text: ar, style: style, l: l),
          ],
        ],
      ),
    );
  }

  Widget _buildCompletionCard(BuildContext context, L10n l) {
    final ce = _case!['completion_evidence'];
    final style = TextStyle(color: AppColor.paragraph, fontSize: 14, height: 1.45);
    final captionStyle = TextStyle(
      fontSize: 13,
      fontWeight: FontWeight.w600,
      color: AppColor.title,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading(l, icon: Icons.verified_outlined, title: l.jurySectionCompletionHeading),
          const SizedBox(height: 14),
          if (ce is! Map)
            Text(l.juryEvidenceNoCompletionExtras, style: style)
          else ...[
                () {
              final remarks = ce['remarks']?.toString().trim() ?? '';
              final imgsRaw = ce['images'];
              final urls = <String>[];
              if (imgsRaw is List) {
                for (final row in imgsRaw) {
                  if (row is Map && row['url'] != null) {
                    final u = row['url'].toString();
                    if (u.isNotEmpty) {
                      urls.add(u);
                    }
                  }
                }
              }
              final completedAt = ce['completed_at']?.toString();
              final empty = remarks.isEmpty && urls.isEmpty && (completedAt == null || completedAt.isEmpty);
              if (empty) {
                return Text(l.juryEvidenceNoCompletionExtras, style: style);
              }
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (completedAt != null && completedAt.isNotEmpty) ...[
                    Row(
                      children: [
                        Icon(Icons.event, size: 16, color: AppColor.paragraph.withOpacity(0.8)),
                        const SizedBox(width: 6),
                        Text(
                          formatJuryDateTimeForDisplay(completedAt),
                          style: TextStyle(color: AppColor.paragraph, fontSize: 13, fontWeight: FontWeight.w500),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],
                  if (urls.isNotEmpty) ...[
                    Text(l.juryCompletionPhotosLabel, style: captionStyle),
                    const SizedBox(height: 8),
                    _ExpandableImageGrid(urls: urls, l: l),
                    const SizedBox(height: 12),
                  ],
                  if (remarks.isNotEmpty) ...[
                    Text(l.juryCompletionDescLabel, style: captionStyle),
                    const SizedBox(height: 6),
                    _ExpandablePlainText(text: remarks, style: style, l: l),
                  ],
                ],
              );
            }(),
          ],
        ],
      ),
    );
  }

  Widget _buildTimelineCard(BuildContext context, L10n l) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _sectionHeading(l, icon: Icons.forum_outlined, title: l.jurySectionTimelineHeading),
          const SizedBox(height: 12),
          ..._buildTimelineEntries(context, l),
        ],
      ),
    );
  }

  Widget _buildVoteCountdownBanner(L10n l) {
    if (_isPastVoteDeadline) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFFFEBEE),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFE57373).withOpacity(0.55)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(Icons.event_busy, size: 20, color: Color(0xFFC62828)),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                l.juryVoteDeadlinePassed,
                style: TextStyle(
                  color: AppColor.title,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8E1),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFFC107).withOpacity(0.45)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.schedule, size: 20, color: Color(0xFFF57C00)),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.juryVoteCountdownIntro,
                  style: TextStyle(
                    color: AppColor.paragraph,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  l.juryVoteCountdownLine(_voteCountdownDisplay()),
                  style: TextStyle(
                    color: AppColor.title,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    height: 1.3,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVerdictCard(L10n l) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2E7D32).withOpacity(0.25)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.gavel, size: 22, color: Color(0xFF2E7D32)),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  _case!['result'] == 'dealer' ? l.juryResultDealerWins : l.juryResultApplicantWins,
                  style: const TextStyle(
                    color: Color(0xFF2E7D32),
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          if (_case!['completed_at'] != null) ...[
            const SizedBox(height: 10),
            Text(
              l.juryCaseCompletedAt(
                formatJuryDateTimeForDisplay(_case!['completed_at'].toString()),
              ),
              style: TextStyle(color: AppColor.paragraph, fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildVoteCard(L10n l) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _sectionHeading(l, icon: Icons.how_to_vote_outlined, title: l.juryVoteSubmit),
          const SizedBox(height: 8),
          RadioListTile<String>(
            contentPadding: EdgeInsets.zero,
            title: Text(l.juryVoteDealer),
            value: 'dealer',
            groupValue: _voteChoice,
            activeColor: AppColor.primary,
            onChanged: (v) => setState(() => _voteChoice = v),
          ),
          RadioListTile<String>(
            contentPadding: EdgeInsets.zero,
            title: Text(l.juryVoteApplicant),
            value: 'applicant',
            groupValue: _voteChoice,
            activeColor: AppColor.primary,
            onChanged: (v) => setState(() => _voteChoice = v),
          ),
          const SizedBox(height: 8),
          Text(l.juryVoteReasonLabel, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColor.title)),
          const SizedBox(height: 6),
          TextField(
            controller: _voteReasonController,
            maxLines: 4,
            maxLength: _reasonMax,
            decoration: InputDecoration(
              hintText: l.juryVoteReasonHint,
              filled: true,
              fillColor: _pageBg,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColor.paragraph.withOpacity(0.2)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: AppColor.paragraph.withOpacity(0.2)),
              ),
            ),
            buildCounter: (context, {required currentLength, required isFocused, maxLength}) {
              final len = _voteReasonController.text.trim().length;
              final ok = len >= _reasonMin && len <= _reasonMax;
              return Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  '$currentLength/$_reasonMax',
                  style: TextStyle(
                    fontSize: 12,
                    color: ok ? AppColor.paragraph : Colors.orange.shade800,
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              onPressed: _canSubmitVote ? () => _onSubmitVotePressed(l) : null,
              child: Text(l.submit),
            ),
          ),
        ],
      ),
    );
  }

  String _roleLabel(L10n l, String role) {
    switch (role) {
      case 'dealer':
        return l.juryRoleDealerShort;
      case 'applicant':
        return l.juryRoleApplicantShort;
      default:
        return l.juryRolePartyShort;
    }
  }

  List<dynamic> _dedupedTimelineEntries() {
    final raw = _case?['dispute_timeline'];
    if (raw is! List || raw.isEmpty) {
      return const [];
    }
    final out = <dynamic>[];
    for (final e in raw) {
      if (e is! Map) {
        continue;
      }
      if (out.isNotEmpty) {
        final prev = out.last;
        if (prev is Map) {
          final ps = (prev['text'] ?? '').toString().trim();
          final cs = (e['text'] ?? '').toString().trim();
          final pr = prev['role']?.toString() ?? '';
          final cr = e['role']?.toString() ?? '';
          if (ps.isNotEmpty && ps == cs && pr == cr) {
            continue;
          }
        }
      }
      out.add(e);
    }
    return out;
  }

  List<Widget> _buildTimelineEntries(BuildContext context, L10n l) {
    final list = _dedupedTimelineEntries();
    if (list.isEmpty) {
      return [
        Text(
          l.juryEvidenceNoTimeline,
          style: TextStyle(color: AppColor.paragraph, fontSize: 14),
        ),
      ];
    }
    return list.map<Widget>((e) {
      if (e is! Map) {
        return const SizedBox.shrink();
      }
      final role = e['role']?.toString() ?? 'party';
      final at = e['at']?.toString() ?? '';
      final text = e['text']?.toString() ?? '';
      final imgsRaw = e['images'];
      final timelineUrls = <String>[];
      if (imgsRaw is List) {
        for (final row in imgsRaw) {
          if (row is Map && row['url'] != null) {
            final u = row['url'].toString();
            if (u.isNotEmpty) {
              timelineUrls.add(u);
            }
          }
        }
      }
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(12, 10, 10, 10),
          decoration: BoxDecoration(
            color: _pageBg,
            borderRadius: BorderRadius.circular(8),
            border: Border(
              left: BorderSide(color: AppColor.primary.withOpacity(0.75), width: 3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.juryEvidenceTimelineLine(_roleLabel(l, role), formatJuryDateTimeForDisplay(at)),
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColor.title,
                ),
              ),
              const SizedBox(height: 6),
              if (text.isNotEmpty)
                _ExpandablePlainText(
                  key: ValueKey('tl_${role}_${at}_${text.hashCode}'),
                  text: text,
                  style: TextStyle(color: AppColor.paragraph, fontSize: 14, height: 1.4),
                  l: l,
                ),
              if (timelineUrls.isNotEmpty) ...[
                if (text.isNotEmpty) const SizedBox(height: 8),
                _ExpandableImageGrid(urls: timelineUrls, l: l, compact: true),
              ],
            ],
          ),
        ),
      );
    }).toList();
  }
}

class _ExpandablePlainText extends StatefulWidget {
  const _ExpandablePlainText({
    super.key,
    required this.text,
    required this.style,
    required this.l,
    this.collapsedMaxLines = 2,
  });

  final String text;
  final TextStyle style;
  final L10n l;
  /// 摺疊時最多顯示行數；超出則顯示「展開」。
  final int collapsedMaxLines;

  @override
  State<_ExpandablePlainText> createState() => _ExpandablePlainTextState();
}

class _ExpandablePlainTextState extends State<_ExpandablePlainText> {
  bool _expanded = false;

  TextStyle _effectiveStyle(BuildContext context) {
    return DefaultTextStyle.of(context).style.merge(widget.style);
  }

  bool _needsExpandToggle(
      BuildContext context,
      TextStyle effectiveStyle,
      double maxWidth,
      TextDirection direction,
      ) {
    final t = widget.text.trim();
    if (t.isEmpty) {
      return false;
    }
    if (!maxWidth.isFinite || maxWidth <= 0) {
      return false;
    }
    final tp = TextPainter(
      text: TextSpan(text: t, style: effectiveStyle),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      textDirection: direction,
    )..layout(maxWidth: maxWidth);
    return tp.computeLineMetrics().length > widget.collapsedMaxLines;
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.text.trim();
    if (t.isEmpty) {
      return const SizedBox.shrink();
    }
    final direction = Directionality.of(context);
    final effectiveStyle = _effectiveStyle(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenW = MediaQuery.sizeOf(context).width;
        var maxW = constraints.maxWidth;
        if (!maxW.isFinite || maxW <= 0) {
          maxW = screenW - 86;
        } else if (maxW > screenW - 48) {
          // 正文區寬度應明顯小於屏寬；若拿到近整屏寬，多為約束未正確縮窄，用列表+卡片+氣泡近似寬度測量，否則會少算行數、漏掉「展開」。
          maxW = screenW - 86;
        } else {
          maxW = min(maxW, screenW);
        }
        final needsToggle = _needsExpandToggle(context, effectiveStyle, maxW, direction);
        if (!needsToggle) {
          return Text(t, style: widget.style);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              t,
              style: widget.style,
              maxLines: _expanded ? null : widget.collapsedMaxLines,
              overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => setState(() => _expanded = !_expanded),
                icon: Icon(_expanded ? Icons.expand_less : Icons.expand_more, size: 20),
                label: Text(_expanded ? widget.l.juryCollapse : widget.l.juryExpand),
                style: TextButton.styleFrom(
                  foregroundColor: AppColor.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _ExpandableImageGrid extends StatefulWidget {
  const _ExpandableImageGrid({
    required this.urls,
    required this.l,
    this.compact = false,
  });

  final List<String> urls;
  final L10n l;
  final bool compact;

  @override
  State<_ExpandableImageGrid> createState() => _ExpandableImageGridState();
}

class _ExpandableImageGridState extends State<_ExpandableImageGrid> {
  bool _expanded = false;

  static const int _collapsedCount = 2;

  @override
  Widget build(BuildContext context) {
    final urls = widget.urls;
    if (urls.isEmpty) {
      return const SizedBox.shrink();
    }
    final showToggle = urls.length > _collapsedCount;
    final visible = (!showToggle || _expanded) ? urls : urls.take(_collapsedCount).toList();

    final imageWidgets = visible.map<Widget>((url) {
      if (widget.compact) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: SizedBox(
            width: 88,
            height: 88,
            child: CachedNetworkImage(
              httpHeaders: getImageHeaders(),
              imageUrl: url,
              fit: BoxFit.cover,
              placeholder: (c, u) => const ColoredBox(
                color: Color(0xFFEEEEEE),
                child: Center(
                  child: SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
              fadeOutDuration: Duration.zero,
              fadeInDuration: Duration.zero,
            ),
          ),
        );
      }
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: AspectRatio(
            aspectRatio: 4 / 3,
            child: CachedNetworkImage(
              httpHeaders: getImageHeaders(),
              imageUrl: url,
              fit: BoxFit.cover,
              placeholder: (c, u) => const Center(child: CircularProgressIndicator()),
              fadeOutDuration: Duration.zero,
              fadeInDuration: Duration.zero,
            ),
          ),
        ),
      );
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.compact)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: imageWidgets,
          )
        else
          ...imageWidgets,
        if (showToggle)
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: () => setState(() => _expanded = !_expanded),
              icon: Icon(_expanded ? Icons.expand_less : Icons.expand_more, size: 20),
              label: Text(_expanded ? widget.l.juryCollapse : widget.l.juryExpand),
              style: TextButton.styleFrom(
                foregroundColor: AppColor.primary,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                minimumSize: Size.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
          ),
      ],
    );
  }
}
