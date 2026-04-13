import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../styles/color.dart';
import 'jury_dispute_api.dart';
import 'jury_party_case_screen.dart';

/// 若後端存在陪審案則顯示入口（如已完成訂單），方便當事人回看進度與裁定。
class JuryPartyProgressEntry extends StatefulWidget {
  const JuryPartyProgressEntry.deal({super.key, required this.dealId})
      : mysteryOrderId = null;

  const JuryPartyProgressEntry.mystery({super.key, required this.mysteryOrderId})
      : dealId = null;

  final int? dealId;
  final int? mysteryOrderId;

  @override
  State<JuryPartyProgressEntry> createState() => _JuryPartyProgressEntryState();
}

class _JuryPartyProgressEntryState extends State<JuryPartyProgressEntry> {
  bool _hasCase = false;
  bool _checked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  Future<void> _check() async {
    final Map<String, dynamic>? c;
    if (widget.dealId != null) {
      c = await JuryDisputeApi.getCaseByDeal(widget.dealId!, showErrorToast: false);
    } else {
      c = await JuryDisputeApi.getCaseByOrder(widget.mysteryOrderId!, showErrorToast: false);
    }
    if (!mounted) {
      return;
    }
    setState(() {
      _hasCase = c != null;
      _checked = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (!_checked || !_hasCase) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: () {
            if (widget.dealId != null) {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => JuryPartyCaseScreen.deal(dealId: widget.dealId!),
                ),
              );
            } else {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      JuryPartyCaseScreen.mystery(mysteryOrderId: widget.mysteryOrderId!),
                ),
              );
            }
          },
          icon: const Icon(Icons.gavel, size: 20),
          label: Text(L10n.of(context)!.juryPartyOpenProgressButton),
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColor.primary,
            side: BorderSide(color: AppColor.primary),
          ),
        ),
      ),
    );
  }
}
