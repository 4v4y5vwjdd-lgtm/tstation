import 'dart:async';

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:screen_protector/screen_protector.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/dialog.dart';
import '../../utils/jury_date_format.dart';
import '../../utils/misc.dart';
import '../../utils/toast.dart';
import '../../widgets/keyboard_aware_form_scaffold.dart';
import '../../widgets/expandable_plain_text.dart';
import '../../widgets/composes/doer_completion_info_box.dart';
import '../../widgets/composes/zoomable_preview_image.dart';
import 'jury_dispute_api.dart';

class JuryJurorCaseScreen extends StatefulWidget {
  const JuryJurorCaseScreen({
    super.key,
    required this.caseId,
    this.kind = 'mystery',
    this.initialCase,
  });

  final int caseId;

  /// `mystery` → `/api/jury/mystery/*`，`deal` → `/api/jury/deal/*`
  final String kind;

  /// 跳轉前已拉取的 case，避免進頁後全屏 loading。
  final Map<String, dynamic>? initialCase;

  @override
  State<JuryJurorCaseScreen> createState() => _JuryJurorCaseScreenState();
}

class _JuryJurorCaseScreenState extends State<JuryJurorCaseScreen> {
  Map<String, dynamic>? _case;
  bool _loading = true;
  bool _submittingVote = false;
  String? _voteChoice;
  final TextEditingController _voteReasonController = TextEditingController();
  Timer? _deadlineTicker;

  static const Color _pageBg = Color(0xFFF0F2F5);
  static const Color _buyerAccent = Color(0xFFE53935);
  static const Color _sellerAccent = Color(0xFF1565C0);
  static const Color _buyerTint = Color(0xFFFFEBEE);
  static const Color _sellerTint = Color(0xFFE3F2FD);
  static const int _reasonMin = 20;
  static const int _reasonMax = 100;
  static const double _listContentBottomGap = 28;

  ({Color accent, Color background}) _partyColors(String role) {
    switch (role) {
      case 'dealer':
        return (accent: _buyerAccent, background: _buyerTint);
      case 'applicant':
        return (accent: _sellerAccent, background: _sellerTint);
      default:
        return (accent: AppColor.paragraph, background: _pageBg);
    }
  }

