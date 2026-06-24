import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../models/order.dart';
import '../../models/system_notification.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../main.dart';
import '../../utils/dialog.dart';
import '../../utils/misc.dart';
import '../../utils/toast.dart';
import '../../widgets/navigation.dart';
import '../order/apis/mystery_order_api.dart';
import 'jury_dispute_api.dart';
import 'jury_party_case_screen.dart';
import 'jury_supplement_submit_screen.dart';

/// 從爭議/未完成列表點入時攜帶的上下文（無 [SystemNotification]）。
class _JuryListConsentContext {
  _JuryListConsentContext({
    required this.kind,
    this.dealId,
    this.mysteryOrderId,
    required this.partyRequest,
    this.orderTitle,
    this.declineIncompleteOutcome,
  });

  final String kind;
  final int? dealId;
  final int? mysteryOrderId;
  final Map<String, dynamic> partyRequest;
  final String? orderTitle;
  final bool? declineIncompleteOutcome;
}

/// 系統通知：`jury_party_consent`，由對方確認是否同意進入陪審。
class JuryPartyConsentActionScreen extends StatefulWidget {
  JuryPartyConsentActionScreen._({
    Key? key,
    this.systemNotification,
    _JuryListConsentContext? listContext,
  })  : assert((systemNotification != null) != (listContext != null)),
        _list = listContext,
        super(key: key);

  /// 從 [SystemNotification] 打開（與既有通知入口一致）
  JuryPartyConsentActionScreen({Key? key, required SystemNotification systemNotification})
      : this._(key: key, systemNotification: systemNotification, listContext: null);

  /// 從未完成／爭議列表等進入：被邀方待確認、無關聯系統通知時
  JuryPartyConsentActionScreen.juryListDealEntry({
    Key? key,
    required int dealId,
    required Map<String, dynamic> partyRequest,
    String? orderTitle,
    bool? declineIncompleteOutcome,
  }) : this._(
    key: key,
    systemNotification: null,
    listContext: _JuryListConsentContext(
      kind: 'deal',
      dealId: dealId,
      mysteryOrderId: null,
      partyRequest: partyRequest,
      orderTitle: orderTitle,
      declineIncompleteOutcome: declineIncompleteOutcome,
    ),
  );

  JuryPartyConsentActionScreen.juryListMysteryEntry({
    Key? key,
    required int mysteryOrderId,
    required Map<String, dynamic> partyRequest,
    String? orderTitle,
    bool? declineIncompleteOutcome,
  }) : this._(
    key: key,
    systemNotification: null,
    listContext: _JuryListConsentContext(
      kind: 'mystery',
      dealId: null,
      mysteryOrderId: mysteryOrderId,
      partyRequest: partyRequest,
      orderTitle: orderTitle,
      declineIncompleteOutcome: declineIncompleteOutcome,
    ),
  );

  final SystemNotification? systemNotification;
  final _JuryListConsentContext? _list;

  @override
  State<JuryPartyConsentActionScreen> createState() => _JuryPartyConsentActionScreenState();
}

class _JuryPartyConsentActionScreenState extends State<JuryPartyConsentActionScreen> {
  int? _partyRequestId;
  String _kind = 'deal';
  int? _dealId;
  int? _mysteryOrderId;
  bool _locked = false;
  /// 後端已無 pending 陪審確認（例如已接受／不接受後再從通知進入）
  bool _alreadyResolvedOnServer = false;
  String? _orderNo;
  String? _orderContent;
  late final TapGestureRecognizer _juryFaqLinkTap;
  /// 拒絕陪審後是否走「未完成」後果（做單／發布方）；`false` 為買單／接單方「已完成＋付款」後果。
  bool? _declineIncompleteOutcome;

  /// 陪審確認截止：`party_request.created_at` + `not_complete_time`（分鐘），與後端一致。
  int? _negotiationDeadlineMs;
  /// 通知入口：首屏拉取 party_request / 倒計時完成前顯示頁內 loading。
  bool _notificationBootstrapPending = false;
  bool _timeoutDeclineLatched = false;
  bool get _pastNegotiationDeadline {
    final e = _negotiationDeadlineMs;
    if (e == null) {
      return false;
    }
    return DateTime.now().millisecondsSinceEpoch >= e;
  }

  int _partyConsentMinutes() {
    return int.tryParse(Global.settings['not_complete_time']?.toString() ?? '') ?? 720;
  }

