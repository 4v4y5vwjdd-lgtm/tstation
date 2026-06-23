import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../main.dart';
import '../../models/mystery_deal.dart';
import '../../models/mystery_not_complete.dart';
import '../../models/mystery_order.dart';
import '../../models/mystery_payment.dart';
import '../../models/not_completed.dart';
import '../../models/order.dart';
import '../../models/partner.dart';
import '../../models/payment.dart';
import '../../models/user.dart';
import '../order/apis/mystery_api.dart';
import '../order/apis/mystery_debate_api.dart';
import '../user_profile/deal_record/reply_screen.dart';
import '../user_profile/mystery_deal_record/mystery_reply_screen.dart';
import 'jury_dispute_api.dart';
import 'jury_party_consent_action_screen.dart';
import 'jury_party_case_screen.dart';

/// 從「未完成／回應失敗」進入時：已開陪審案或陪審確認尚待對方（pending）→ [JuryPartyCaseScreen]；否則爭議頁。
abstract final class JuryDisputeEntry {
  static Map<String, dynamic>? _mapFromJson(dynamic raw) {
    if (raw == null) {
      return null;
    }
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return null;
  }

  static Future<Widget> buildDealReplyOrJuryProgress({
    required Order order,
    required Partner partner,
    required Payment? payment,
    NotCompleted? notCompleted,
    Future<NotCompleted?>? notCompletedFuture,
    required bool isOwner,
    bool exitToDisputeRecordsTabOnBack = false,
  }) async {
    final dealId = order.id;
    final uid = GetIt.instance.get<User>().id;

    final fromContext = await _buildDealFromReplyContext(
      dealId: dealId,
      uid: uid,
      order: order,
      partner: partner,
      payment: payment,
      notCompleted: notCompleted,
      notCompletedFuture: notCompletedFuture,
      isOwner: isOwner,
      exitToDisputeRecordsTabOnBack: exitToDisputeRecordsTabOnBack,
    );
    if (fromContext != null) {
      return fromContext;
    }

    final ncFuture = notCompleted != null
        ? Future<NotCompleted?>.value(notCompleted)
        : (notCompletedFuture ?? Order.fetchNotCompleted(id: dealId));

    final results = await Future.wait<dynamic>([
      JuryDisputeApi.getPartyRequestByDeal(dealId, showErrorToast: false),
      JuryDisputeApi.getCaseByDeal(dealId, showErrorToast: false),
      ncFuture,
    ]);

    return _buildDealWidgetFromParts(
      dealId: dealId,
      uid: uid,
      order: order,
      partner: partner,
      payment: payment,
      isOwner: isOwner,
      exitToDisputeRecordsTabOnBack: exitToDisputeRecordsTabOnBack,
      pr: results[0] as Map<String, dynamic>?,
      jurCase: results[1] as Map<String, dynamic>?,
      nc: results[2] as NotCompleted?,
    );
  }

  static Future<Widget?> _buildDealFromReplyContext({
    required int dealId,
    int? uid,
    required Order order,
    required Partner partner,
    required Payment? payment,
    NotCompleted? notCompleted,
    Future<NotCompleted?>? notCompletedFuture,
    required bool isOwner,
    required bool exitToDisputeRecordsTabOnBack,
  }) async {
    final ctx = await JuryDisputeApi.getDealReplyContext(dealId, showErrorToast: false);
    if (ctx == null) {
      return null;
    }

    final route = ctx['route']?.toString() ?? 'reply';
    final pr = _mapFromJson(ctx['party_request']);
    final jurCase = _mapFromJson(ctx['case']);

    if (route == 'jury_consent') {
      if (pr == null) {
        return null;
      }
      return JuryPartyConsentActionScreen.juryListDealEntry(
        dealId: dealId,
        partyRequest: pr,
        orderTitle: order.title,
        declineIncompleteOutcome: uid == order.finalApplicant?.id,
      );
    }

    if (route == 'jury_progress') {
      if (jurCase != null) {
        return JuryPartyCaseScreen.deal(dealId: dealId, initialCase: jurCase);
      }
      if (pr != null) {
        return JuryPartyCaseScreen.deal(dealId: dealId, initialPartyRequest: pr);
      }
      return null;
    }

    var nc = notCompleted;
    if (nc == null) {
      final raw = _mapFromJson(ctx['not_completed']);
      if (raw != null) {
        nc = NotCompleted.fromJson(raw);
      } else if (notCompletedFuture != null) {
        nc = await notCompletedFuture;
      } else {
        nc = await Order.fetchNotCompleted(id: dealId);
      }
    }
    if (nc == null) {
      throw StateError('not_completed_missing');
    }

    return ReplyScreen(
      order: order,
      partner: partner,
      payment: payment,
      notCompleted: nc,
      isOwner: isOwner,
      exitToDisputeRecordsTabOnBack: exitToDisputeRecordsTabOnBack,
      partyRequestPrefetched: true,
      prefetchedPartyRequest: pr,
    );
  }