  Widget _roleBadge(String text, Color background) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 14,
          fontWeight: FontWeight.w600,
          height: 1.2,
        ),
      ),
    );
  }

  Widget _voteRadioTitle(String fullLabel, String roleWord, Color badgeBackground) {
    final idx = fullLabel.indexOf(roleWord);
    if (idx < 0) {
      return Text(fullLabel, style: TextStyle(fontSize: 15, color: AppColor.title));
    }
    return Text.rich(
      TextSpan(
        style: TextStyle(fontSize: 15, color: AppColor.title),
        children: [
          TextSpan(text: fullLabel.substring(0, idx)),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: _roleBadge(roleWord, badgeBackground),
            ),
          ),
          TextSpan(text: fullLabel.substring(idx + roleWord.length)),
        ],
      ),
    );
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

  @override
  void initState() {
    super.initState();
    _voteReasonController.addListener(_onReasonChanged);
    _deadlineTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted && _shouldShowVoteCountdown) {
        setState(() {});
      }
    });
    _setJuryScreenshotProtection(true);
    _case = widget.initialCase;
    _loading = _case == null;
    if (_case != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load(silent: true));
    } else {
      _load();
    }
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

  int? _jurorCvExpectedAmount() {
    final c = _case;
    if (c == null) {
      return null;
    }
    final v = c['juror_cv_expected_amount'] ?? c['juror_cv_reward_amount'];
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

  int? _jurorCvRewardAmount() {
    final c = _case;
    if (c == null) {
      return null;
    }
    final v = c['juror_cv_reward_amount'];
    if (v == null) {
      return null;
    }
    if (v is int) {
      return v;
    }
    if (v is num) {
      return v.toInt();
    }
    return int.tryParse(v.toString());
  }

  Future<void> _setJuryScreenshotProtection(bool on) async {
    if (kIsWeb) {
      return;
    }
    try {
      if (on) {
        await ScreenProtector.preventScreenshotOn();
      } else {
        await ScreenProtector.preventScreenshotOff();
      }
    } catch (_) {
      // 插件或模擬器不支援時略過
    }
  }

  @override
  void dispose() {
    _deadlineTicker?.cancel();
    _voteReasonController.removeListener(_onReasonChanged);
    _voteReasonController.dispose();
    unawaited(_setJuryScreenshotProtection(false));
    super.dispose();
  }

  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() => _loading = _case == null);
    }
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
    if (_jurorHasVoted) {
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
    return !_submittingVote &&
        _voteChoice != null &&
        r.length >= _reasonMin &&
        r.length <= _reasonMax;
  }

  bool get _jurorHasVoted => _jsonTruthy(_case?['has_voted']);

  /// 已提交投票、案件尚未結案：不展示任務／憑證／時間軸等材料。
  bool get _awaitingResultsAfterVote =>
      _case != null && _case!['status'] == 'voting' && _jurorHasVoted;

  /// 招募中、待投票（含逾時未投）仍可看卷宗；已投票等待裁決或已結案僅保留案件編號與後續裁定／等待卡。
  bool get _shouldShowCaseEvidenceBundles =>
      _case != null && !_awaitingResultsAfterVote && _case!['status'] != 'closed';

  Future<void> _onSubmitVotePressed(L10n l) async {
    closeKeyboard();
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
    final confirmed = await showMaterialConfirmDialog(
      context,
      title: l.juryVoteConfirmTitle,
      message: l.juryVoteConfirmBody(partyLabel),
      confirmLabel: l.juryVoteConfirmButton,
    );
    if (confirmed != true || !mounted) {
      return;
    }
    setState(() => _submittingVote = true);
    context.loaderOverlay.show();
    try {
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
        final m = Map<String, dynamic>.from(updated);
        m['has_voted'] = true;
        setState(() => _case = m);
      } else {
        await _load();
      }
    } finally {
      if (mounted) {
        context.loaderOverlay.hide();
        setState(() => _submittingVote = false);
      }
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

  BoxDecoration _cardDecoration({bool showShadow = true}) {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: AppColor.paragraph.withOpacity(0.1)),
      boxShadow: showShadow
          ? [
        BoxShadow(
          color: Colors.black.withOpacity(0.04),
          blurRadius: 8,
          offset: const Offset(0, 2),
        ),
      ]
          : null,
    );
  }

  Widget _sectionHeading(L10n l, {required String title}) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        color: AppColor.title,
        height: 1.3,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = _l10n(context);
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final listBottomPadding = _listContentBottomGap + keyboardInset;
    return Scaffold(
      resizeToAvoidBottomInset: false,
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
      body: SafeArea(
        top: false,
        child: KeyboardAwareFormBinder(
          child: ScrollConfiguration(
            behavior: DisableScrollGlow(),
            child: SelectionContainer.disabled(
              child: RefreshIndicator(
                onRefresh: _load,
                child: _loading
                    ? ListView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, _listContentBottomGap),
                  children: const [
                    SizedBox(height: 120),
                    Center(child: CircularProgressIndicator()),
                  ],
                )
                    : ListView(
                  keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: EdgeInsets.fromLTRB(16, 16, 16, listBottomPadding),
                  children: [
                    if (_case == null)
                      Text(l.noResult, style: TextStyle(color: AppColor.paragraph))
                    else ...[
                      _buildCaseNoCard(l),
                      const SizedBox(height: 12),
                      if (_awaitingResultsAfterVote) ...[
                        _buildWaitingVoteResultCard(l),
                      ],
                      if (_shouldShowCaseEvidenceBundles) ...[
                        _buildTaskSection(context, l),
                        const SizedBox(height: 12),
                        _buildCompletionCard(context, l),
                        const SizedBox(height: 12),
                        _buildTimelineCard(context, l),
                        if (_shouldShowVoteCountdown) ...[
                          const SizedBox(height: 12),
                          _buildVoteCountdownBanner(l),
                        ],
                      ],
                      if (_case!['status'] == 'closed' && _case!['result'] != null) ...[
                        const SizedBox(height: 12),
                        _buildVerdictCard(l),
                      ],
                      if (_case!['status'] == 'voting' && !_jurorHasVoted && !_isPastVoteDeadline) ...[
                        const SizedBox(height: 16),
                        _buildVoteCard(l),
                      ],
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
    final points = _jurorCvExpectedAmount();
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.juryInviteCaseNo(raw),
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColor.title,
              height: 1.35,
            ),
          ),
          if (points != null && points > 0) ...[
            const SizedBox(height: 10),
            Text(
              l.juryJurorCaseIntro(points),
              style: TextStyle(
                fontSize: 14,
                color: AppColor.paragraph,
                height: 1.45,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildWaitingVoteResultCard(L10n l) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Icon(
            Icons.hourglass_empty_rounded,
            size: 44,
            color: AppColor.primary.withOpacity(0.9),
          ),
          const SizedBox(height: 16),
          Text(
            l.juryVoted,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
              color: AppColor.primary,
              height: 1.35,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            l.juryWaitingVoteResult,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: AppColor.title,
              height: 1.4,
            ),
          ),
        ],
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
    final showOrderTitle = widget.kind == 'deal';
    final bodyStyle = TextStyle(
      color: AppColor.paragraph,
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.45,
    );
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
          _sectionHeading(l, title: l.dealDetail),
          if (showOrderTitle) ...[
            const SizedBox(height: 14),
            Text(l.juryPartyCaseTaskTitleCaption, style: captionStyle),
            const SizedBox(height: 6),
            Text(
              title.isEmpty ? '—' : title,
              style: bodyStyle,
            ),
          ],
          if (showOrderTitle && listing.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(l.orderContent, style: captionStyle),
            const SizedBox(height: 6),
            ExpandablePlainText(text: listing, style: bodyStyle, l: l),
          ],
          if (ac.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(l.juryPartyCaseApplicationContentCaption, style: captionStyle),
            const SizedBox(height: 6),
            ExpandablePlainText(text: ac, style: bodyStyle, l: l),
          ],
          if (ar.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(l.juryPartyCaseApplicationRequireCaption, style: captionStyle),
            const SizedBox(height: 6),
            ExpandablePlainText(text: ar, style: bodyStyle, l: l),
          ],
        ],
      ),
    );
  }

  ({DateTime? finishTime, String? remarks, List<String> evidentUrls}) _parseCompletionEvidence(
      Map<String, dynamic>? caseMap,
      ) {
    final ce = caseMap?['completion_evidence'];
    if (ce is! Map) {
      return (finishTime: null, remarks: null, evidentUrls: const []);
    }
    final remarksRaw = ce['remarks']?.toString().trim() ?? '';
    final remarks = remarksRaw.isEmpty ? null : remarksRaw;
    DateTime? finishTime;
    final completedAt = ce['completed_at']?.toString();
    if (completedAt != null && completedAt.isNotEmpty) {
      finishTime = DateTime.tryParse(completedAt);
    }
    final evidentUrls = <String>[];
    final imgs = ce['images'];
    if (imgs is List) {
      for (final row in imgs) {
        if (row is Map && row['url'] != null) {
          final u = row['url'].toString();
          if (u.isNotEmpty) {
            evidentUrls.add(u);
          }
        }
      }
    }
    return (finishTime: finishTime, remarks: remarks, evidentUrls: evidentUrls);
  }

  Widget _buildCompletionCard(BuildContext context, L10n l) {
    final style = TextStyle(color: AppColor.paragraph, fontSize: 14, height: 1.45);
    final completion = _parseCompletionEvidence(_case);
    final hasContent = completion.finishTime != null ||
        (completion.remarks != null && completion.remarks!.trim().isNotEmpty) ||
        completion.evidentUrls.isNotEmpty;
    if (!hasContent) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: _cardDecoration(showShadow: false),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeading(l, title: l.jurySectionCompletionHeading),
            const SizedBox(height: 14),
            Text(l.juryEvidenceNoCompletionExtras, style: style),
          ],
        ),
      );
    }
    return DoerCompletionInfoBox(
      title: l.jurySectionCompletionHeading,
      finishTime: completion.finishTime,
      remarks: completion.remarks,
      evidentUrls: completion.evidentUrls,
      borderRadius: 12,
      showShadow: false,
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
          _sectionHeading(l, title: l.jurySectionTimelineHeading),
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
    final cvReward = _jurorCvRewardAmount();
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
          if (cvReward != null && cvReward > 0) ...[
            const SizedBox(height: 12),
            Text(
              l.juryCvRewardCongrats(cvReward),
              style: const TextStyle(
                color: Color(0xFF2E7D32),
                fontSize: 14,
                fontWeight: FontWeight.w600,
                height: 1.4,
              ),
            ),
          ],
          if (_jurorHasVoted && (cvReward == null || cvReward <= 0)) ...[
            const SizedBox(height: 12),
            Text(
              l.juryCvRewardVoteMismatch,
              style: TextStyle(
                color: AppColor.paragraph,
                fontSize: 14,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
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
          _sectionHeading(l, title: l.juryVoteSubmit),
          const SizedBox(height: 6),
          Text(
            l.juryVoteCvHint,
            style: TextStyle(
              fontSize: 13,
              height: 1.4,
              color: AppColor.secondary,
            ),
          ),
          const SizedBox(height: 8),
          RadioListTile<String>(
            contentPadding: EdgeInsets.zero,
            title: _voteRadioTitle(l.juryVoteDealer, l.juryRoleDealerShort, _sellerAccent),
            value: 'dealer',
            groupValue: _voteChoice,
            activeColor: AppColor.primary,
            onChanged: (v) => setState(() => _voteChoice = v),
          ),
          RadioListTile<String>(
            contentPadding: EdgeInsets.zero,
            title: _voteRadioTitle(l.juryVoteApplicant, l.juryRoleApplicantShort, _buyerAccent),
            value: 'applicant',
            groupValue: _voteChoice,
            activeColor: AppColor.primary,
            onChanged: (v) => setState(() => _voteChoice = v),
          ),
          const SizedBox(height: 8),
          Text(l.juryVoteReasonLabel, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppColor.title)),
          const SizedBox(height: 6),
          KeyboardAwareFormField(
            builder: (focusNode) => TextField(
              focusNode: focusNode,
              controller: _voteReasonController,
              maxLines: 4,
              maxLength: _reasonMax,
              keyboardType: TextInputType.multiline,
              textInputAction: TextInputAction.done,
              onEditingComplete: closeKeyboard,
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
              child: _submittingVote
                  ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : Text(l.submit),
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
      final partyColors = _partyColors(role);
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
            color: partyColors.background,
            borderRadius: BorderRadius.circular(8),
            border: Border(
              left: BorderSide(color: partyColors.accent, width: 3),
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
                ExpandablePlainText(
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
        return ZoomablePreviewImage(
          imageUrl: url,
          height: 88,
          width: 88,
          borderRadius: 6,
          needZoom: false,
        );
      }
      return Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: ZoomablePreviewImage(
          imageUrl: url,
          height: 200,
          width: double.infinity,
          borderRadius: 8,
          needZoom: false,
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