  int? _partyConsentDeadlineMsFromCreatedAt(DateTime partyRequestCreatedAt) {
    final m = _partyConsentMinutes();
    if (m <= 0) {
      return null;
    }
    return partyRequestCreatedAt.millisecondsSinceEpoch + m * 60 * 1000;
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

  @override
  void initState() {
    super.initState();
    _juryFaqLinkTap = TapGestureRecognizer()..onTap = _openJuryFaqInAppIntro;
    final n = widget.systemNotification;
    final le = widget._list;
    if (n != null) {
      _notificationBootstrapPending = true;
      final ad = n.actionData;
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
        if (_mysteryOrderId != null && (_dealId == null || _dealId! < 1)) {
          _kind = 'mystery';
        }
        _parseDeclineIncompleteFromAction(ad);
      }
    } else if (le != null) {
      _kind = le.kind;
      if (le.kind == 'deal') {
        _dealId = le.dealId;
      } else {
        _mysteryOrderId = le.mysteryOrderId;
      }
      final pr = le.partyRequest;
      final prid = pr['id'];
      if (prid is int) {
        _partyRequestId = prid;
      } else if (prid != null) {
        _partyRequestId = int.tryParse('$prid');
      }
      if (le.declineIncompleteOutcome != null) {
        _declineIncompleteOutcome = le.declineIncompleteOutcome;
      }
      _applyPartyRequestSnapshot(le.partyRequest, fromLocalSnapshot: true);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrapRemoteData());
  }

  Future<void> _bootstrapRemoteData() async {
    if (!mounted) {
      return;
    }
    try {
      await Future.wait<void>([
        _refreshPartyRequestFromServer(),
        _loadOrderSummary(),
        if (_declineIncompleteOutcome == null) _ensureDeclineIncompleteOutcome(),
      ]);
    } catch (_) {
      // 保持已有本地快照展示
    } finally {
      if (mounted && _notificationBootstrapPending) {
        setState(() => _notificationBootstrapPending = false);
      }
    }
  }

  /// 從後端拉取訂單編號與內容（通知 action_data 僅含標題快照）。
  Future<void> _loadOrderSummary() async {
    if (!mounted) {
      return;
    }
    try {
      if (_kind == 'deal' && _dealId != null && _dealId! > 0) {
        final d = await Order.getDealById(context: context, ids: _dealId!);
        if (!mounted || d is! Order) {
          return;
        }
        final details = d.details?.trim();
        setState(() {
          _orderNo = d.dealId;
          _orderContent = (details != null && details.isNotEmpty)
              ? details
              : (d.title.trim().isNotEmpty ? d.title : null);
        });
      } else if (_kind != 'deal' && _mysteryOrderId != null && _mysteryOrderId! > 0) {
        final o = await MysteryOrderApi.getOrderById(orderId: _mysteryOrderId!);
        if (!mounted) {
          return;
        }
        final content = o.applicantContent?.trim();
        setState(() {
          _orderNo = o.orderNo;
          _orderContent = (content != null && content.isNotEmpty) ? content : null;
        });
      }
    } catch (_) {
      // 拉取失敗時不展示訂單內容
    }
  }

  /// 單次拉取 party_request，同步 pending 狀態與回應期限（取代原先兩次相同 GET）。
  Future<void> _refreshPartyRequestFromServer() async {
    if (!mounted) {
      return;
    }
    if (_kind == 'deal' && (_dealId == null || _dealId! < 1)) {
      return;
    }
    if (_kind != 'deal' && (_mysteryOrderId == null || _mysteryOrderId! < 1)) {
      return;
    }
    Map<String, dynamic>? pr;
    try {
      if (_kind == 'deal') {
        pr = await JuryDisputeApi.getPartyRequestByDeal(_dealId!, showErrorToast: false);
      } else {
        pr = await JuryDisputeApi.getPartyRequestByOrder(_mysteryOrderId!, showErrorToast: false);
      }
    } catch (_) {
      return;
    }
    if (!mounted) {
      return;
    }
    _applyPartyRequestSnapshot(pr);
  }

