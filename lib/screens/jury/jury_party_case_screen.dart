import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../l10n/l10n.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/common.dart';
import '../../utils/jury_date_format.dart';
import '../../widgets/expandable_plain_text.dart';
import 'jury_dispute_api.dart';

/// 當事人查看陪審進度：謎團訂單或開團訂單。
class JuryPartyCaseScreen extends StatefulWidget {
  const JuryPartyCaseScreen.mystery({super.key, required this.mysteryOrderId})
      : kind = 'mystery',
        dealId = null;

  const JuryPartyCaseScreen.deal({super.key, required this.dealId})
      : kind = 'deal',
        mysteryOrderId = null;

  final int? mysteryOrderId;
  final int? dealId;
  final String kind;

  @override
  State<JuryPartyCaseScreen> createState() => _JuryPartyCaseScreenState();
}

class _JuryPartyCaseScreenState extends State<JuryPartyCaseScreen> {
  Map<String, dynamic>? _case;
  Map<String, dynamic>? _partyRequest;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    Map<String, dynamic>? c;
    Map<String, dynamic>? pr;
    if (widget.kind == 'deal') {
      c = await JuryDisputeApi.getCaseByDeal(widget.dealId!);
      if (c == null) {
        pr = await JuryDisputeApi.getPartyRequestByDeal(widget.dealId!, showErrorToast: false);
      }
    } else {
      c = await JuryDisputeApi.getCaseByOrder(widget.mysteryOrderId!);
      if (c == null) {
        pr = await JuryDisputeApi.getPartyRequestByOrder(widget.mysteryOrderId!, showErrorToast: false);
      }
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _case = c;
      _partyRequest = pr;
      _loading = false;
    });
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
    required IconData icon,
    required String caption,
    required int current,
    required int target,
    required String detailLine,
  }) {
    final t = target <= 0 ? 1 : target;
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
              Icon(icon, size: 22, color: AppColor.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  caption,
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                    color: AppColor.title,
                  ),
                ),
              ),
              Text(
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
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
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
                  child: Row(
                    children: [
                      Icon(
                        Icons.flag_outlined,
                        size: 20,
                        color: _statusAccent(status),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _statusLabel(context, status),
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: _statusAccent(status),
                          ),
                        ),
                      ),
                    ],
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
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 2),
                        child: Icon(
                          Icons.info_outline,
                          size: 20,
                          color: AppColor.primary.withOpacity(0.9),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          l.juryPartyCaseIntro,
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 14,
                            height: 1.45,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Builder(
                  builder: (context) {
                    final ctxMap = _case!['context'];
                    if (ctxMap is! Map) {
                      return const SizedBox.shrink();
                    }
                    final ac = ctxMap['application_content']?.toString().trim() ?? '';
                    final ar = ctxMap['application_require']?.toString().trim() ?? '';
                    final titleForCard = partyTitle;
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
                    if (titleForCard.isEmpty &&
                        !useTimeline &&
                        reasonLabels.isEmpty &&
                        commentRaw.isEmpty &&
                        ac.isEmpty &&
                        ar.isEmpty) {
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
                    return Padding(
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
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.balance_outlined,
                                  size: 22,
                                  color: AppColor.primary.withOpacity(0.95),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    l.juryPartyCaseDisputedItemsCaption,
                                    style: sectionTitleStyle,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Text(l.juryPartyCaseTaskTitleCaption, style: captionStyle),
                            const SizedBox(height: 6),
                            Text(
                              titleForCard.isEmpty ? '—' : titleForCard,
                              style: bodyStyle,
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
                            if (ac.isNotEmpty || ar.isNotEmpty) ...[
                              const SizedBox(height: 16),
                              Divider(height: 1, color: AppColor.paragraph.withOpacity(0.12)),
                              if (ac.isNotEmpty) ...[
                                const SizedBox(height: 14),
                                Text(l.juryPartyCaseApplicationContentCaption, style: captionStyle),
                                const SizedBox(height: 6),
                                Text(ac, style: bodyStyle),
                              ],
                              if (ar.isNotEmpty) ...[
                                const SizedBox(height: 14),
                                Text(l.juryPartyCaseApplicationRequireCaption, style: captionStyle),
                                const SizedBox(height: 6),
                                Text(ar, style: bodyStyle),
                              ],
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
                if (_case!['status'] == 'recruiting' || _case!['status'] == 'voting') ...[
                  const SizedBox(height: 14),
                  _metricCard(
                    icon: Icons.group_outlined,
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
                    icon: Icons.how_to_vote_outlined,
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
              ] else if (partyConsentPending) ...[
                Icon(Icons.hourglass_empty_outlined, size: 48, color: AppColor.primary.withOpacity(0.7)),
                const SizedBox(height: 16),
                Text(
                  partyConsentIsRequester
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
      return GestureDetector(
        onLongPress: () {},
        behavior: HitTestBehavior.opaque,
        child: ClipRRect(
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
        ),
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
