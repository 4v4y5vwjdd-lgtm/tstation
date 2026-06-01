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

    // 輕量 party-consent 優先：待確認時不必拉完整 caseByDeal。
    final pr = await JuryDisputeApi.getPartyRequestByDeal(dealId, showErrorToast: false);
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

    final jurCase = await JuryDisputeApi.getCaseByDeal(dealId, showErrorToast: false);
    if (jurCase != null) {
      return JuryPartyCaseScreen.deal(dealId: dealId, initialCase: jurCase);
    }

    final nc = notCompleted ??
        (notCompletedFuture != null
            ? await notCompletedFuture
            : await Order.fetchNotCompleted(id: dealId));
    return ReplyScreen(
      order: order,
      partner: partner,
      payment: payment,
      notCompleted: nc!,
      isOwner: isOwner,
      exitToDisputeRecordsTabOnBack: exitToDisputeRecordsTabOnBack,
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

    final pr = await JuryDisputeApi.getPartyRequestByOrder(oid, showErrorToast: false);
    if (pr != null && JuryDisputeApi.isPartyRequestMapPending(pr)) {
      if (!JuryDisputeApi.isPartyConsentRequestedByUser(pr, uid)) {
        return JuryPartyConsentActionScreen.juryListMysteryEntry(
          mysteryOrderId: oid,
          partyRequest: pr,
          orderTitle: order.mysteryTitle,
          declineIncompleteOutcome: uid == order.owner?.id,
        );
      }
      return JuryPartyCaseScreen.mystery(mysteryOrderId: oid, initialPartyRequest: pr);
    }

    final jurCase = await JuryDisputeApi.getCaseByOrder(oid, showErrorToast: false);
    if (jurCase != null) {
      return JuryPartyCaseScreen.mystery(mysteryOrderId: oid, initialCase: jurCase);
    }

    final nc = notCompleted ??
        (notCompletedFuture != null
            ? await notCompletedFuture
            : await MysteryDebateApi.getDebate(orderId: oid));
    final d = deal ??
        (dealFuture != null
            ? await dealFuture
            : await MysteryApi.getDealById(id: order.mysteryId));
    final p = payment ??
        (paymentFuture != null
            ? await paymentFuture
            : await MysteryPayment.fetchPaymentDetails(orderId: oid));
    return MysteryReplyScreen(
      order: order,
      partner: partner,
      notCompleted: nc,
      isOwner: isOwner,
      deal: d,
      payment: p!,
      exitToDisputeRecordsTabOnBack: exitToDisputeRecordsTabOnBack,
    );
  }

  /// 申請陪審成功後：清棧至首頁並打開陪審進度。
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
