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
import '../../models/system_notification.dart';
import '../../models/user.dart';
import '../user_profile/deal_record/reply_screen.dart';
import '../user_profile/mystery_deal_record/mystery_reply_screen.dart';
import 'jury_dispute_api.dart';
import 'jury_party_consent_action_screen.dart';
import 'jury_party_case_screen.dart';

/// 從「未完成／回應失敗」進入時：已開陪審案或陪審確認尚待對方（pending）→ [JuryPartyCaseScreen]；否則爭議頁。
abstract final class JuryDisputeEntry {
  static int? _partyRequestRowId(Map<String, dynamic> pr) {
    final v = pr['id'];
    if (v is int) {
      return v;
    }
    return int.tryParse('$v');
  }

  static Future<Widget> buildDealReplyOrJuryProgress({
    required Order order,
    required Partner partner,
    required Payment? payment,
    required NotCompleted notCompleted,
    required bool isOwner,
    bool exitToDisputeRecordsTabOnBack = false,
  }) async {
    final dealId = order.id;
    final results = await Future.wait<dynamic>([
      JuryDisputeApi.getCaseByDeal(dealId, showErrorToast: false),
      JuryDisputeApi.getPartyRequestByDeal(dealId, showErrorToast: false),
    ]);
    final jurCase = results[0] as Map<String, dynamic>?;
    final pr = results[1] as Map<String, dynamic>?;
    final uid = GetIt.instance.get<User>().id;
    if (jurCase != null) {
      return JuryPartyCaseScreen.deal(dealId: dealId);
    }
    if (pr != null && JuryDisputeApi.isPartyRequestMapPending(pr)) {
      if (!JuryDisputeApi.isPartyConsentRequestedByUser(pr, uid)) {
        final linked = await SystemNotification.findJuryPartyConsentNotification(
          kind: 'deal',
          dealId: dealId,
          partyRequestId: _partyRequestRowId(pr),
        );
        if (linked != null) {
          await SystemNotification.read(id: linked.id);
          return JuryPartyConsentActionScreen(systemNotification: linked);
        }
        return JuryPartyConsentActionScreen.juryListDealEntry(
          dealId: dealId,
          partyRequest: pr,
          orderTitle: order.title,
        );
      }
      return JuryPartyCaseScreen.deal(dealId: dealId);
    }
    return ReplyScreen(
      order: order,
      partner: partner,
      payment: payment,
      notCompleted: notCompleted,
      isOwner: isOwner,
      exitToDisputeRecordsTabOnBack: exitToDisputeRecordsTabOnBack,
    );
  }

  static Future<Widget> buildMysteryReplyOrJuryProgress({
    required MysteryOrder order,
    required Partner partner,
    required MysteryNotComplete notCompleted,
    required bool isOwner,
    required MysteryDeal deal,
    required MysteryPayment payment,
    bool exitToDisputeRecordsTabOnBack = false,
  }) async {
    final oid = order.id;
    final results = await Future.wait<dynamic>([
      JuryDisputeApi.getCaseByOrder(oid, showErrorToast: false),
      JuryDisputeApi.getPartyRequestByOrder(oid, showErrorToast: false),
    ]);
    final jurCase = results[0] as Map<String, dynamic>?;
    final pr = results[1] as Map<String, dynamic>?;
    final uid = GetIt.instance.get<User>().id;
    if (jurCase != null) {
      return JuryPartyCaseScreen.mystery(mysteryOrderId: oid);
    }
    if (pr != null && JuryDisputeApi.isPartyRequestMapPending(pr)) {
      if (!JuryDisputeApi.isPartyConsentRequestedByUser(pr, uid)) {
        final linked = await SystemNotification.findJuryPartyConsentNotification(
          kind: 'mystery',
          mysteryOrderId: oid,
          partyRequestId: _partyRequestRowId(pr),
        );
        if (linked != null) {
          await SystemNotification.read(id: linked.id);
          return JuryPartyConsentActionScreen(systemNotification: linked);
        }
        return JuryPartyConsentActionScreen.juryListMysteryEntry(
          mysteryOrderId: oid,
          partyRequest: pr,
          orderTitle: order.mysteryTitle,
        );
      }
      return JuryPartyCaseScreen.mystery(mysteryOrderId: oid);
    }
    return MysteryReplyScreen(
      order: order,
      partner: partner,
      notCompleted: notCompleted,
      isOwner: isOwner,
      deal: deal,
      payment: payment,
      exitToDisputeRecordsTabOnBack: exitToDisputeRecordsTabOnBack,
    );
  }

  /// 申請陪審成功後：清棧至首頁並打開陪審進度。
  static Future<void> openDealJuryProgress(int dealId) async {
    final nav = navigatorKey.currentState;
    if (nav == null) {
      return;
    }
    await nav.pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(
        builder: (_) => JuryPartyCaseScreen.deal(dealId: dealId),
      ),
          (route) => route.isFirst,
    );
  }

  static Future<void> openMysteryJuryProgress(int mysteryOrderId) async {
    final nav = navigatorKey.currentState;
    if (nav == null) {
      return;
    }
    await nav.pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(
        builder: (_) => JuryPartyCaseScreen.mystery(mysteryOrderId: mysteryOrderId),
      ),
          (route) => route.isFirst,
    );
  }
}
