import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../l10n/l10n.dart';
import '../../models/order.dart';
import '../../models/system_notification.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/dialog.dart';
import '../../utils/toast.dart';
import '../../widgets/navigation.dart';
import '../order/apis/mystery_order_api.dart';
import 'jury_dispute_api.dart';
import 'jury_party_case_screen.dart';

/// 系統通知：`jury_party_consent`，由對方確認是否同意進入陪審。
class JuryPartyConsentActionScreen extends StatefulWidget {
  const JuryPartyConsentActionScreen({super.key, required this.systemNotification});

  final SystemNotification systemNotification;

  @override
  State<JuryPartyConsentActionScreen> createState() => _JuryPartyConsentActionScreenState();
}

class _JuryPartyConsentActionScreenState extends State<JuryPartyConsentActionScreen> {
  int? _partyRequestId;
  String _kind = 'deal';
  int? _dealId;
  int? _mysteryOrderId;
  bool _locked = false;
  String? _orderTitle;
  late final TapGestureRecognizer _juryFaqLinkTap;
  /// 拒絕陪審後是否走「未完成」後果（做單／發布方）；`false` 為買單／接單方「已完成＋付款」後果。
  bool? _declineIncompleteOutcome;

  @override
  void initState() {
    super.initState();
    _juryFaqLinkTap = TapGestureRecognizer()..onTap = _openJuryFaqInAppIntro;
    final ad = widget.systemNotification.actionData;
    if (ad != null) {
      final pr = ad['party_request_id'];
      if (pr is int) {
        _partyRequestId = pr;
      } else if (pr != null) {
        _partyRequestId = int.tryParse('$pr');
      }
      final k = ad['kind']?.toString();
      if (k != null && k.isNotEmpty) {
        _kind = k;
      }
      final d = ad['deal_id'];
      if (d is int) {
        _dealId = d;
      } else if (d != null) {
        _dealId = int.tryParse('$d');
      }
      final mo = ad['mystery_order_id'];
      if (mo is int) {
        _mysteryOrderId = mo;
      } else if (mo != null) {
        _mysteryOrderId = int.tryParse('$mo');
      }
      final ot = ad['order_title'] ?? ad['deal_title'];
      if (ot != null) {
        final s = '$ot'.trim();
        if (s.isNotEmpty) {
          _orderTitle = s;
        }
      }
      _parseDeclineIncompleteFromAction(ad);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _declineIncompleteOutcome == null) {
        _ensureDeclineIncompleteOutcome();
      }
    });
  }

  void _parseDeclineIncompleteFromAction(Map<String, dynamic> ad) {
    final v = ad['decline_incomplete_outcome'];
    if (v is bool) {
      _declineIncompleteOutcome = v;
    } else if (v is num) {
      _declineIncompleteOutcome = v != 0;
    } else if (v is String) {
      final s = v.trim().toLowerCase();
      if (s == '1' || s == 'true') {
        _declineIncompleteOutcome = true;
      } else if (s == '0' || s == 'false') {
        _declineIncompleteOutcome = false;
      }
    }
  }

  Future<void> _ensureDeclineIncompleteOutcome() async {
    if (!mounted || _declineIncompleteOutcome != null) {
      return;
    }
    final user = GetIt.instance.get<User>();
    final uid = user.id;
    if (uid == null) {
      return;
    }
    try {
      if (_kind == 'deal' && _dealId != null) {
        final d = await Order.getDealById(context: context, ids: _dealId!);
        if (!mounted) {
          return;
        }
        if (d is Order && d.finalApplicant != null) {
          setState(() {
            _declineIncompleteOutcome = uid == d.finalApplicant!.id;
          });
        }
      } else if (_kind != 'deal' && _mysteryOrderId != null) {
        final o = await MysteryOrderApi.getOrderById(orderId: _mysteryOrderId!);
        if (!mounted) {
          return;
        }
        setState(() {
          _declineIncompleteOutcome = o.owner != null && uid == o.owner!.id;
        });
      }
    } catch (_) {
      // 保持 null，後續按鈕會提示重試
    }
  }

  @override
  void dispose() {
    _juryFaqLinkTap.dispose();
    super.dispose();
  }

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

  Future<void> _onDeclinePressed() async {
    if (_partyRequestId == null || _locked || !mounted) {
      return;
    }
    if (_declineIncompleteOutcome == null) {
      await _ensureDeclineIncompleteOutcome();
    }
    if (!mounted) {
      return;
    }
    final outcome = _declineIncompleteOutcome;
    if (outcome == null) {
      AppToast.alert(L10n.of(context)!.errorRetry);
      return;
    }
    final l = L10n.of(context)!;
    final go = await showJuryPartyConsentDeclineConfirmDialog(
      context,
      title: l.juryPartyConsentDeclineDialogTitle,
      message: outcome ? l.juryPartyConsentDeclineMsgDoer : l.juryPartyConsentDeclineMsgBuyer,
    );
    if (!mounted || !go) {
      return;
    }
    showPaymentVerifyDialog(
      context: context,
      title: l.completeOrder,
      onVerified: (password) {
        _submitDecline(password);
      },
    );
  }

  Future<void> _submitDecline(String password) async {
    await _respond(false, password: password);
  }

  Future<void> _respond(bool accept, {String? password}) async {
    if (_partyRequestId == null || _locked || !mounted) {
      return;
    }
    setState(() => _locked = true);
    context.loaderOverlay.show();
    Map<String, dynamic>? data;
    try {
      if (_kind == 'deal') {
        data = await JuryDisputeApi.respondDealPartyConsent(
          _partyRequestId!,
          accept,
          password: password,
        );
      } else {
        data = await JuryDisputeApi.respondMysteryPartyConsent(
          _partyRequestId!,
          accept,
          password: password,
        );
      }
    } finally {
      if (mounted) {
        context.loaderOverlay.hide();
      }
    }
    if (!mounted) {
      return;
    }
    if (data == null) {
      setState(() => _locked = false);
      return;
    }
    await SystemNotification.read(id: widget.systemNotification.id);
    if (!mounted) {
      return;
    }
    if (accept) {
      final rawCase = data['case'];
      Map<String, dynamic>? caseMap;
      if (rawCase is Map<String, dynamic>) {
        caseMap = rawCase;
      } else if (rawCase is Map) {
        caseMap = Map<String, dynamic>.from(rawCase);
      }
      if (caseMap != null) {
        final dealId = _dealId ?? caseMap['deal_id'];
        final orderId = _mysteryOrderId ?? caseMap['mystery_order_id'];
        if (_kind == 'deal' && dealId is int) {
          await Navigator.of(context).pushReplacement<void, void>(
            MaterialPageRoute<void>(
              builder: (context) => JuryPartyCaseScreen.deal(dealId: dealId),
            ),
          );
          return;
        }
        if (_kind != 'deal' && orderId != null) {
          final oid = orderId is int ? orderId : int.tryParse('$orderId');
          if (oid != null && oid > 0) {
            await Navigator.of(context).pushReplacement<void, void>(
              MaterialPageRoute<void>(
                builder: (context) => JuryPartyCaseScreen.mystery(mysteryOrderId: oid),
              ),
            );
            return;
          }
        }
      }
      AppToast.info(L10n.of(context)!.juryPartyConsentAcceptedNavigateHint);
      Navigator.of(context).pop();
      return;
    }
    AppToast.info(L10n.of(context)!.juryPartyConsentDeclinedDone);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = L10n.of(context)!;
    final broken = _partyRequestId == null || _partyRequestId! < 1;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0,
        title: Text(l.juryPartyConsentActionTitle, style: const TextStyle(color: Colors.white, fontSize: 18)),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_orderTitle != null && _orderTitle!.isNotEmpty) ...[
                Text(
                  l.juryPartyConsentOrderTitleLabel,
                  style: TextStyle(fontSize: 12, height: 1.3, color: AppColor.paragraph),
                ),
                const SizedBox(height: 6),
                Text(
                  _orderTitle!,
                  maxLines: 4,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, height: 1.35, color: AppColor.title),
                ),
                const SizedBox(height: 16),
              ],
              Text(
                widget.systemNotification.title,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColor.title),
              ),
              const SizedBox(height: 12),
              Text.rich(
                TextSpan(
                  style: TextStyle(fontSize: 14, height: 1.45, color: AppColor.paragraph),
                  children: [
                    TextSpan(text: l.juryPartyConsentScreenBody),
                    TextSpan(
                      text: l.juryPartyConsentJuryFaqLink,
                      style: TextStyle(
                        color: AppColor.url,
                        fontWeight: FontWeight.w600,
                        decoration: TextDecoration.underline,
                        decorationColor: AppColor.url,
                      ),
                      recognizer: _juryFaqLinkTap,
                    ),
                  ],
                ),
              ),
              if (broken) ...[
                const SizedBox(height: 24),
                Text(l.juryPartyConsentBadNotice, style: TextStyle(color: AppColor.paragraph)),
              ],
              const Spacer(),
              if (!broken && !_locked) ...[
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColor.primary,
                          side: BorderSide(color: AppColor.primary),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: _onDeclinePressed,
                        child: Text(l.juryPartyConsentDecline),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColor.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () => _respond(true),
                        child: Text(l.juryPartyConsentAccept),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
