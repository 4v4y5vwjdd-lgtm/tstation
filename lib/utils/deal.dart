import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:material_dialogs/shared/types.dart';

import '../l10n/l10n.dart';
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
            fontSize: 13,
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
            fontSize: 13,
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
              fontSize: 13,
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
                    fontSize: 13,
                  ),
                )
              : Text(
                  L10n.of(context)!.extraFee.replaceAll(RegExp(r'Task '), ''),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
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
      Payment? payment = await Payment.fetchPaymentDetails(context, id: order.id);
      if (context.mounted) {
        Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(context, id: order.id);
        if (context.mounted) {
          Partner partner = (await Order.fetchApplicantsData(context, id: order.id))[0][0];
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
        }
      }
    case 15:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      if (context.mounted) {
        Payment? payment = (await Payment.fetchPaymentDetails(context, id: order.id));
        if (context.mounted) {
          Partner partner = (await Order.fetchApplicantsData(context, id: order.id))[0][0];
          if (context.mounted) {
            context.loaderOverlay.hide();
          }
          return ReviewScreen(
            order: order,
            partner: partner,
            payment: payment,
            isOwner: true,
          );
        }
      }
    case 16:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      if (context.mounted) {
        Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(context, id: order.id);
        Payment? payment;
        Order? cancelledOrder;
        if (replyDetails != null) {
          if (context.mounted) {
            payment = await Payment.fetchPaymentDetails(context, id: replyDetails['deal_id']);
            if (context.mounted) {
              cancelledOrder = (await Order.getDealById(context, ids: replyDetails['deal_id']));
            }
            if (context.mounted) {
              Partner partner = (await Order.fetchApplicantsData(context, id: order.id))[0][0];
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
          }
        }
      }
    case 17:
    case 25:
    case 34:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      if (context.mounted) {
        Map<String, dynamic>? declinedDetails = await Order.getDeclinedDetails(context, id: order.id);
        if (context.mounted) {
          context.loaderOverlay.hide();
        }
        return ClosedDealScreen(
          order: order,
          declinedDetails: declinedDetails,
        );
      }
    case 18:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      if (context.mounted) {
        Payment? payment = (await Payment.fetchPaymentDetails(context, id: order.id));
        if (context.mounted) {
          Review? review = (await Order.getReview(context, userId: user.id!, dealId: order.id));
          if (context.mounted) {
            Partner partner = (await Order.fetchApplicantsData(context, id: order.id))[0][0];
            if (context.mounted) {
              context.loaderOverlay.hide();
            }
            return CompletedDealScreen(
              order: order,
              partner: partner,
              payment: payment,
              review: review,
            );
          }
        }
      }
    case 19:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      if (context.mounted) {
        Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(context, id: order.id);
        Payment? payment;
        Order? cancelledOrder;
        if (replyDetails != null) {
          if (context.mounted) {
            payment = await Payment.fetchPaymentDetails(context, id: replyDetails['deal_id']);
            if (context.mounted) {
              cancelledOrder = (await Order.getDealById(context, ids: replyDetails['deal_id']));
            }
            if (context.mounted) {
              Partner dealer = (await Order.fetchOwnerData(context, id: order.id))[0];
              if (context.mounted) {
                Partner doer = (await Order.fetchApplicantsData(context, id: order.id))[0][0];
                if (context.mounted) {
                  context.loaderOverlay.hide();
                }
                return CancelledDealScreen(
                  order: cancelledOrder,
                  payment: payment,
                  replyDetails: replyDetails,
                  dealer: dealer,
                  doer: doer,
                );
              }
            }
          }
        }
      }
    case 20:
      return ViewOrderScreen(
        order: order,
        floatingButtonText: Text(
          context.mounted ? L10n.of(context)!.cancelApply : '',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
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
                        await Order.cancelApplication(context, id: order.id).then((value) {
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
      if (context.mounted) {
        Payment? payment = await Payment.fetchPaymentDetails(context, id: order.id);
        if (context.mounted) {
          Partner partner = (await Order.fetchOwnerData(context, id: order.id))[0];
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
        }
      }
    case 22:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      if (context.mounted) {
        Payment? payment = await Payment.fetchPaymentDetails(context, id: order.id);
        if (context.mounted) {
          Partner partner = (await Order.fetchOwnerData(context, id: order.id))[0];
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
        }
      }
    case 23:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      if (context.mounted) {
        Partner partner = (await Order.fetchOwnerData(context, id: order.id))[0];
        if (context.mounted) {
          Payment? payment = (await Payment.fetchPaymentDetails(context, id: order.id));
          if (context.mounted) {
            context.loaderOverlay.hide();
          }
          return ReviewScreen(
            order: order,
            partner: partner,
            isOwner: false,
            payment: payment,
          );
        }
      }
    case 26:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      if (context.mounted) {
        Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(context, id: order.id);
        Payment? payment;
        Order? cancelledOrder;
        if (replyDetails != null) {
          if (context.mounted) {
            payment = await Payment.fetchPaymentDetails(context, id: replyDetails['deal_id']);
            if (context.mounted) {
              cancelledOrder = (await Order.getDealById(context, ids: replyDetails['deal_id']));
            }
            if (context.mounted) {
              Partner dealer = (await Order.fetchOwnerData(context, id: order.id))[0];
              if (context.mounted) {
                Partner doer = (await Order.fetchApplicantsData(context, id: order.id))[0][0];
                if (context.mounted) {
                  context.loaderOverlay.hide();
                }
                return CancelledDealScreen(
                  order: cancelledOrder,
                  payment: payment,
                  replyDetails: replyDetails,
                  dealer: dealer,
                  doer: doer,
                );
              }
            }
          }
        }
      }
    case 28:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      if (context.mounted) {
        Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(context, id: order.id);
        Payment? payment;
        if (replyDetails != null) {
          if (context.mounted) {
            payment = await Payment.fetchPaymentDetails(context, id: replyDetails['deal_id']);
          }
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
      }
    case 29:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      if (context.mounted) {
        Payment? payment = (await Payment.fetchPaymentDetails(context, id: order.id));
        if (context.mounted) {
          Review? review = (await Order.getReview(context, userId: user.id!, dealId: order.id));
          if (context.mounted) {
            Partner partner = (await Order.fetchOwnerData(context, id: order.id))[0];
            if (context.mounted) {
              context.loaderOverlay.hide();
            }
            return CompletedDealScreen(
              order: order,
              partner: partner,
              payment: payment,
              review: review,
            );
          }
        }
      }
    case 30:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      if (context.mounted) {
        Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(context, id: order.id);
        Payment? payment;
        if (replyDetails != null) {
          if (context.mounted) {
            payment = await Payment.fetchPaymentDetails(context, id: replyDetails['deal_id']);
          }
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
      }
    case 32:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      if (context.mounted) {
        Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(context, id: order.id);
        Payment? payment;
        Order? cancelledOrder;
        if (replyDetails != null) {
          if (context.mounted) {
            payment = await Payment.fetchPaymentDetails(context, id: replyDetails['deal_id']);
            if (context.mounted) {
              cancelledOrder =
                  order.statusId == 19 ? (await Order.getDealById(context, ids: replyDetails['deal_id'])) : null;
            }
            if (context.mounted) {
              Partner partner = (await Order.fetchOwnerData(context, id: order.id))[0];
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
          }
        }
      }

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
                  fontSize: 13,
                ),
              )
            : cancelledDeal
                ? Text(
                    L10n.of(context)!.cannotApply,
                    style: TextStyle(
                      color: AppColor.paragraph.withOpacity(0.7),
                      fontSize: 13,
                    ),
                  )
                : Text(
                    L10n.of(context)!.apply,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 13,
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

// TODO
Map<String, dynamic> categoryToMap(String input) {
  // Extracting category and subcategory IDs
  List<String> ids = [];
  RegExp idRegex = RegExp(r'id:\s(\d+)');
  idRegex.allMatches(input).forEach((match) {
    ids.add(match.group(1)!);
  });

  // Creating the desired map
  Map<String, List<int>> transformedMap = {
    'main_category': [],
    'sub_category': [],
  };

  for (var id in ids) {
    if (input.contains('MainCategory') && input.contains('id: $id')) {
      transformedMap['main_category']!.add(int.parse(id));
    } else if (input.contains('SubCategory') && input.contains('id: $id')) {
      transformedMap['sub_category']!.add(int.parse(id));
    }
  }
  return transformedMap;
}
