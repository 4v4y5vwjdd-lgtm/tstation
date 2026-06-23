import 'package:flutter/material.dart';

import 'package:acronym/acronym.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../config/definition.dart';
import '../enums/mystery_order_status.dart';
import '../enums/order_status.dart';
import '../enums/order_type.dart';
import '../enums/supported_locale.dart';
import '../enums/verify_status.dart';
import '../l10n/l10n.dart';
import '../models/cancellation.dart';
import '../models/chat_conversation.dart';
import '../models/mystery_order.dart';
import '../models/not_completed.dart';
import '../models/order.dart';
import '../models/partner.dart';
import '../models/payment.dart';
import '../models/refund.dart';
import '../models/review.dart';
import '../models/translation.dart';
import '../models/user.dart';
import '../screens/order/order_screen.dart';
import '../screens/user_profile/deal_record/application_selection/application_selection_screen.dart';
import '../screens/user_profile/deal_record/partner_details_screen.dart';
import '../screens/jury/jury_dispute_entry.dart';
import '../screens/user_profile/deal_record/review_screen.dart';
import '../screens/user_profile/deal_record/static_records/cancelled_deal_screen.dart';
import '../screens/user_profile/deal_record/static_records/closed_deal_screen.dart';
import '../screens/user_profile/deal_record/static_records/completed_deal_screen.dart';
import '../screens/user_profile/deal_record/static_records/failed_deal_screen.dart';
import '../screens/user_profile/deal_record/waiting_deal_screen.dart';
import '../styles/color.dart';
import '../widgets/screen/order_chat_screen.dart';
import '../widgets/screen/view_order_screen.dart';

import 'action_guard_mixin.dart';
import 'dialog.dart';
import 'security_guard.dart';

