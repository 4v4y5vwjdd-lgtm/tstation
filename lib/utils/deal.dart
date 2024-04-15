import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../config/definition.dart';
import '../enums/supported_locale.dart';
import '../l10n/l10n.dart';
import '../models/cancellation.dart';
import '../models/not_completed.dart';
import '../models/order.dart';
import '../models/partner.dart';
import '../models/review.dart';
import '../models/translation.dart';
import '../models/user.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/order/order_screen.dart';
import '../screens/user_profile/deal_record/application_selection/application_selection_screen.dart';
import '../widgets/screen/view_order_screen.dart';
import '../screens/user_profile/deal_record/post_deal_records_screen.dart';
import '../screens/user_profile/deal_record/reply_screen.dart';
import '../screens/user_profile/deal_record/review_screen.dart';
import '../screens/user_profile/deal_record/static_records/cancelled_deal_screen.dart';
import '../screens/user_profile/deal_record/static_records/closed_deal_screen.dart';
import '../screens/user_profile/deal_record/static_records/completed_deal_screen.dart';
import '../screens/user_profile/deal_record/static_records/failed_deal_screen.dart';
import '../screens/user_profile/deal_record/waiting_deal_screen.dart';
import '../styles/color.dart';
import 'dialog.dart';

Future<Widget> pagePresetByStatus({
  required Order order,
  required User user,
  int? cancelId, // from notification screen
  required BuildContext context,
}) async {
  bool isOwner = order.owner?.id == user.id;
  int? statusId = isOwner ? order.statusId : order.acceptStatusId;
  int? cancelId_;
  if (cancelId == null && !isOwner) {
    cancelId_ = order.cancelRecord?.where((e) => e.toString().contains('doer_id: ${user.id}')).firstOrNull?['id'];
  }
  // cancel deal case
  if ((isOwner && order.statusId != 12) || !isOwner || cancelId != null) {
    if (cancelledBefore(order.cancelRecord, user.id, isOwner: isOwner) && (cancelId_ != null || cancelId != null)) {
      context.loaderOverlay.show();
      Cancellation? cancellation = await Cancellation.fetchById(id: (cancelId_ ?? cancelId)!);
      if (context.mounted) context.loaderOverlay.hide();
      return CancelledDealScreen(
        order: order,
        payment: order.payment,
        cancellation: cancellation!,
        proposedByDealer: cancellation.partner.id == order.owner?.id,
      );
    }
  }
  // doer not selected case
  if (order.acceptStatusId != 20 && applied(order.applicantsId, user.id)) {
    if (order.statusId == 15 || order.statusId == 18) {
      return Container();
    } else {
      return ViewOrderScreen(
        enableShare: true,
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
  switch (statusId) {
    case 11:
      return ViewOrderScreen(
        order: order,
        floatingButtonText: Text(
          L10n.of(context)!.edit,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
        ),
        floatingButtonColor: AppColor.secondary,
        floatingButtonAction: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => OrderScreen(
                order: order,
              ),
            ),
          );
        },
        secondaryButtonText: Text(
          L10n.of(context)!.publish,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
        ),
        secondaryButtonColor: AppColor.primary,
        secondaryButtonAction: () async {
          await Order.publishDeal(
            context,
            id: order.id,
            fromCreate: false,
          );
          if (context.mounted) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => const PostDealRecordsScreen(tabIndex: 1),
              ),
            );
          }
        },
      );
    case 12:
      bool applied = order.applicantsId != null && order.applicantsId!.isNotEmpty;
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
                await Order.getDealById(context: context, ids: order.id).then((deal) {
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
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => OrderScreen(
                          order: deal,
                        ),
                      ),
                    );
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
      return ReplyScreen(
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

      Partner doer = order.finalApplicant!;
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return CompletedDealScreen(
        order: order,
        dealer: order.owner!,
        doer: doer,
        payment: order.payment,
        review: review,
        doRecord: false,
      );

    case 19:
      context.loaderOverlay.show();
      Cancellation? cancellation = await Cancellation.fetchById(id: order.cancelId!);
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return CancelledDealScreen(
        order: order,
        payment: order.payment,
        cancellation: cancellation!,
        proposedByDealer: cancellation.partner.id == order.owner?.id,
      );

    case 20:
      bool apply = applied(order.applicantsId, user.id);
      bool cancelledDeal = cannotApply(order.cancelRecord, order.cancelApplicantsId, user.id);
      Widget? page;
      await Order.viewDeal(
        id: order.id,
        context: context,
      ).then((success) {
        if (success) {
          page = ViewOrderScreen(
            order: order,
            floatingButtonColor: !isOwner
                ? apply || cancelledDeal
                    ? AppColor.paragraph.withOpacity(0.2)
                    : AppColor.primary
                : null,
            reportable: true,
            floatingButtonText: !isOwner
                ? apply
                    ? Text(
                        L10n.of(context)!.applied,
                        style: TextStyle(
                          color: AppColor.paragraph.withOpacity(0.5),
                          fontSize: 14,
                        ),
                      )
                    : cancelledDeal
                        ? Text(
                            L10n.of(context)!.cannotApply,
                            style: TextStyle(
                              color: AppColor.paragraph.withOpacity(0.5),
                              fontSize: 14,
                            ),
                          )
                        : Text(
                            L10n.of(context)!.apply,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          )
                : null,
            floatingButtonAction: !isOwner
                ? apply || cancelledDeal
                    ? null
                    : () async {
                        if (!user.isLoggedIn) {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const AuthenticationScreen(),
                            ),
                          );
                          return;
                        }
                        applyConfirmationDialog(
                          context: context,
                          order: order,
                        );
                      }
                : null,
            btnDescription: cancelledDeal ? '*${L10n.of(context)!.cannotApplyTip}' : null,
          );
        }
      });
      return page!;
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
    case 26:
      context.loaderOverlay.show();
      Cancellation? cancellation = await Cancellation.fetchById(id: order.cancelId!);
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return CancelledDealScreen(
        order: order,
        payment: order.payment,
        cancellation: cancellation!,
        proposedByDealer: cancellation.partner.id == order.owner?.id,
      );

    case 28:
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
          isOwner: true,
          notCompleted: notCompleted,
        );
      }

    case 29:
      if (context.mounted) {
        context.loaderOverlay.show();
      }

      Review? review = (await Order.getReview(recipientId: user.id!, dealId: order.id));

      Partner doer = order.finalApplicant!;

      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return CompletedDealScreen(
        order: order,
        doer: doer,
        dealer: order.owner!,
        payment: order.payment,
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
      return ReplyScreen(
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
                if (!user.isLoggedIn) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const AuthenticationScreen(),
                    ),
                  );
                  return;
                }
                applyConfirmationDialog(
                  context: context,
                  order: order,
                );
              },
        btnDescription: cancelledDeal ? '*${L10n.of(context)!.cannotApplyTip}' : null,
      );
  }
  return Container();
}

bool applied(List<Map<String, num>>? applicantsId, int? userId) {
  if (applicantsId == null) {
    return false;
  }

  return applicantsId.any((applicantId) => applicantId.containsValue(userId));
}

bool cannotApply(List<Map<String, dynamic>>? cancelRecord, List<Map<String, num>>? cancelapplicantsId, int? userId) {
  int count = (cancelapplicantsId ?? [])
      .where((cancelapplicantId) => cancelapplicantId.containsKey('id') && cancelapplicantId['id'] == userId)
      .length;
  bool cancelled = cancelledBefore(cancelRecord, userId);
  return count >= 2 || cancelled;
}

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

String displayCountryName(Map<String, dynamic> country) {
  if (AppLocalization.currentLocale != SupportedLocale.en) {
    return Translation.fromFieldName('name', country).get(AppLocalization.currentLocale!);
  } else {
    return country['iso_code'];
  }
}
