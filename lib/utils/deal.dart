import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:intl_phone_field/countries.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:material_dialogs/shared/types.dart';

import '../config/definition.dart';
import '../enums/supported_locale.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/order.dart';
import '../models/partner.dart';
import '../models/payment.dart';
import '../models/review.dart';
import '../models/user.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/order/order_screen.dart';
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
import 'toast.dart';
import 'package:timeago/timeago.dart' as timeago;

Future<Widget> pagePresetByStatus({
  required Order order,
  required User user,
  required bool isCreatedDeals,
  required BuildContext context,
}) async {
  int? statusId = isCreatedDeals ? order.statusId : order.acceptStatusId;
  switch (statusId) {
    case 11:
      return ViewOrderScreen(
        order: order,
        floatingButtonText: Text(
          L10n.of(context)!.edit,
          style: TextStyle(
            color: AppColor.paragraph,
            fontSize: 12,
          ),
        ),
        floatingButtonColor: AppColor.secondary.withOpacity(0.7),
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
            fontSize: 12,
          ),
        ),
        secondaryButtonColor: AppColor.primary.withOpacity(0.7),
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
      return StatefulBuilder(builder: (context, setState) {
        return ViewOrderScreen(
          order: order,
          floatingButtonText: Text(
            applied ? L10n.of(context)!.userCloseDeal : L10n.of(context)!.unpublish,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
          floatingButtonColor: AppColor.paragraph.withOpacity(0.5),
          floatingButtonAction: () async {
            if (applied) {
              final GlobalKey<FormState> formKey = GlobalKey<FormState>();
              final TextEditingController controller = TextEditingController();
              closeDealDialog(
                context: context,
                controller: controller,
                formKey: formKey,
                order: order,
              );
            } else {
              await Order.unpublishDeal(
                context,
                id: order.id,
                fromCreate: false,
              );
              if (context.mounted) {
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (context) => const PostDealRecordsScreen(tabIndex: 0),
                  ),
                );
              }
            }
          },
          secondaryButtonText: applied
              ? Text(
                  '${L10n.of(context)!.view}${L10n.of(context)!.application((order.applicantsId?.length ?? 0) + (order.cancelApplicantsId?.length ?? 0))}',
                  style: TextStyle(
                    color: AppColor.paragraph,
                    fontSize: 12,
                  ),
                )
              : Text(
                  L10n.of(context)!.extraFee.replaceAll(RegExp(r'Task '), ''),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                  ),
                ),
          secondaryButtonAction: applied
              ? () {
                  viewApplicationDialog(
                    context: context,
                    order: order,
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
          secondaryButtonColor: applied ? AppColor.secondary.withOpacity(0.7) : AppColor.primary.withOpacity(0.7),
        );
      });
    case 14:
      context.loaderOverlay.show();
      Payment? payment = await Payment.fetchPaymentDetails(id: order.id);

      Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(id: order.id);

      Partner partner = (await Order.fetchApplicantsData(id: order.id))[0][0];
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return WaitingDealScreen(
        order: order,
        payment: payment,
        replyDetails: replyDetails,
        partner: partner,
        isOwner: true,
      );

    case 15:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      Payment? payment = (await Payment.fetchPaymentDetails(id: order.id));

      Partner partner = (await Order.fetchApplicantsData(id: order.id))[0][0];
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return ReviewScreen(
        order: order,
        partner: partner,
        payment: payment,
        isOwner: true,
      );

    case 16:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(id: order.id);
      Payment? payment;
      Order? cancelledOrder;
      if (replyDetails != null) {
        payment = await Payment.fetchPaymentDetails(id: replyDetails['deal_id']);
        if (context.mounted) {
          cancelledOrder = (await Order.getDealById(context: context, ids: replyDetails['deal_id']));
        }
        Partner partner = (await Order.fetchApplicantsData(id: order.id))[0][0];
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return ReplyScreen(
          order: order,
          partner: partner,
          payment: payment,
          replyDetails: replyDetails,
          cancelledOrder: cancelledOrder,
          isOwner: true,
        );
      }

    case 17:
    case 25:
    case 34:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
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

      Payment? payment = (await Payment.fetchPaymentDetails(id: order.id));

      Review? review = (await Order.getReview(recipientId: user.id!, dealId: order.id));

      Partner dealer = (await Order.fetchOwnerData(id: order.id))[0];
      Partner doer = (await Order.fetchApplicantsData(id: order.id))[0][0];
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return CompletedDealScreen(
        order: order,
        dealer: dealer,
        doer: doer,
        payment: payment,
        review: review,
        doRecord: false,
      );

    case 19:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(id: order.id);
      Payment? payment;
      Order? cancelledOrder;
      if (replyDetails != null) {
        payment = await Payment.fetchPaymentDetails(id: replyDetails['deal_id']);
        if (context.mounted) {
          cancelledOrder = (await Order.getDealById(context: context, ids: replyDetails['deal_id']));
        }
        Partner dealer = (await Order.fetchOwnerData(id: order.id))[0];

        Partner doer = (await Order.fetchApplicantsData(id: order.id))[0][0];
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return CancelledDealScreen(
          order: cancelledOrder,
          payment: payment,
          replyDetails: replyDetails,
          dealer: dealer,
          doer: doer,
          isPost: true,
        );
      }

    case 20:
      return ViewOrderScreen(
        order: order,
        floatingButtonText: Text(
          context.mounted ? L10n.of(context)!.cancelApply : '',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 12,
          ),
        ),
        floatingButtonAction: () {
          Dialogs.materialDialog(
            context: context,
            customViewPosition: CustomViewPosition.BEFORE_ACTION,
            customView: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                children: [
                  Text(
                    L10n.of(context)!.cancelApply,
                    style: TextStyle(
                      color: AppColor.primary,
                      fontSize: 20,
                    ),
                  ),
                  Divider(
                    color: AppColor.secondary,
                    thickness: 2,
                  ),
                  const SizedBox(
                    height: 20,
                  ),
                  Text(
                    L10n.of(context)!.sureCancelApply,
                    style: TextStyle(color: AppColor.paragraph),
                  ),
                  const SizedBox(
                    height: 8,
                  ),
                  Text(
                    '*${L10n.of(context)!.cancelApplyTip}',
                    style: TextStyle(
                      color: AppColor.paragraph.withOpacity(0.7),
                      fontSize: 12,
                      fontStyle: FontStyle.italic,
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.32,
                    height: 35,
                    child: OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        backgroundColor: Colors.transparent,
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        L10n.of(context)!.no,
                        style: TextStyle(
                          color: AppColor.paragraph,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width * 0.32,
                    height: 35,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        elevation: 0,
                        backgroundColor: AppColor.secondary,
                      ),
                      onPressed: () async {
                        await Order.cancelApplication(id: order.id).then((value) {
                          Navigator.of(context).popUntil(
                            (route) => route.isFirst,
                          );
                        });
                      },
                      child: Text(
                        L10n.of(context)!.yes,
                        style: TextStyle(
                          color: AppColor.paragraph,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
        floatingButtonColor: AppColor.primary,
      );
    case 21:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      Payment? payment = await Payment.fetchPaymentDetails(id: order.id);

      Partner partner = (await Order.fetchOwnerData(id: order.id))[0];
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return WaitingDealScreen(
        order: order,
        partner: partner,
        replyDetails: null,
        payment: payment,
        isOwner: false,
      );
    case 22:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      Payment? payment = await Payment.fetchPaymentDetails(id: order.id);

      Partner partner = (await Order.fetchOwnerData(id: order.id))[0];
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return WaitingDealScreen(
        order: order,
        partner: partner,
        replyDetails: null,
        payment: payment,
        isOwner: false,
        enableReminder: true,
      );

    case 23:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      Partner partner = (await Order.fetchOwnerData(id: order.id))[0];
      Payment? payment = (await Payment.fetchPaymentDetails(id: order.id));
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return ReviewScreen(
        order: order,
        partner: partner,
        isOwner: false,
        payment: payment,
      );
    case 26:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(id: order.id);
      Payment? payment;
      Order? cancelledOrder;
      if (replyDetails != null) {
        payment = await Payment.fetchPaymentDetails(id: replyDetails['deal_id']);
        if (context.mounted) {
          cancelledOrder = (await Order.getDealById(context: context, ids: replyDetails['deal_id']));
        }
        Partner dealer = (await Order.fetchOwnerData(id: order.id))[0];

        Partner doer = (await Order.fetchApplicantsData(id: order.id))[0][0];
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return CancelledDealScreen(
          order: cancelledOrder,
          payment: payment,
          replyDetails: replyDetails,
          dealer: dealer,
          doer: doer,
          isPost: false,
        );
      }

    case 28:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(id: order.id);
      Payment? payment;
      if (replyDetails != null) {
        payment = await Payment.fetchPaymentDetails(id: replyDetails['deal_id']);

        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return FailedDealScreen(
          order: order,
          payment: payment,
          isOwner: true,
          replyDetails: replyDetails,
        );
      }

    case 29:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      Payment? payment = (await Payment.fetchPaymentDetails(id: order.id));

      Review? review = (await Order.getReview(recipientId: user.id!, dealId: order.id));

      Partner dealer = (await Order.fetchOwnerData(id: order.id))[0];
      Partner doer = (await Order.fetchApplicantsData(id: order.id))[0][0];

      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return CompletedDealScreen(
        order: order,
        doer: doer,
        dealer: dealer,
        payment: payment,
        review: review,
        doRecord: true,
      );

    case 30:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(id: order.id);
      Payment? payment;
      if (replyDetails != null) {
        payment = await Payment.fetchPaymentDetails(id: replyDetails['deal_id']);

        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return FailedDealScreen(
          order: order,
          payment: payment,
          isOwner: false,
          replyDetails: replyDetails,
        );
      }

    case 32:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(id: order.id);
      Payment? payment;
      Order? cancelledOrder;
      if (replyDetails != null) {
        payment = await Payment.fetchPaymentDetails(id: replyDetails['deal_id']);
        if (context.mounted) {
          cancelledOrder =
              order.statusId == 19 ? (await Order.getDealById(context: context, ids: replyDetails['deal_id'])) : null;
        }
        Partner partner = (await Order.fetchOwnerData(id: order.id))[0];
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return ReplyScreen(
          order: order,
          partner: partner,
          payment: payment,
          replyDetails: replyDetails,
          cancelledOrder: cancelledOrder,
          isOwner: false,
        );
      }

    case 35:
    case 36:
      return ViewOrderScreen(
        order: order,
      );
    default:
      final User user = GetIt.instance.get<User>();
      bool apply = isApplying(
        order.applicantsId,
        user.id,
      );
      bool cancelledDeal = isCancelledDeal(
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
                  fontSize: 12,
                ),
              )
            : cancelledDeal
                ? Text(
                    L10n.of(context)!.cannotApply,
                    style: TextStyle(
                      color: AppColor.paragraph.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  )
                : Text(
                    L10n.of(context)!.apply,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                    ),
                  ),
        floatingButtonAction: apply || cancelledDeal
            ? null
            : () async {
                if (!user.isLoggedIn) {
                  AppToast.warn(L10n.of(context)!.notLoggedIn);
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

bool isApplying(List<Map<String, num>>? applicantsId, int? userId) {
  if (applicantsId == null) {
    return false;
  }

  return applicantsId.any((applicantId) => applicantId.containsValue(userId));
}

bool isCancelledDeal(List<Map<String, num>>? cancelapplicantsId, int? userId) {
  if (cancelapplicantsId == null) {
    return false;
  }

  int count = cancelapplicantsId
      .where((cancelapplicantId) => cancelapplicantId.containsKey('id') && cancelapplicantId['id'] == userId)
      .length;
  return count >= 2;
}

String displayCountryName(Country country, {bool code = false}) {
  switch (Localizations.localeOf(navigatorKey.currentContext!).toString()) {
    case 'zh_HK':
      return country.nameTranslations['yue']!;
    case 'zh':
      String name = country.nameTranslations['zh'] ?? '';
      if (country.dialCode == '852') {
        // Remove `中国` and `特别行政区`
        int startIndex = country.nameTranslations['zh']!.indexOf('香港');
        if (startIndex != -1) {
          int endIndex = startIndex + 2;
          name = country.nameTranslations['zh']!.substring(startIndex, endIndex);
        }
      }
      return name;
    case 'en':
      return code ? country.code : country.name;
    default:
      return code ? country.code : country.name;
  }
}

String timeAgoDisplay(DateTime time) {
  return DateTime.now().difference(time) >= const Duration(days: 7)
      ? DateFormat('yyyy-MM-dd').format(time)
      : timeago.format(
          time,
          locale: AppLocalization.currentLocale == SupportedLocale.en
              ? 'en'
              : AppLocalization.currentLocale == SupportedLocale.zhCn
                  ? 'zh_CN'
                  : 'zh',
        );
}