/// Get corresponding page according to the deal's status
Future<Widget> pagePresetByStatus({
  required Order order,
  required User user,
  int? cancelId,
  required BuildContext context,
}) async {
  bool isOwner = order.owner?.id == user.id;
  int? statusId = isOwner ? order.statusId : order.acceptStatusId;
  int? cancelId_;
  if (cancelId == null && !isOwner) {
    cancelId_ = order.cancelRecord?.where((e) => e.toString().contains('doer_id: ${user.id}')).firstOrNull?['id'];
  }

  /// cancel deal case
  /// TODO tidy up the logic, should not be this complicated
  if ((isOwner && order.statusId != 12) || !isOwner || cancelId != null) {
    if (cancelledBefore(order.cancelRecord, user.id, isOwner: isOwner) && (cancelId_ != null || cancelId != null)) {
      context.loaderOverlay.show();
      Cancellation? cancellation = await Cancellation.fetchById(id: (cancelId_ ?? cancelId)!);
      Payment? payment;
      if (isOwner) {
        int doerId = user.id == cancellation!.cancelUser.id ? cancellation.partner.id : cancellation.cancelUser.id;
        payment = await Payment.fetchPaymentDetails(
          dealId: order.id,
          doerId: doerId,
        );
      }
      if (context.mounted) context.loaderOverlay.hide();
      return CancelledDealScreen(
        order: order,
        userId: user.id!,
        payment: payment ?? order.payment,
        cancellation: cancellation!,
      );
    }
  }

  /// doer not selected case
  /// check applied and not inactive
  if (applied(order.applicantsId, user.id) && order.finalApplicant != null) {
    if (order.statusId == 15 || order.statusId == 18) {
      return Container();
    } else {
      return ViewOrderScreen(
        enableShare: false,
        btnDescription: '*${L10n.of(context)!.notSelectedTip}',
        order: order,
        floatingButtonText: Text(
          L10n.of(context)!.cancelApply,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
        ),
        floatingButtonAction: () {
          cancelApplyDialog(
            context: context,
            order: order,
          );
        },
        floatingButtonColor: AppColor.primary,
      );
    }
  }

  // after cancelling applications as a candidate + safeguard for user accessing non-participating deals
  if (user.id != order.owner?.id && user.id != order.finalApplicant?.id) {
    return Container();
  }

  switch (statusId) {
    case 11:
      return ViewOrderScreen(
        order: order,
        deletable: true,
        floatingButtonText: Text(
          L10n.of(context)!.editDeal,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
        ),
        floatingButtonColor: AppColor.secondary,
        floatingButtonAction: () async {
          final r = await Navigator.of(context).push<int>(
            MaterialPageRoute(
              builder: (context) => OrderScreen(
                order: order,
              ),
            ),
          );
          if (context.mounted && r != null) {
            Navigator.of(context).pop(r);
          }
        },
        secondaryButtonText: Text(
          L10n.of(context)!.publish,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
        ),
        secondaryButtonColor: AppColor.primary,
        secondaryButtonAction: !(order.verify == VerifyStatus.checking || order.verify == VerifyStatus.warning)
            ? () async {
          await Order.publishDeal(
            context,
            id: order.id,
            fromCreate: false,
          );
          if (context.mounted) {
            Navigator.of(context).pop(1);
          }
        }
            : null,
      );
    case 12:
      bool applied = (order.applicantsId != null && order.applicantsId!.isNotEmpty) || (order.cancelRecord?.isNotEmpty ?? false);
      return ViewOrderScreen(
        order: order,
        floatingButtonText: applied
            ? null
            : Text(
          L10n.of(context)!.editDeal,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
        ),
        floatingButtonColor: applied ? null : AppColor.paragraph,
        floatingButtonAction: applied
            ? null
            : () async {
          await Order.getDealById(context: context, ids: order.id).then((deal) async {
            if ((deal as Order).applicantsId != null && deal.applicantsId!.isNotEmpty) {
              genericDialog(
                context: context,
                title: L10n.of(context)!.cantEdit,
                msg: L10n.of(context)!.userApplying,
                buttonText: L10n.of(context)!.checkNow,
                onDismissed: () async {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => ApplicationSelectionScreen(
                        order: deal,
                      ),
                    ),
                  );
                },
              );
            } else {
              final r = await Navigator.of(context).push<int>(
                MaterialPageRoute(
                  builder: (context) => OrderScreen(
                    order: deal,
                  ),
                ),
              );
              if (context.mounted && r != null) {
                Navigator.of(context).pop(r);
              }
            }
          });
        },
        secondaryButtonText: applied
            ? Text(
          L10n.of(context)!.application(order.applicantsId?.length ?? 0),
          style: const TextStyle(color: Colors.white, fontSize: 14),
        )
            : Text(
          L10n.of(context)!.extraFee,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
        ),
        secondaryButtonAction: applied
            ? () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ApplicationSelectionScreen(
                order: order,
              ),
            ),
          );
        }
            : () {
          // Apply page bottom modal
          showPriceUpdateModal(
            context: context,
            order: order,
            originalPrice: order.price,
            formKey: GlobalKey<FormState>(),
          );
        },
        secondaryButtonColor: applied ? AppColor.secondary : AppColor.primary,
      );
    case 14:
      return WaitingDealScreen(
        order: order,
        payment: order.payment,
        partner: order.finalApplicant!,
        isOwner: true,
      );

    case 15:
      if (context.mounted) {
        context.loaderOverlay.show();
      }

      Partner partner = order.finalApplicant!;
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return ReviewScreen(
        order: order,
        partner: partner,
        payment: order.payment,
        isOwner: true,
      );

    case 16:
      Partner partner = order.finalApplicant!;
      NotCompleted? notCompleted = await Order.fetchNotCompleted(id: order.id);
      return JuryDisputeEntry.buildDealReplyOrJuryProgress(
        order: order,
        partner: partner,
        payment: order.payment,
        isOwner: true,
        notCompleted: notCompleted!,
      );

    case 17:
    case 25:
    case 34:
      context.loaderOverlay.show();
      Map<String, dynamic>? declinedDetails = await Order.getDeclinedDetails(id: order.id);
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return ClosedDealScreen(
        order: order,
        declinedDetails: declinedDetails,
      );

    case 18:
      if (context.mounted) {
        context.loaderOverlay.show();
      }

      Review? review = (await Order.getReview(recipientId: user.id!, dealId: order.id));
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return CompletedDealScreen(
        order: order,
        review: review,
        doRecord: false,
      );

    case 20:
      bool notSelected = applied(order.applicantsId, user.id) && order.finalApplicant != null && order.finalApplicant!.id != user.id;
      return ViewOrderScreen(
        enableShare: !notSelected,
        btnDescription: notSelected ? '*${L10n.of(context)!.notSelectedTip}' : null,
        order: order,
        floatingButtonText: Text(
          L10n.of(context)!.cancelApply,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
        ),
        floatingButtonAction: () {
          cancelApplyDialog(
            context: context,
            order: order,
          );
        },
        floatingButtonColor: AppColor.primary,
      );
    case 21:
      return WaitingDealScreen(
        order: order,
        partner: order.owner!,
        payment: order.payment,
        isOwner: false,
      );
    case 22:
      return WaitingDealScreen(
        order: order,
        partner: order.owner!,
        payment: order.payment,
        isOwner: false,
        enableReminder: true,
      );

    case 23:
      return ReviewScreen(
        order: order,
        partner: order.owner!,
        isOwner: false,
        payment: order.payment,
      );

    case 28:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      final res = await Future.wait([Order.fetchNotCompleted(id: order.id), Refund.fetchRefund(id: order.payment!.refundedId!)]);
      NotCompleted? notCompleted = res[0] as NotCompleted?;
      Refund? refund = res[1] as Refund?;
      if (notCompleted != null) {
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return FailedDealScreen(
          order: order,
          payment: order.payment,
          isOwner: true,
          notCompleted: notCompleted,
          refund: refund,
        );
      }

    case 29:
      if (context.mounted) {
        context.loaderOverlay.show();
      }

      Review? review = (await Order.getReview(recipientId: user.id!, dealId: order.id));

      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return CompletedDealScreen(
        order: order,
        review: review,
        doRecord: true,
      );

    case 30:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      NotCompleted? notCompleted = await Order.fetchNotCompleted(id: order.id);

      if (notCompleted != null) {
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return FailedDealScreen(
          order: order,
          payment: order.payment,
          isOwner: false,
          notCompleted: notCompleted,
        );
      }

    case 32:
      context.loaderOverlay.show();
      NotCompleted? notCompleted = await Order.fetchNotCompleted(id: order.id);

      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return JuryDisputeEntry.buildDealReplyOrJuryProgress(
        order: order,
        partner: order.owner!,
        payment: order.payment,
        notCompleted: notCompleted!,
        isOwner: false,
      );

    case 35:
    case 36:
      return ViewOrderScreen(
        order: order,
      );
    default:
      final User user = GetIt.instance.get<User>();
      bool apply = applied(
        order.applicantsId,
        user.id,
      );
      bool cancelledDeal = cannotApply(
        order.cancelRecord,
        order.cancelApplicantsId,
        user.id,
      );
      if (!context.mounted) return Container();
      return ViewOrderScreen(
        order: order,
        floatingButtonColor: apply || cancelledDeal ? AppColor.paragraph.withOpacity(0.3) : AppColor.primary,
        reportable: true,
        floatingButtonText: apply
            ? Text(
          L10n.of(context)!.applied,
          style: TextStyle(
            color: AppColor.paragraph.withOpacity(0.7),
            fontSize: 14,
          ),
        )
            : cancelledDeal
            ? Text(
          L10n.of(context)!.cannotApply,
          style: TextStyle(
            color: AppColor.paragraph.withOpacity(0.7),
            fontSize: 14,
          ),
        )
            : Text(
          L10n.of(context)!.apply,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
        ),
        floatingButtonAction: apply || cancelledDeal
            ? null
            : () async {
          await runGuardedApply(context, () async {
            applyConfirmationDialog(
              context: context,
              order: order,
            );
          });
        },
        btnDescription: cancelledDeal ? '*${L10n.of(context)!.cannotApplyTip}' : null,
      );
  }
  return Container();
}