  static Widget _buildDealWidgetFromParts({
    required int dealId,
    int? uid,
    required Order order,
    required Partner partner,
    required Payment? payment,
    required bool isOwner,
    required bool exitToDisputeRecordsTabOnBack,
    required Map<String, dynamic>? pr,
    required Map<String, dynamic>? jurCase,
    required NotCompleted? nc,
  }) {
    if (pr != null && JuryDisputeApi.isPartyRequestMapPending(pr)) {
      if (!JuryDisputeApi.isPartyConsentRequestedByUser(pr, uid)) {
        return JuryPartyConsentActionScreen.juryListDealEntry(
          dealId: dealId,
          partyRequest: pr,
          orderTitle: order.title,
          declineIncompleteOutcome: uid == order.finalApplicant?.id,
        );
      }
      return JuryPartyCaseScreen.deal(dealId: dealId, initialPartyRequest: pr);
    }

    if (jurCase != null) {
      return JuryPartyCaseScreen.deal(dealId: dealId, initialCase: jurCase);
    }

    if (nc == null) {
      throw StateError('not_completed_missing');
    }
    return ReplyScreen(
      order: order,
      partner: partner,
      payment: payment,
      notCompleted: nc,
      isOwner: isOwner,
      exitToDisputeRecordsTabOnBack: exitToDisputeRecordsTabOnBack,
      partyRequestPrefetched: true,
      prefetchedPartyRequest: pr,
    );
  }

  static Future<Widget> buildMysteryReplyOrJuryProgress({
    required MysteryOrder order,
    required Partner partner,
    required bool isOwner,
    MysteryNotComplete? notCompleted,
    Future<MysteryNotComplete>? notCompletedFuture,
    MysteryDeal? deal,
    Future<MysteryDeal>? dealFuture,
    MysteryPayment? payment,
    Future<MysteryPayment?>? paymentFuture,
    bool exitToDisputeRecordsTabOnBack = false,
  }) async {
    final oid = order.id;
    final uid = GetIt.instance.get<User>().id;

    final fromContext = await _buildMysteryFromReplyContext(
      mysteryOrderId: oid,
      uid: uid,
      order: order,
      partner: partner,
      isOwner: isOwner,
      notCompleted: notCompleted,
      notCompletedFuture: notCompletedFuture,
      deal: deal,
      dealFuture: dealFuture,
      payment: payment,
      paymentFuture: paymentFuture,
      exitToDisputeRecordsTabOnBack: exitToDisputeRecordsTabOnBack,
    );
    if (fromContext != null) {
      return fromContext;
    }

    final results = await Future.wait<dynamic>([
      JuryDisputeApi.getPartyRequestByOrder(oid, showErrorToast: false),
      JuryDisputeApi.getCaseByOrder(oid, showErrorToast: false),
      notCompleted != null
          ? Future<MysteryNotComplete>.value(notCompleted)
          : (notCompletedFuture ?? MysteryDebateApi.getDebate(orderId: oid)),
      deal != null
          ? Future<MysteryDeal>.value(deal)
          : (dealFuture ?? MysteryApi.getDealById(id: order.mysteryId)),
      payment != null
          ? Future<MysteryPayment?>.value(payment)
          : (paymentFuture ?? MysteryPayment.fetchPaymentDetails(orderId: oid)),
    ]);

    return _buildMysteryWidgetFromParts(
      mysteryOrderId: oid,
      uid: uid,
      order: order,
      partner: partner,
      isOwner: isOwner,
      exitToDisputeRecordsTabOnBack: exitToDisputeRecordsTabOnBack,
      pr: results[0] as Map<String, dynamic>?,
      jurCase: results[1] as Map<String, dynamic>?,
      nc: results[2] as MysteryNotComplete,
      d: results[3] as MysteryDeal,
      p: results[4] as MysteryPayment?,
    );
  }

