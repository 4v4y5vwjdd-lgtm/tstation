import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:material_dialogs/shared/types.dart';

import '../config/definition.dart';
import '../enums/supported_locale.dart';
import '../l10n/l10n.dart';
import '../models/order.dart';
import '../models/partner.dart';
import '../models/payment.dart';
import '../models/review.dart';
import '../models/user.dart';
import '../screens/order/order_screen.dart';
import '../widgets/screen/view_order_screen.dart';
import '../screens/user_profile/deal_record/all_record_screen.dart';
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
import 'misc.dart';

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
          style: const TextStyle(color: Colors.white),
        ),
        secondaryButtonColor: AppColor.primary.withOpacity(0.7),
        secondaryButtonAction: () async {
          await Order.publishDeal(id: order.id);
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
            applied ? '關閉任務' : '取消刊登',
            style: const TextStyle(
              color: Colors.white,
            ),
          ),
          floatingButtonColor: AppColor.error.withOpacity(0.9),
          floatingButtonAction: () async {
            if (applied) {
              String? errorMsg;
              final GlobalKey formKey = GlobalKey<FormState>();
              final TextEditingController controller = TextEditingController();
              passwordDialog(
                context: context,
                title: '關閉任務',
                titleStyle: const TextStyle(
                  color: Colors.black,
                  fontSize: 17,
                ),
                controller: controller,
                formKey: formKey as GlobalKey<FormState>,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return '密碼不得爲空';
                  }
                  if (errorMsg != null) {
                    return errorMsg;
                  }
                  return null;
                },
                mainButton: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    elevation: 0,
                    backgroundColor: AppColor.error,
                  ),
                  onPressed: () async {
                    errorMsg = null;
                    closeKeyboard();
                    if (!((formKey.currentState as FormState).validate())) {
                      return;
                    }
                    await Order.closeDeal(
                      id: order.id,
                      password: controller.text,
                    ).then((value) {
                      Navigator.of(context).pop();
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => const AllRecordScreen(
                            isCreatedDeals: true,
                          ),
                        ),
                      );
                    }).catchError((error) {
                      setState(() {
                        errorMsg = error.toString().replaceFirst('Exception: ', '');
                      });
                      (formKey.currentState as FormState).validate();
                    });
                  },
                  child: Text(
                    L10n.of(context)!.confirm,
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                  ),
                ),
              );
            } else {
              await Order.unpublishDeal(id: order.id);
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
                  '查看${(order.applicantsId?.length ?? 0) + (order.cancelApplicantsId?.length ?? 0)}個申請',
                  style: TextStyle(color: AppColor.paragraph),
                )
              : const Text(
                  '任務費加碼',
                  style: TextStyle(color: Colors.white),
                ),
          secondaryButtonAction: applied
              ? () {
                  viewApplicationDialog(
                    order: order,
                    context: context,
                  );
                }
              : () {
                  // Apply page bottom modal
                  showPriceUpdateModal(
                    order: order,
                    originalPrice: order.price,
                    formKey: GlobalKey<FormState>(),
                    context: context,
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
        cancelledOrder = (await Order.getDealById(id: replyDetails['deal_id']));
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
    case 17:
    case 25:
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
      Review? review = (await Order.getReview(userId: user.id!, dealId: order.id));
      Partner partner = (await Order.fetchApplicantsData(id: order.id))[0][0];
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return CompletedDealScreen(
        order: order,
        partner: partner,
        payment: payment,
        review: review,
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
        cancelledOrder = (await Order.getDealById(id: replyDetails['deal_id']));
      }
      Partner dealer = (await Order.fetchOwnerData(id: order.id))[0];
      Partner doer = (await Order.fetchApplicantsData(id: order.id))[0][0];
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return CancelledDealScreen(
        order: cancelledOrder,
        payment: payment,
        replyDetails: replyDetails ?? {},
        dealer: dealer,
        doer: doer,
      );
    case 20:
      return ViewOrderScreen(
        order: order,
        floatingButtonText: Text(
          context.mounted ? L10n.of(context)!.cancelApply : '',
          style: const TextStyle(color: Colors.white),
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
                    style: const TextStyle(
                      color: AppColor.primary,
                      fontSize: 20,
                    ),
                  ),
                  const Divider(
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
        cancelledOrder = (await Order.getDealById(id: replyDetails['deal_id']));
      }
      Partner dealer = (await Order.fetchOwnerData(id: order.id))[0];
      Partner doer = (await Order.fetchApplicantsData(id: order.id))[0][0];
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return CancelledDealScreen(
        order: cancelledOrder,
        payment: payment,
        replyDetails: replyDetails ?? {},
        dealer: dealer,
        doer: doer,
      );
    case 28:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(id: order.id);
      Payment? payment;
      if (replyDetails != null) {
        payment = await Payment.fetchPaymentDetails(id: replyDetails['deal_id']);
      }
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return FailedDealScreen(
        order: order,
        payment: payment,
        isOwner: true,
        replyDetails: replyDetails ?? {},
      );
    case 29:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      Payment? payment = (await Payment.fetchPaymentDetails(id: order.id));
      Review? review = (await Order.getReview(userId: user.id!, dealId: order.id));
      Partner partner = (await Order.fetchOwnerData(id: order.id))[0];
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return CompletedDealScreen(
        order: order,
        partner: partner,
        payment: payment,
        review: review,
      );
    case 30:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(id: order.id);
      Payment? payment;
      if (replyDetails != null) {
        payment = await Payment.fetchPaymentDetails(id: replyDetails['deal_id']);
      }
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
      return FailedDealScreen(
        order: order,
        payment: payment,
        isOwner: false,
        replyDetails: replyDetails ?? {},
      );
    case 32:
      if (context.mounted) {
        context.loaderOverlay.show();
      }
      Map<String, dynamic>? replyDetails = await Order.getDealReplyDetails(id: order.id);
      Payment? payment;
      Order? cancelledOrder;
      if (replyDetails != null) {
        payment = await Payment.fetchPaymentDetails(id: replyDetails['deal_id']);
        cancelledOrder = order.statusId == 19 ? (await Order.getDealById(id: replyDetails['deal_id'])) : null;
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
    default:
      return Container();
  }
}

Future<String> getApproxLocByLang(Order order, BuildContext context) async {
  if (order.address == null) {
    return L10n.of(context)!.anyLocation;
  } else {
    final address = await order.address?.getApproximateAddress();
    final languageVariants = {
      SupportedLocale.en: [address?.name.en, address?.name.zhHk, address?.name.zhCn],
      SupportedLocale.zhCn: [address?.name.zhCn, address?.name.zhHk, address?.name.en],
      SupportedLocale.zhHk: [address?.name.zhHk, address?.name.zhCn, address?.name.en],
    };
    return languageVariants[AppLocalization.currentLocale]!.firstWhere((variant) => variant != null)!;
  }
}

// TODO: fix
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
