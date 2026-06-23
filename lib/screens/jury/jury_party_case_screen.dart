import 'package:flutter/material.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:get_it/get_it.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/jury_date_format.dart';
import '../../utils/misc.dart';
import '../../widgets/expandable_plain_text.dart';
import '../../widgets/composes/doer_completion_info_box.dart';
import '../../widgets/composes/zoomable_preview_image.dart';
import 'jury_dispute_api.dart';
/// 當事人查看陪審進度：謎團訂單或開團訂單。
class JuryPartyCaseScreen extends StatefulWidget {
  const JuryPartyCaseScreen.mystery({
    super.key,
    required this.mysteryOrderId,
    this.initialCase,
    this.initialPartyRequest,
  })  : kind = 'mystery',
        dealId = null;

  const JuryPartyCaseScreen.deal({
    super.key,
    required this.dealId,
    this.initialCase,
    this.initialPartyRequest,
  })  : kind = 'deal',
        mysteryOrderId = null;

  final int? mysteryOrderId;
  final int? dealId;
  final String kind;
  /// 路由階段已拉取的 case，避免進頁後重複 GET。
  final Map<String, dynamic>? initialCase;
  /// 路由階段已拉取的 party_request（待對方確認時）。
  final Map<String, dynamic>? initialPartyRequest;

  @override
  State<JuryPartyCaseScreen> createState() => _JuryPartyCaseScreenState();
}

class _JuryPartyCaseScreenState extends State<JuryPartyCaseScreen> {
  Map<String, dynamic>? _case;
  Map<String, dynamic>? _partyRequest;
  bool _loading = true;
  int? _negotiationDeadlineMs;

  @override
  void initState() {
    super.initState();
    _case = widget.initialCase;
    _partyRequest = widget.initialPartyRequest;
    _syncNegotiationDeadline();
    _loading = _case == null && _partyRequest == null;
    if (_loading) {
      _load();
    }
  }

