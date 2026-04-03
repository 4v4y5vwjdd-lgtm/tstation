import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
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

  @override
  void initState() {
    super.initState();
    _load();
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

  Future<void> _submitVote() async {
    final v = _voteChoice;
    if (v == null) {
      return;
    }
    final updated = await JuryDisputeApi.submitVote(widget.caseId, v, kind: widget.kind);
    if (!mounted) {
      return;
    }
    if (updated != null) {
      setState(() => _case = updated);
    } else {
      await _load();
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
                      Text(l.noResult, style: TextStyle(color: AppColor.paragraph))
                    else ...[
                      Text(
                        _case!['deal_title']?.toString() ?? '',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: AppColor.title,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        _case!['context']?['application_content']?.toString() ?? '',
                        style: TextStyle(color: AppColor.paragraph, fontSize: 14),
                      ),
                      if (_case!['context']?['application_require'] != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          _case!['context']['application_require'].toString(),
                          style: TextStyle(color: AppColor.paragraph, fontSize: 14),
                        ),
                      ],
                      if (_case!['status'] == 'voting' &&
                          (_case!['my_vote_deadline_at'] != null ||
                              _case!['vote_deadline_at'] != null)) ...[
                        const SizedBox(height: 12),
                        Text(
                          l.juryDeadline(
                            (_case!['my_vote_deadline_at'] ?? _case!['vote_deadline_at']).toString(),
                          ),
                          style: TextStyle(color: AppColor.paragraph, fontSize: 13),
                        ),
                      ],
                      if (_case!['status'] == 'closed' && _case!['result'] != null) ...[
                        const SizedBox(height: 16),
                        Text(
                          _case!['result'] == 'dealer'
                              ? l.juryResultDealerWins
                              : l.juryResultApplicantWins,
                          style: TextStyle(color: AppColor.primary, fontSize: 15),
                        ),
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
                      if (_case!['status'] == 'voting' && _case!['has_voted'] != true) ...[
                        const SizedBox(height: 24),
                        Text(
                          l.juryVoteSubmit,
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: AppColor.title,
                          ),
                        ),
                        const SizedBox(height: 8),
                        RadioListTile<String>(
                          title: Text(l.juryVoteDealer),
                          value: 'dealer',
                          groupValue: _voteChoice,
                          activeColor: AppColor.primary,
                          onChanged: (v) => setState(() => _voteChoice = v),
                        ),
                        RadioListTile<String>(
                          title: Text(l.juryVoteApplicant),
                          value: 'applicant',
                          groupValue: _voteChoice,
                          activeColor: AppColor.primary,
                          onChanged: (v) => setState(() => _voteChoice = v),
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColor.primary,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            onPressed: _voteChoice == null ? null : _submitVote,
                            child: Text(l.submit),
                          ),
                        ),
                      ],
                      if (_case!['has_voted'] == true && _case!['status'] == 'voting')
                        Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: Text(
                            l.confirmed,
                            style: TextStyle(color: AppColor.primary),
                          ),
                        ),
                      if (_case!['status'] == 'recruiting')
                        Padding(
                          padding: const EdgeInsets.only(top: 24),
                          child: Text(
                            l.juryStatusRecruiting,
                            style: TextStyle(color: AppColor.paragraph),
                          ),
                        ),
                    ],
                  ],
                ),
        ),
      ),
    );
  }
}