  static Future<Widget?> _buildMysteryFromReplyContext({
    required int mysteryOrderId,
    int? uid,
    required MysteryOrder order,
    required Partner partner,
    required bool isOwner,
    MysteryNotComplete? notCompleted,
    Future<MysteryNotComplete>? notCompletedFuture,
    MysteryDeal? deal,
    Future<MysteryDeal>? dealFuture,
    MysteryPayment? payment,
    Future<MysteryPayment?>? paymentFuture,
    required bool exitToDisputeRecordsTabOnBack,
  }) async {
    final ctx = await JuryDisputeApi.getMysteryReplyContext(mysteryOrderId, showErrorToast: false);
    if (ctx == null) {
      return null;
    }

    final route = ctx['route']?.toString() ?? 'reply';
    final pr = _mapFromJson(ctx['party_request']);
    final jurCase = _mapFromJson(ctx['case']);

    if (route == 'jury_consent') {
      if (pr == null) {
        return null;
      }
      return JuryPartyConsentActionScreen.juryListMysteryEntry(
        mysteryOrderId: mysteryOrderId,
        partyRequest: pr,
        orderTitle: order.mysteryTitle,
        declineIncompleteOutcome: uid != null && uid != order.applicantId,
      );
    }

    if (route == 'jury_progress') {
      if (jurCase != null) {
        return JuryPartyCaseScreen.mystery(mysteryOrderId: mysteryOrderId, initialCase: jurCase);
      }
      if (pr != null) {
        return JuryPartyCaseScreen.mystery(mysteryOrderId: mysteryOrderId, initialPartyRequest: pr);
      }
      return null;
    }

    var nc = notCompleted;
    if (nc == null) {
      final debateRaw = _mapFromJson(ctx['debate']);
      if (debateRaw != null) {
        nc = MysteryNotComplete.fromJson(debateRaw);
      } else if (notCompletedFuture != null) {
        nc = await notCompletedFuture;
      } else {
        nc = await MysteryDebateApi.getDebate(orderId: mysteryOrderId);
      }
    }

    var d = deal;
    if (d == null) {
      final dealRaw = _mapFromJson(ctx['mysteryDeal']);
      if (dealRaw != null) {
        d = MysteryDeal.fromJson(dealRaw);
      } else if (dealFuture != null) {
        d = await dealFuture;
      } else {
        d = await MysteryApi.getDealById(id: order.mysteryId);
      }
    }

    var p = payment;
    if (p == null) {
      final paymentRaw = _mapFromJson(ctx['mysteryPayment']);
      if (paymentRaw != null) {
        p = MysteryPayment.fromJson(paymentRaw);
      } else if (paymentFuture != null) {
        p = await paymentFuture;
      } else {
        p = await MysteryPayment.fetchPaymentDetails(orderId: mysteryOrderId);
      }
    }

    if (p == null) {
      throw StateError('payment_missing');
    }

    return MysteryReplyScreen(
      order: order,
      partner: partner,
      notCompleted: nc,
      isOwner: isOwner,
      deal: d,
      payment: p,
      exitToDisputeRecordsTabOnBack: exitToDisputeRecordsTabOnBack,
      partyRequestPrefetched: true,
      prefetchedPartyRequest: pr,
    );
  }