/// Check if user applied
bool applied(List<Map<String, num>>? applicantsId, int? userId) {
  if (applicantsId == null) {
    return false;
  }

  // return applicantsId.any((applicantId) => applicantId.containsValue(userId));
  return applicantsId.any((applicant) => applicant['id'] == userId);
}

/// Check if user can apply
bool cannotApply(List<Map<String, dynamic>>? cancelRecord, List<Map<String, num>>? cancelapplicantsId, int? userId) {
  // int count =
  //     (cancelapplicantsId ?? []).where((cancelapplicantId) => cancelapplicantId.containsKey('id') && cancelapplicantId['id'] == userId).length;
  // bool cancelled = cancelledBefore(cancelRecord, userId);
  // return count >= 2 || cancelled;
  if (userId == null) return false;

  // 如果之前取消过，直接返回 true，后面复杂的循环数数直接省掉！
  if (cancelledBefore(cancelRecord, userId)) return true;

  if (cancelapplicantsId == null || cancelapplicantsId.isEmpty) return false;

  int count = 0;
  for (final cancelapplicant in cancelapplicantsId) {
    // 假设 key 是 'id'
    if (cancelapplicant['id'] == userId) {
      count++;
      //  核心优化：一旦数到 2 已经满足条件了
      if (count >= 2) return true;
    }
  }

  return false;
}

/// Check if user cancelled or got cancelled before
bool cancelledBefore(List<Map<String, dynamic>>? cancelRecord, int? userId, {bool isOwner = false}) {
  bool cancelled = false;
  if (cancelRecord != null) {
    if (isOwner) {
      cancelled = true;
    } else {
      cancelled = cancelRecord.where((record) {
        return record.containsKey('doer_id') && record['doer_id'] == userId;
      }).isNotEmpty;
    }
  }
  return cancelled;
}

