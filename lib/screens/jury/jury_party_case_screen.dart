import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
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
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final Map<String, dynamic>? c;
    if (widget.kind == 'deal') {
      c = await JuryDisputeApi.getCaseByDeal(widget.dealId!);
    } else {
      c = await JuryDisputeApi.getCaseByOrder(widget.mysteryOrderId!);
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _case = c;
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

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context)!;
    final partyTitle =
    _case == null ? '' : (_case!['deal_title']?.toString().trim() ?? '');

    return Scaffold(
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
            padding: const EdgeInsets.all(16),
            children: [
              if (_case == null)
                Text(
                  L10n.of(context)!.noResult,
                  style: TextStyle(color: AppColor.paragraph),
                )
              else ...[
                if (partyTitle.isNotEmpty) ...[
                  Text(
                    partyTitle,
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: AppColor.title,
                      height: 1.35,
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
                Text(
                  _statusLabel(context, _case!['status'] as String?),
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: AppColor.title,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  l.juryPartyCaseIntro,
                  style: TextStyle(color: AppColor.paragraph, fontSize: 14, height: 1.4),
                ),
                Builder(
                  builder: (context) {
                    final ctxMap = _case!['context'];
                    if (ctxMap is! Map) {
                      return const SizedBox.shrink();
                    }
                    final ac = ctxMap['application_content']?.toString().trim() ?? '';
                    final ar = ctxMap['application_require']?.toString().trim() ?? '';
                    if (ac.isEmpty && ar.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: 16),
                        if (ac.isNotEmpty)
                          Text(
                            ac,
                            style: TextStyle(color: AppColor.paragraph, fontSize: 14, height: 1.45),
                          ),
                        if (ar.isNotEmpty) ...[
                          if (ac.isNotEmpty) const SizedBox(height: 12),
                          Text(
                            ar,
                            style: TextStyle(color: AppColor.paragraph, fontSize: 14, height: 1.45),
                          ),
                        ],
                      ],
                    );
                  },
                ),
                if (_case!['status'] == 'recruiting') ...[
                  const SizedBox(height: 16),
                  Text(
                    l.juryPartyProgressRecruiting(
                      _asInt(_case!['accepted_jurors']),
                      _asInt(_case!['target_jurors']),
                      _asInt(_case!['pending_invites']),
                    ),
                    style: TextStyle(color: AppColor.paragraph, fontSize: 14, height: 1.4),
                  ),
                ],
                if (_case!['status'] == 'voting') ...[
                  const SizedBox(height: 16),
                  Text(
                    l.juryPartyProgressVoting(
                      _asInt(_case!['votes_cast']),
                      _asInt(_case!['target_votes']),
                    ),
                    style: TextStyle(color: AppColor.paragraph, fontSize: 14, height: 1.4),
                  ),
                ],
                if (_case!['status'] == 'closed') ...[
                  const SizedBox(height: 12),
                  Text(
                    _resultLabel(context, _case!['result'] as String?) ?? '',
                    style: TextStyle(color: AppColor.primary, fontSize: 15),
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
                        _case!['completed_at'].toString(),
                      ),
                      style: TextStyle(color: AppColor.paragraph, fontSize: 13),
                    ),
                  ],
                ],
              ],
            ],
          ),
        ),
      ),
    );
  }
}