  static Widget _buildMysteryWidgetFromParts({
    required int mysteryOrderId,
    int? uid,
    required MysteryOrder order,
    required Partner partner,
    required bool isOwner,
    required bool exitToDisputeRecordsTabOnBack,
    required Map<String, dynamic>? pr,
    required Map<String, dynamic>? jurCase,
    required MysteryNotComplete nc,
    required MysteryDeal d,
    required MysteryPayment? p,
  }) {
    if (pr != null && JuryDisputeApi.isPartyRequestMapPending(pr)) {
      if (!JuryDisputeApi.isPartyConsentRequestedByUser(pr, uid)) {
        return JuryPartyConsentActionScreen.juryListMysteryEntry(
          mysteryOrderId: mysteryOrderId,
          partyRequest: pr,
          orderTitle: order.mysteryTitle,
          declineIncompleteOutcome: uid != null && uid != order.applicantId,
        );
      }
      return JuryPartyCaseScreen.mystery(mysteryOrderId: mysteryOrderId, initialPartyRequest: pr);
    }

    if (jurCase != null) {
      return JuryPartyCaseScreen.mystery(mysteryOrderId: mysteryOrderId, initialCase: jurCase);
    }

    if (p == null) {
      throw StateError('payment_missing');
    }
    return MysteryReplyScreen(
      order: order,
      partner: partner,
      notCompleted: nc,
      isOwner: isOwner,
      deal: d,
      payment: p,
      exitToDisputeRecordsTabOnBack: exitToDisputeRecordsTabOnBack,
      partyRequestPrefetched: true,
      prefetchedPartyRequest: pr,
    );
  }

  static Future<void> openDealJuryProgress(
      int dealId, {
        Map<String, dynamic>? initialCase,
        Map<String, dynamic>? initialPartyRequest,
      }) async {
    final nav = navigatorKey.currentState;
    if (nav == null) {
      return;
    }
    var jurCase = initialCase;
    var pr = initialPartyRequest;
    if (jurCase == null && pr == null) {
      final results = await Future.wait<dynamic>([
        JuryDisputeApi.getCaseByDeal(dealId, showErrorToast: false),
        JuryDisputeApi.getPartyRequestByDeal(dealId, showErrorToast: false),
      ]);
      jurCase = results[0] as Map<String, dynamic>?;
      if (jurCase == null) {
        pr = results[1] as Map<String, dynamic>?;
      }
    }
    await nav.pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(
        builder: (_) => JuryPartyCaseScreen.deal(
          dealId: dealId,
          initialCase: jurCase,
          initialPartyRequest: pr,
        ),
      ),
          (route) => route.isFirst,
    );
  }

  static Future<void> openMysteryJuryProgress(
      int mysteryOrderId, {
        Map<String, dynamic>? initialCase,
        Map<String, dynamic>? initialPartyRequest,
      }) async {
    final nav = navigatorKey.currentState;
    if (nav == null) {
      return;
    }
    var jurCase = initialCase;
    var pr = initialPartyRequest;
    if (jurCase == null && pr == null) {
      final results = await Future.wait<dynamic>([
        JuryDisputeApi.getCaseByOrder(mysteryOrderId, showErrorToast: false),
        JuryDisputeApi.getPartyRequestByOrder(mysteryOrderId, showErrorToast: false),
      ]);
      jurCase = results[0] as Map<String, dynamic>?;
      if (jurCase == null) {
        pr = results[1] as Map<String, dynamic>?;
      }
    }
    await nav.pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(
        builder: (_) => JuryPartyCaseScreen.mystery(
          mysteryOrderId: mysteryOrderId,
          initialCase: jurCase,
          initialPartyRequest: pr,
        ),
      ),
          (route) => route.isFirst,
    );
  }
}
