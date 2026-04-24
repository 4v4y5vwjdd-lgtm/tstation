import 'package:flutter/material.dart';

import '../../models/mystery_deal.dart';
import '../../models/mystery_not_complete.dart';
import '../../models/mystery_order.dart';
import '../../models/mystery_payment.dart';
import '../../models/not_completed.dart';
import '../../models/order.dart';
import '../../models/partner.dart';
import '../../models/payment.dart';
import '../user_profile/deal_record/reply_screen.dart';
import '../user_profile/mystery_deal_record/mystery_reply_screen.dart';
import 'jury_dispute_api.dart';
import 'jury_party_case_screen.dart';

/// 從「未完成／回應失敗」進入時：已開陪審案或陪審確認尚待對方（pending）→ [JuryPartyCaseScreen]；否則爭議頁。
abstract final class JuryDisputeEntry {
  static Future<Widget> buildDealReplyOrJuryProgress({
    required Order order,
    required Partner partner,
    required Payment? payment,
    required NotCompleted notCompleted,
    required bool isOwner,
  }) async {
    final dealId = order.id;
    final results = await Future.wait<dynamic>([
      JuryDisputeApi.getCaseByDeal(dealId, showErrorToast: false),
      JuryDisputeApi.getPartyRequestByDeal(dealId, showErrorToast: false),
    ]);
    final jurCase = results[0] as Map<String, dynamic>?;
    final pr = results[1] as Map<String, dynamic>?;
    if (jurCase != null || JuryDisputeApi.isPartyRequestMapPending(pr)) {
      return JuryPartyCaseScreen.deal(dealId: dealId);
    }
    return ReplyScreen(
      order: order,
      partner: partner,
      payment: payment,
      notCompleted: notCompleted,
      isOwner: isOwner,
    );
  }

  static Future<Widget> buildMysteryReplyOrJuryProgress({
    required MysteryOrder order,
    required Partner partner,
    required MysteryNotComplete notCompleted,
    required bool isOwner,
    required MysteryDeal deal,
    required MysteryPayment payment,
  }) async {
    final oid = order.id;
    final results = await Future.wait<dynamic>([
      JuryDisputeApi.getCaseByOrder(oid, showErrorToast: false),
      JuryDisputeApi.getPartyRequestByOrder(oid, showErrorToast: false),
    ]);
    final jurCase = results[0] as Map<String, dynamic>?;
    final pr = results[1] as Map<String, dynamic>?;
    if (jurCase != null || JuryDisputeApi.isPartyRequestMapPending(pr)) {
      return JuryPartyCaseScreen.mystery(mysteryOrderId: oid);
    }
    return MysteryReplyScreen(
      order: order,
      partner: partner,
      notCompleted: notCompleted,
      isOwner: isOwner,
      deal: deal,
      payment: payment,
    );
  }
}
