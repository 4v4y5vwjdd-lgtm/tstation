import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../styles/color.dart';
import '../../widgets/navigation.dart';

/// 主張已在 reason/comment；response 僅存雙方後續文字。至少 1 條表示對方已回過一則，可顯示申請陪審入口。
bool juryEscalationEligible({
  required bool agree,
  required bool csSupport,
  required List<dynamic>? responses,
}) {
  if (agree || csSupport) {
    return false;
  }
  return (responses?.length ?? 0) >= 1;
}

/// 與「提交沒有完成」分層：在協商頁「接受／拒絕」下方顯示陪審說明與入口。
class JuryEscalationSection extends StatelessWidget {
  static const double actionButtonWidth = 150;

  const JuryEscalationSection({
    super.key,
    required this.onRequestJury,
  });

  final Future<void> Function() onRequestJury;

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context)!;
    const horizontal = 20.0;
    const top = 20.0;
    const bottom = 40.0; // 底部為頂部一倍留白

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 20),
        Divider(height: 1, thickness: 1, color: AppColor.paragraph.withOpacity(0.15)),
        Padding(
          padding: const EdgeInsets.fromLTRB(horizontal, top, horizontal, bottom),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.juryEscalationSectionTitle,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: AppColor.title,
                ),
              ),
              const SizedBox(height: 8),
              _JuryEscalationHintWithFaqLink(),
              const SizedBox(height: 14),
              Center(
                child: SizedBox(
                  width: actionButtonWidth,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColor.primary,
                      side: BorderSide(color: AppColor.primary),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () async {
                      await onRequestJury();
                    },
                    child: Text(l.juryEscalationActionLabel),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// [juryEscalationSectionHint] 文末接上可點「陪審團說明>」，與 [JuryPartyConsentActionScreen] 同一跳轉。
class _JuryEscalationHintWithFaqLink extends StatefulWidget {
  @override
  State<_JuryEscalationHintWithFaqLink> createState() =>
      _JuryEscalationHintWithFaqLinkState();
}

class _JuryEscalationHintWithFaqLinkState extends State<_JuryEscalationHintWithFaqLink> {
  late final TapGestureRecognizer _juryFaqLinkTap = TapGestureRecognizer()
    ..onTap = _openJuryFaqInAppIntro;

  void _openJuryFaqInAppIntro() {
    Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => const DealAppLayout(
          index: 1,
          initialAppIntroTab: 'qa',
          initialAppIntroRevealJuryQa: true,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _juryFaqLinkTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context)!;
    return Text.rich(
      TextSpan(
        style: TextStyle(
          fontSize: 13,
          height: 1.4,
          color: AppColor.paragraph,
        ),
        children: [
          TextSpan(text: l.juryEscalationSectionHint),
          TextSpan(
            text: l.juryPartyConsentJuryFaqLink,
            style: TextStyle(
              color: AppColor.error,
              fontWeight: FontWeight.w600,
            ),
            recognizer: _juryFaqLinkTap,
          ),
        ],
      ),
    );
  }
}