  void _applyPartyRequestSnapshot(
      Map<String, dynamic>? pr, {
        bool fromLocalSnapshot = false,
      }) {
    if (pr == null || !JuryDisputeApi.isPartyRequestMapPending(pr)) {
      if (fromLocalSnapshot) {
        return;
      }
      setState(() {
        _locked = true;
        _alreadyResolvedOnServer = true;
        _negotiationDeadlineMs = null;
      });
      return;
    }

    final created = _parsePartyRequestCreatedAt(pr);
    final end = created != null ? _partyConsentDeadlineMsFromCreatedAt(created) : null;
    setState(() {
      _negotiationDeadlineMs = end;
      if (!fromLocalSnapshot) {
        _alreadyResolvedOnServer = false;
      }
    });

    if (!fromLocalSnapshot &&
        end != null &&
        DateTime.now().millisecondsSinceEpoch >= end &&
        !_locked &&
        !_alreadyResolvedOnServer) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _onNegotiationDeadlineElapsed();
        }
      });
    }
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

  Future<void> _readBoundNotificationIfAny() async {
    final id = widget.systemNotification?.id;
    if (id == null || id < 1) {
      return;
    }
    await SystemNotification.read(id: id);
  }

  /// 與爭議回應頁一致：逾時結案走 `GET /api/user/check-reply` 內的批量對帳（含陪審確認逾時），
  /// 再同步 pending；若仍未結則回退為本頁 `respond`（時鐘偏差等）。
  Future<void> _onNegotiationDeadlineElapsed() async {
    if (!mounted || _timeoutDeclineLatched || _locked || _partyRequestId == null) {
      return;
    }
    setState(() {});
    _timeoutDeclineLatched = true;
    await User.checkFailedOrCompleted(context);
    if (!mounted) {
      return;
    }
    await _refreshPartyRequestFromServer();
    if (!mounted) {
      return;
    }
    if (_alreadyResolvedOnServer) {
      await _readBoundNotificationIfAny();
      return;
    }
    await _respond(false, password: null);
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
    final go = await showMaterialConfirmDialog(
      context,
      title: l.juryPartyConsentDeclineDialogTitle,
      message: outcome ? l.juryPartyConsentDeclineMsgDoer : l.juryPartyConsentDeclineMsgBuyer,
    );
    if (!mounted || !go) {
      return;
    }
    if (_negotiationDeadlineMs != null &&
        DateTime.now().millisecondsSinceEpoch >= _negotiationDeadlineMs!) {
      await _submitDecline();
      return;
    }
    showPaymentVerifyDialog(
      context: context,
      title: outcome ? l.confirmFailedOrder : l.completeOrder,
      onVerified: (password) {
        _submitDecline(password);
      },
    );
  }

  Future<void> _onAcceptPressed() async {
    if (_partyRequestId == null || _locked || !mounted) {
      return;
    }
    final l = L10n.of(context)!;
    final supplement = await JurySupplementSubmitScreen.open(
      context,
      title: l.juryPartyConsentAcceptDialogTitle,
      hintText: l.juryPartyConsentAcceptSupplementHint,
    );
    if (!mounted || supplement == null) {
      return;
    }
    await _respond(
      true,
      supplementRemarks: supplement.remarks.isEmpty ? null : supplement.remarks,
      supplementImagesBase64: supplement.imagesBase64,
    );
  }

  Future<void> _submitDecline([String? password]) async {
    await _respond(false, password: password);
  }

  Future<void> _respond(
      bool accept, {
        String? password,
        String? supplementRemarks,
        List<String>? supplementImagesBase64,
      }) async {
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
          supplementRemarks: supplementRemarks,
          supplementImagesBase64: supplementImagesBase64,
        );
      } else {
        data = await JuryDisputeApi.respondMysteryPartyConsent(
          _partyRequestId!,
          accept,
          password: password,
          supplementRemarks: supplementRemarks,
          supplementImagesBase64: supplementImagesBase64,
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
      setState(() {
        _locked = false;
        if (!accept) {
          _timeoutDeclineLatched = false;
        }
      });
      return;
    }
    await _readBoundNotificationIfAny();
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
              builder: (context) => JuryPartyCaseScreen.deal(
                dealId: dealId,
                initialCase: caseMap,
              ),
            ),
          );
          return;
        }
        if (_kind != 'deal' && orderId != null) {
          final oid = orderId is int ? orderId : int.tryParse('$orderId');
          if (oid != null && oid > 0) {
            await Navigator.of(context).pushReplacement<void, void>(
              MaterialPageRoute<void>(
                builder: (context) => JuryPartyCaseScreen.mystery(
                  mysteryOrderId: oid,
                  initialCase: caseMap,
                ),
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
    await _navigateAfterDeclineSuccess();
  }

  /// 清空路由棧並進入底欄「我的」。
  Future<void> _resetNavigatorToProfileOnly() async {
    final rootNav = navigatorKey.currentState;
      if (!mounted) return;

      if(_kind == 'deal'){
        context.loaderOverlay.show();
        final deal = await Order.getDealById(context: context, ids: _dealId) as Order?;
        if(!mounted)return;
        context.loaderOverlay.hide();
        if(deal != null && !deal.continuous){
          await twoBtnDialog(
              context: context,
              title: L10n.of(context)!.orderFinished,
              msg: L10n.of(context)!.orderFinishedTip,
              submitText: L10n.of(context)!.contPublish,
              buttonText: L10n.of(context)!.notNeed,
              submitColor: AppColor.secondary,
              onSubmit: () async {
                Navigator.of(context).pop();
                context.loaderOverlay.show();
                await Order.continuePublished(deal.id, true);
                if (!mounted) return;
                context.loaderOverlay.hide();
              },
              onDismissed: () async {
                context.loaderOverlay.show();
                await Order.continuePublished(deal.id, false);
                if (!mounted) return;
                context.loaderOverlay.hide();
              });
        }
        if(!mounted)return;
      }
      await Navigator.of(context).pushAndRemoveUntil<void>(
        MaterialPageRoute<void>(builder: (_) => const DealAppLayout(index: 4)),
            (route) => false,
      );
  }

  /// 拒絕陪審成功後：一律清空棧並進入「我的」。
  Future<void> _navigateAfterDeclineSuccess() async {
    final l = L10n.of(context)!;
    AppToast.info(l.juryPartyConsentDeclinedDone);
    if (!mounted) return;
    await _resetNavigatorToProfileOnly();
  }

  Widget _buildSummaryLine(String label, String value, TextStyle labelStyle, TextStyle valueStyle) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(text: '$label：', style: labelStyle),
            TextSpan(text: value, style: valueStyle),
          ],
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildOrderSummaryCard(L10n l) {
    final lineLabelStyle = TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.w600,
      color: AppColor.title,
    );
    final lineValueStyle = TextStyle(fontSize: 14, height: 1.35, color: AppColor.title);
    final sectionTitleStyle = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: AppColor.title,
      height: 1.3,
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F8FA),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.juryPartyConsentOrderTitleLabel, style: sectionTitleStyle),
          if (_orderNo != null && _orderNo!.isNotEmpty)
            _buildSummaryLine(l.orderNumber, _orderNo!, lineLabelStyle, lineValueStyle),
          if (_orderContent != null && _orderContent!.isNotEmpty)
            _buildSummaryLine(l.dealDetail, _orderContent!, lineLabelStyle, lineValueStyle),
        ],
      ),
    );
  }

  bool get _hasOrderSummaryCard {
    final no = _orderNo?.trim() ?? '';
    final content = _orderContent?.trim() ?? '';
    return no.isNotEmpty || content.isNotEmpty;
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
      body: _notificationBootstrapPending
          ? const Center(child: CircularProgressIndicator())
          : Column(
        children: [
          Expanded(
            child: ScrollConfiguration(
              behavior: DisableScrollGlow(),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (_hasOrderSummaryCard) ...[
                      _buildOrderSummaryCard(l),
                      const SizedBox(height: 20),
                    ],
                    Text.rich(
                      TextSpan(
                        style: TextStyle(fontSize: 14, height: 1.45, color: AppColor.paragraph),
                        children: [
                          TextSpan(text: l.juryPartyConsentScreenBody),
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
                    ),
                    if (broken) ...[
                      const SizedBox(height: 24),
                      Text(l.juryPartyConsentBadNotice, style: TextStyle(color: AppColor.paragraph)),
                    ],
                    if (!broken && _alreadyResolvedOnServer) ...[
                      const SizedBox(height: 20),
                      Text(
                        l.juryPartyConsentAlreadyResolved,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                          color: AppColor.paragraph,
                        ),
                      ),
                    ],
                    if (!broken &&
                        _negotiationDeadlineMs != null &&
                        !_locked &&
                        !_pastNegotiationDeadline) ...[
                      const SizedBox(height: 20),
                      Row(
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
                              endTime: _negotiationDeadlineMs,
                              onEnd: _onNegotiationDeadlineElapsed,
                              widgetBuilder: (context, time) {
                                final ms = _negotiationDeadlineMs! - DateTime.now().millisecondsSinceEpoch;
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
                      ),
                      const SizedBox(height: 8),
                      Text(
                        (_declineIncompleteOutcome ?? true)
                            ? l.doerNoRespondTip
                            : l.dealerNoRespondTip,
                        style: TextStyle(fontSize: 14, height: 1.4, color: AppColor.paragraph),
                      ),
                    ],
                    if (!broken &&
                        _negotiationDeadlineMs != null &&
                        _pastNegotiationDeadline) ...[
                      const SizedBox(height: 20),
                      Text(
                        l.juryPartyConsentTimeoutSettled,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.4,
                          fontWeight: FontWeight.w600,
                          color: AppColor.error,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (!broken && !_locked && !_pastNegotiationDeadline)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Row(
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
                        onPressed: _onAcceptPressed,
                        child: Text(l.juryPartyConsentAccept),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}