/// AppBar location display
String displayCountryName(Map<String, dynamic> country) {
  if (AppLocalization.currentLocale != SupportedLocale.en) {
    return Translation.fromFieldName('name', country).get(AppLocalization.currentLocale!);
  } else {
    return country['iso_code'];
  }
}

/// AppBar location display
String locationName(Map<String, dynamic> json) {
  String name = Translation.fromFieldName('name', json).get(AppLocalization.currentLocale!);
  if (AppLocalization.currentLocale == SupportedLocale.en) {
    name = name.toAcronym(stopWords: []);
  } else {
    name = name.substring(0, 2);
  }
  return name;
}

Future<void> openDealChat(
    BuildContext context, {
      required Order order,
      required Partner partner,
      required bool isOwner,
    }) async {
  context.loaderOverlay.show();
  final conversation = await ChatConversation.getChatConversation(
    ownerId: order.owner!.id,
    applicantId: order.finalApplicant!.id,
    dealId: order.id,
    type: OrderType.deal.name,
  );
  if (context.mounted) {
    context.loaderOverlay.hide();
    SecurityGuard.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderChatScreen(
          conversationUuid: conversation?.uuid,
          type: OrderType.deal,
          dealId: order.id,
          partner: partner,
          isOwner: isOwner,
        ),
      ),
    );
  }
}

bool isDealOrderAwaitingReview(Order order) {
  final id = order.statusId;
  if (id == null) return false;
  switch (OrderStatus.fromId(id)) {
    case OrderStatus.dealerRate:
    case OrderStatus.doerRating:
      return true;
    default:
      return false;
  }
}

bool isDealOrderDoneAwaitingCounterpartyReview(Order order) {
  final id = order.statusId;
  if (id == null) return false;
  switch (OrderStatus.fromId(id)) {
    case OrderStatus.dealerDone:
    case OrderStatus.doerDone:
      return true;
    default:
      return false;
  }
}

bool canOpenDealPartnerProfile(Order order) {
  return isDealOrderAwaitingReview(order) ||
      isDealOrderDoneAwaitingCounterpartyReview(order);
}

bool isMysteryOrderFinished(MysteryOrder order) {
  final statusId = order.orderStatus;
  if (statusId == null) return false;
  switch (MysteryOrderStatus.fromId(statusId)) {
    case MysteryOrderStatus.complete:
    case MysteryOrderStatus.failed:
    case MysteryOrderStatus.cancel:
      return true;
    default:
      return false;
  }
}

bool isMysteryOrderAwaitingReview(MysteryOrder order) {
  final statusId = order.orderStatus;
  if (statusId == null) return false;
  return MysteryOrderStatus.fromId(statusId) == MysteryOrderStatus.rate;
}

bool canOpenMysteryChat(MysteryOrder order, Partner? partner, {required bool isPublisher}) {
  if (partner == null ||
      isMysteryOrderFinished(order) ||
      isMysteryOrderAwaitingReview(order)) {
    return false;
  }
  final ownerId = isPublisher ? order.owner?.id : partner.id;
  final applicantId = isPublisher ? partner.id : order.applicant?.id;
  return ownerId != null && applicantId != null;
}

bool canOpenMysteryPartnerProfile(MysteryOrder order, Partner? partner) {
  if (partner == null) return false;
  return isMysteryOrderFinished(order) || isMysteryOrderAwaitingReview(order);
}

void openMysteryPartnerProfile(BuildContext context, Partner partner) {
  Navigator.of(context).push(
    MaterialPageRoute(
      builder: (context) => PartnerDetailsScreen(partner: partner),
    ),
  );
}

Future<void> openMysteryChat(
    BuildContext context, {
      required MysteryOrder order,
      required Partner partner,
      required bool isPublisher,
      bool canSend = true,
    }) async {
  final ownerId = isPublisher ? order.owner?.id : partner.id;
  final applicantId = isPublisher ? partner.id : order.applicant?.id;
  if (ownerId == null || applicantId == null) return;

  context.loaderOverlay.show();
  final conversation = await ChatConversation.getChatConversation(
    ownerId: ownerId,
    applicantId: applicantId,
    dealId: order.mysteryId,
    type: OrderType.mystery.name,
  );
  if (context.mounted) {
    context.loaderOverlay.hide();
    SecurityGuard.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrderChatScreen(
          conversationUuid: conversation?.uuid,
          type: OrderType.mystery,
          dealId: order.mysteryId,
          partner: partner,
          isOwner: isPublisher,
          canSend: canSend,
        ),
      ),
    );
  }
}