  /// [silent] 為 true 時不蓋全頁 loading，用於已有路由快照後的後台刷新。
  Future<void> _load({bool silent = false}) async {
    if (!silent) {
      setState(() => _loading = _case == null && _partyRequest == null);
    }
    Map<String, dynamic>? c;
    Map<String, dynamic>? pr;
    if (widget.kind == 'deal') {
      final results = await Future.wait<dynamic>([
        JuryDisputeApi.getCaseByDeal(widget.dealId!, showErrorToast: !silent),
        JuryDisputeApi.getPartyRequestByDeal(widget.dealId!, showErrorToast: false),
      ]);
      c = results[0] as Map<String, dynamic>?;
      pr = c == null ? results[1] as Map<String, dynamic>? : null;
    } else {
      final results = await Future.wait<dynamic>([
        JuryDisputeApi.getCaseByOrder(widget.mysteryOrderId!, showErrorToast: !silent),
        JuryDisputeApi.getPartyRequestByOrder(widget.mysteryOrderId!, showErrorToast: false),
      ]);
      c = results[0] as Map<String, dynamic>?;
      pr = c == null ? results[1] as Map<String, dynamic>? : null;
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _case = c;
      _partyRequest = pr;
      _loading = false;
      _syncNegotiationDeadline();
    });
  }

  int _partyConsentMinutes() {
    return int.tryParse(Global.settings['not_complete_time']?.toString() ?? '') ?? 720;
  }

  DateTime? _parsePartyRequestCreatedAt(Map<String, dynamic> map) {
    final v = map['created_at'];
    if (v is! String || v.isEmpty) {
      return null;
    }
    try {
      return toUtc(v);
    } catch (_) {
      try {
        return DateTime.parse(v);
      } catch (_) {
        return null;
      }
    }
  }

  int? _partyConsentDeadlineMsFromCreatedAt(DateTime partyRequestCreatedAt) {
    final m = _partyConsentMinutes();
    if (m <= 0) {
      return null;
    }
    return partyRequestCreatedAt.millisecondsSinceEpoch + m * 60 * 1000;
  }

  void _syncNegotiationDeadline() {
    final pr = _partyRequest;
    if (pr == null || !JuryDisputeApi.isPartyRequestMapPending(pr)) {
      _negotiationDeadlineMs = null;
      return;
    }
    final created = _parsePartyRequestCreatedAt(pr);
    _negotiationDeadlineMs =
    created != null ? _partyConsentDeadlineMsFromCreatedAt(created) : null;
  }

  Widget _buildPartyConsentCountdown(L10n l) {
    final end = _negotiationDeadlineMs;
    if (end == null) {
      return const SizedBox.shrink();
    }
    if (DateTime.now().millisecondsSinceEpoch >= end) {
      return Text(
        l.juryPartyConsentTimeoutSettled,
        style: TextStyle(
          fontSize: 15,
          height: 1.4,
          fontWeight: FontWeight.w600,
          color: AppColor.error,
        ),
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Text(
          l.juryPartyConsentTimeRemaining,
          style: TextStyle(fontSize: 14, height: 1.4, color: AppColor.paragraph),
        ),
        const SizedBox(width: 4),
        Flexible(
          child: CountdownTimer(
            endTime: end,
            onEnd: () {
              if (mounted) {
                _load(silent: true);
                setState(() {});
              }
            },
            widgetBuilder: (context, time) {
              final ms = end - DateTime.now().millisecondsSinceEpoch;
              return Text(
                durationFormat(
                  Duration(milliseconds: ms < 0 ? 0 : ms),
                  TimeFormat.units,
                ),
                style: TextStyle(
                  color: AppColor.title,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  String _statusLabel(BuildContext context, String? s) {
    final l = L10n.of(context)!;
    switch (s) {
      case 'recruiting':
        return l.juryStatusRecruiting;
      case 'voting':
        return l.juryStatusVoting;
      case 'closed':
        return l.juryStatusClosed;
      default:
        return s ?? '';
    }
  }

  Color _statusAccent(String? s) {
    switch (s) {
      case 'recruiting':
        return const Color(0xFF1565C0);
      case 'voting':
        return AppColor.primary;
      case 'closed':
        return const Color(0xFF2E7D32);
      default:
        return AppColor.paragraph;
    }
  }

  String? _resultLabel(BuildContext context, String? r) {
    final l = L10n.of(context)!;
    switch (r) {
      case 'dealer':
        return l.juryResultDealerWins;
      case 'applicant':
        return l.juryResultApplicantWins;
      default:
        return null;
    }
  }

  int _asInt(dynamic v) {
    if (v is int) {
      return v;
    }
    if (v is num) {
      return v.toInt();
    }
    return int.tryParse('$v') ?? 0;
  }

  static const Color _partyTimelineEntryBg = Color(0xFFF0F2F5);

  List<dynamic> _dedupePartyTimeline(List<dynamic> raw) {
    if (raw.isEmpty) {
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

  String _partyTimelineRoleLabel(L10n l, String role) {
    switch (role) {
      case 'dealer':
        return l.juryRoleDealerShort;
      case 'applicant':
        return l.juryRoleApplicantShort;
      default:
        return l.juryRolePartyShort;
    }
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

  Widget _buildPartyDisputeTimeline(L10n l, List<dynamic> rawList) {
    final list = _dedupePartyTimeline(rawList);
    if (list.isEmpty) {
      return Text(
        l.juryEvidenceNoTimeline,
        style: TextStyle(color: AppColor.paragraph, fontSize: 14),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: list.map<Widget>((e) {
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
              color: _partyTimelineEntryBg,
              borderRadius: BorderRadius.circular(8),
              border: Border(
                left: BorderSide(color: AppColor.primary.withOpacity(0.75), width: 3),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l.juryEvidenceTimelineLine(_partyTimelineRoleLabel(l, role), formatJuryDateTimeForDisplay(at)),
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColor.title,
                  ),
                ),
                const SizedBox(height: 6),
                if (text.isNotEmpty)
                  ExpandablePlainText(
                    key: ValueKey('party_tl_${role}_${at}_${text.hashCode}'),
                    text: text,
                    style: TextStyle(color: AppColor.paragraph, fontSize: 14, height: 1.4),
                    l: l,
                  ),
                if (timelineUrls.isNotEmpty) ...[
                  if (text.isNotEmpty) const SizedBox(height: 8),
                  _PartyTimelineImageGrid(urls: timelineUrls, l: l),
                ],
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _metricCard({
    required String caption,
    required int current,
    required int target,
    required String detailLine,
  }) {    final t = target <= 0 ? 1 : target;
  final p = (current / t).clamp(0.0, 1.0);
  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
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
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                caption,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppColor.title,
                ),
              ),
            ),              Text(
              '$current / $target',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: AppColor.paragraph,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        ClipRRect(
          borderRadius: BorderRadius.circular(5),
          child: LinearProgressIndicator(
            value: p,
            minHeight: 8,
            backgroundColor: AppColor.paragraph.withOpacity(0.1),
            valueColor: AlwaysStoppedAnimation<Color>(AppColor.primary.withOpacity(0.85)),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          detailLine,
          style: TextStyle(
            color: AppColor.paragraph,
            fontSize: 12,
            height: 1.4,
          ),
        ),
      ],
    ),
  );
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context)!;
    final partyTitle =
    _case == null ? '' : (_case!['deal_title']?.toString().trim() ?? '');
    final caseNoRaw = _case == null ? null : _case!['case_no']?.toString().trim();
    final status = _case?['status'] as String?;
    final partyConsentPending =
        _partyRequest != null && JuryDisputeApi.isPartyRequestMapPending(_partyRequest);
    final partyConsentIsRequester = partyConsentPending &&
        JuryDisputeApi.isPartyConsentRequestedByUser(_partyRequest!, GetIt.instance.get<User>().id);

    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          l.juryPartyCaseAppBarTitle,
          style: const TextStyle(fontSize: 18, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: ScrollConfiguration(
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
              padding: const EdgeInsets.fromLTRB(
                16,
                16,
                16,
                28,
              ),
              children: [
                if (_case != null) ...[
                  Text(
                    l.juryInviteCaseNo(
                      (caseNoRaw != null && caseNoRaw.isNotEmpty) ? caseNoRaw : '—',
                    ),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColor.title,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: _statusAccent(status).withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _statusAccent(status).withOpacity(0.25),
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _statusLabel(context, status),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: _statusAccent(status),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColor.paragraph.withOpacity(0.1)),
                    ),
                    child: Text(
                      l.juryPartyCaseIntro,
                      style: TextStyle(
                        color: AppColor.paragraph,
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                  ),
                  if (_case!['status'] == 'recruiting' || _case!['status'] == 'voting') ...[
                    const SizedBox(height: 14),
                    _metricCard(
                      caption: l.juryPartyCaseMetricJurorsCaption,
                      current: _asInt(_case!['accepted_jurors']),
                      target: _asInt(_case!['target_jurors']),
                      detailLine: l.juryPartyProgressRecruiting(
                        _asInt(_case!['accepted_jurors']),
                        _asInt(_case!['target_jurors']),
                        _asInt(_case!['pending_invites']),
                      ),
                    ),
                  ],
                  if (_case!['status'] == 'voting') ...[
                    const SizedBox(height: 12),
                    _metricCard(
                      caption: l.juryPartyCaseMetricVotesCaption,
                      current: _asInt(_case!['votes_cast']),
                      target: _asInt(_case!['target_votes']),
                      detailLine: l.juryPartyProgressVoting(
                        _asInt(_case!['votes_cast']),
                        _asInt(_case!['target_votes']),
                      ),
                    ),
                  ],
                  if (_case!['status'] == 'closed') ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColor.paragraph.withOpacity(0.1)),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _resultLabel(context, _case!['result'] as String?) ?? '',
                            style: TextStyle(
                              color: AppColor.primary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          if (_case!['votes_dealer'] != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              '${_case!['votes_dealer']} / ${_case!['votes_applicant']}',
                              style: TextStyle(color: AppColor.paragraph, fontSize: 13),
                            ),
                          ],
                          if (_case!['completed_at'] != null) ...[
                            const SizedBox(height: 8),
                            Text(
                              l.juryCaseCompletedAt(
                                formatJuryDateTimeForDisplay(_case!['completed_at'].toString()),
                              ),
                              style: TextStyle(color: AppColor.paragraph, fontSize: 13),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                  Builder(
                    builder: (context) {
                      final ctxMap = _case!['context'];
                      if (ctxMap is! Map) {
                        return const SizedBox.shrink();
                      }
                      final ac = ctxMap['application_content']?.toString().trim() ?? '';
                      final ar = ctxMap['application_require']?.toString().trim() ?? '';
                      final listing = (ctxMap['listing_details']?.toString() ?? '').trim();
                      final titleForCard = partyTitle;
                      final showOrderTitle = widget.kind == 'deal';
                      final reasonRaw = ctxMap['not_complete_reason_labels'];
                      final reasonLabels = <String>[];
                      if (reasonRaw is List) {
                        for (final e in reasonRaw) {
                          if (e == null) {
                            continue;
                          }
                          final s = e.toString().trim();
                          if (s.isNotEmpty) {
                            reasonLabels.add(s);
                          }
                        }
                      }
                      final commentRaw = ctxMap['not_complete_comment']?.toString().trim() ?? '';
                      final timelineRaw = ctxMap['dispute_timeline'];
                      final timelineList = timelineRaw is List ? timelineRaw : const <dynamic>[];
                      final useTimeline = _dedupePartyTimeline(timelineList).isNotEmpty;
                      final completion = _parseCompletionEvidence(_case);
                      final hasCompletion = completion.finishTime != null ||
                          (completion.remarks != null && completion.remarks!.isNotEmpty) ||
                          completion.evidentUrls.isNotEmpty;
                      final hasOrderDetail = (showOrderTitle && titleForCard.isNotEmpty) ||
                          listing.isNotEmpty ||
                          ac.isNotEmpty ||
                          ar.isNotEmpty;
                      final hasDisputeContent = useTimeline ||
                          reasonLabels.isNotEmpty ||
                          commentRaw.isNotEmpty;
                      if (!hasCompletion && !hasOrderDetail && !hasDisputeContent) {
                        return const SizedBox.shrink();
                      }
                      final bodyStyle = TextStyle(
                        color: AppColor.paragraph,
                        fontSize: 14,
                        height: 1.45,
                      );
                      final captionStyle = TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppColor.title,
                      );
                      final sectionTitleStyle = TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColor.title,
                        height: 1.3,
                      );
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          const SizedBox(height: 14),
                          if (hasOrderDetail) ...[
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColor.paragraph.withOpacity(0.1)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(l.dealDetail, style: sectionTitleStyle),
                                  if (showOrderTitle && titleForCard.isNotEmpty) ...[
                                    const SizedBox(height: 14),
                                    Text(l.juryPartyCaseTaskTitleCaption, style: captionStyle),
                                    const SizedBox(height: 6),
                                    Text(titleForCard, style: bodyStyle),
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
                            ),
                          ],
                          if (hasCompletion) ...[
                            const SizedBox(height: 14),
                            DoerCompletionInfoBox(
                              title: l.jurySectionCompletionHeading,
                              finishTime: completion.finishTime,
                              remarks: completion.remarks,
                              evidentUrls: completion.evidentUrls,
                              borderRadius: 12,
                              showShadow: false,
                            ),
                          ],
                          if (hasDisputeContent)
                            Padding(
                              padding: const EdgeInsets.only(top: 14),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: AppColor.paragraph.withOpacity(0.1)),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    Text(
                                      l.juryPartyCaseDisputedItemsCaption,
                                      style: sectionTitleStyle,
                                    ),
                                    const SizedBox(height: 14),
                                    if (useTimeline) ...[
                                      _buildPartyDisputeTimeline(l, timelineList),
                                    ] else ...[
                                      Text('${l.proposedReasons}: ', style: captionStyle),
                                      const SizedBox(height: 6),
                                      if (reasonLabels.isEmpty)
                                        Text('—', style: bodyStyle)
                                      else
                                        Wrap(
                                          spacing: 6,
                                          runSpacing: 6,
                                          children: reasonLabels
                                              .map(
                                                (t) => Text(
                                              '#$t',
                                              style: bodyStyle,
                                            ),
                                          )
                                              .toList(),
                                        ),
                                      const SizedBox(height: 14),
                                      Text('${l.detailComment}: ', style: captionStyle),
                                      const SizedBox(height: 6),
                                      if (commentRaw.isEmpty)
                                        Text('—', style: bodyStyle)
                                      else
                                        ExpandablePlainText(
                                          text: commentRaw,
                                          style: bodyStyle,
                                          l: l,
                                          collapsedMaxLines: 2,
                                        ),
                                    ],
                                  ],
                                ),
                              ),
                            ),
                        ],
                      );
                    },
                  ),
                ] else if (partyConsentPending) ...[
                  Text(                  partyConsentIsRequester
                      ? l.juryPartyCasePendingCounterpartyTitle
                      : l.juryPartyCasePendingYourConsentTitle,
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColor.title,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    partyConsentIsRequester
                        ? l.juryPartyCasePendingCounterpartyBody
                        : l.juryPartyCasePendingYourConsentBody,
                    style: TextStyle(color: AppColor.paragraph, fontSize: 14, height: 1.45),
                  ),
                  if (_negotiationDeadlineMs != null) ...[
                    const SizedBox(height: 20),
                    _buildPartyConsentCountdown(l),
                  ],
                ] else ...[
                  Text(
                    l.juryPartyCaseEmptyProgressBody,
                    style: TextStyle(color: AppColor.paragraph, fontSize: 14),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _PartyTimelineImageGrid extends StatefulWidget {
  const _PartyTimelineImageGrid({required this.urls, required this.l});

  final List<String> urls;
  final L10n l;

  @override
  State<_PartyTimelineImageGrid> createState() => _PartyTimelineImageGridState();
}

class _PartyTimelineImageGridState extends State<_PartyTimelineImageGrid> {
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
      return ZoomablePreviewImage(
        imageUrl: url,
        height: 88,
        width: 88,
        borderRadius: 6,
        needZoom: false,
        protectScreenOnPreview: false,
      );
    }).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: imageWidgets,
        ),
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
