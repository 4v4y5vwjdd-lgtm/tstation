import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:app_settings/app_settings.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:material_dialogs/shared/types.dart';
import 'package:slider_captcha/slider_captcha.dart';

import '../../../models/order.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../config/definition.dart';
import '../enums/mystery_order_status.dart';
import '../enums/supported_locale.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/app_language.dart';
import '../models/cancellation.dart';
import '../models/mystery_deal.dart';
import '../models/mystery_not_complete.dart';
import '../models/mystery_order.dart';
import '../models/mystery_payment.dart';
import '../models/not_completed.dart';
import '../models/partner.dart';
import '../models/payment.dart';
import '../models/refund.dart';
import '../models/search_query.dart';
import '../models/translation.dart';
import '../models/user.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/idle_goods_screen/idle_goods_main_screen.dart';
import '../screens/order/apis/mystery_api.dart';
import '../screens/order/apis/mystery_debate_api.dart';
import '../screens/order/apis/mystery_order_api.dart';
import '../screens/search/search_result_screen.dart';
import '../screens/user_profile/deal_record/all_record_screen.dart';
import '../screens/user_profile/deal_record/application_selection/application_selection_screen.dart';
import '../screens/user_profile/deal_record/cancel_deal_screen.dart';
import '../screens/user_profile/deal_record/do_deal_records_screen.dart';
import '../screens/user_profile/deal_record/do_mystery_screen.dart';
import '../screens/user_profile/deal_record/not_complete_screen.dart';
import '../screens/user_profile/deal_record/post_deal_records_screen.dart';
import '../screens/user_profile/deal_record/post_mystery_screen.dart';
import '../screens/jury/jury_dispute_entry.dart';
import '../screens/user_profile/deal_record/reply_screen.dart';
import '../screens/user_profile/deal_record/review_screen.dart';
import '../screens/user_profile/deal_record/static_records/cancelled_deal_screen.dart';
import '../screens/user_profile/deal_record/static_records/closed_deal_screen.dart';
import '../screens/user_profile/deal_record/static_records/failed_deal_screen.dart';
import '../screens/user_profile/deal_record/waiting_deal_screen.dart';
import '../screens/user_profile/mystery_deal_record/cancel_mystery_screen.dart';
import '../screens/user_profile/mystery_deal_record/failed_mystery_screen.dart';
import '../screens/user_profile/mystery_deal_record/mystery_all_record.dart';
import '../screens/user_profile/mystery_deal_record/mystery_failed_order_screen.dart';
import '../screens/user_profile/mystery_deal_record/mystery_not_complete_screen.dart';
import '../screens/user_profile/mystery_deal_record/mystery_reply_screen.dart';
import '../screens/user_profile/mystery_deal_record/waiting_mystery_screen.dart';
import '../services/api.dart';
import '../services/local_storage.dart';
import '../styles/color.dart';
import '../widgets/navigation.dart';
import '../widgets/payment_selection_sheet.dart';
import '../widgets/screen/view_order_screen.dart';

import 'common.dart';
import 'location.dart';
import 'payment_handler.dart';

/// 接任务流程中任意弹窗关闭时回调（用于订单详情页恢复接任务按钮可点）
VoidCallback? _onApplyFlowDialogDismissed;

void registerApplyFlowDialogDismissed(VoidCallback? cb) {
  _onApplyFlowDialogDismissed = cb;
}

/// Dialogs / modals used in this project

void genericDialog({
  required BuildContext context,
  required String title,
  required String msg,
  String? buttonText,
  Function()? onDismissed,
}) {
  Dialogs.materialDialog(
    context: context,
    title: title,
    msg: msg,
    msgAlign: TextAlign.center,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    actions: [
      ElevatedButton(
        onPressed: () {
          Navigator.of(navigatorKey.currentContext!).pop();
          onDismissed?.call();
        },
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppColor.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
          ),
          padding: EdgeInsets.zero,
          fixedSize: const Size(75, 5),
        ),
        child: Text(
          buttonText ?? L10n.of(context)!.close,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
          ),
        ),
      ),
    ],
  );
}

/// 極速變現說明彈窗
void showInstantCashInfoDialog(BuildContext context) {
  final l10n = L10n.of(context)!;
  final descriptionStyle = TextStyle(
    fontSize: 16,
    height: 1.5,
    color: AppColor.title,
  );
  final instructionStyle = TextStyle(
    fontSize: 16,
    height: 1.45,
    color: AppColor.secondary,
  );
  final examplesStyle = TextStyle(
    fontSize: 12,
    height: 1.45,
    color: AppColor.paragraph,
  );

  showDialog<void>(
    context: context,
    builder: (context) {
      final maxBodyHeight = MediaQuery.sizeOf(context).height * 0.28;
      return AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Text(
          l10n.instantCashDialogTitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w600,
            color: AppColor.title,
          ),
        ),
        content: ConstrainedBox(
          constraints: BoxConstraints(maxHeight: maxBodyHeight),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l10n.instantCashDialogDescription, style: descriptionStyle),
                const SizedBox(height: 12),
                Text(l10n.instantCashDialogInstruction, style: instructionStyle),
                const SizedBox(height: 14),
                Text(
                  l10n.instantCashDialogExamplesLabel,
                  style: instructionStyle.copyWith(
                    fontWeight: FontWeight.w500,
                    color: AppColor.title,
                    fontSize: 13,
                  ),
                ),
                for (final line in l10n.instantCashDialogExamples.split('\n'))
                  if (line.trim().isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Text(
                        '-${line.trim()}',
                        style: examplesStyle,
                      ),
                    ),
              ],
            ),
          ),
        ),
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          SizedBox(
            width: MediaQuery.sizeOf(context).width * 0.62,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColor.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              child: Text(
                l10n.confirm,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ],
      );
    },
  );
}

Future<void> twoBtnDialog({
  required BuildContext context,
  required String title,
  required String msg,
  String? submitText,
  String? buttonText,
  Function()? onDismissed,
  Function()? onSubmit,
}) async{
  await Dialogs.materialDialog(
    context: context,
    title: title,
    msg: msg,
    msgAlign: TextAlign.center,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    actions: [
      SizedBox(
        width: MediaQuery.of(context).size.width * 0.32,
        height: 35,
        child: ElevatedButton(
          onPressed: () {
            Navigator.of(navigatorKey.currentContext!).pop();
            onDismissed?.call();
          },
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: AppColor.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
            padding: EdgeInsets.zero,
            fixedSize: const Size(75, 5),
          ),
          child: Text(
            buttonText ?? L10n.of(context)!.close,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ),
      ),
      SizedBox(
        width: MediaQuery.of(context).size.width * 0.32,
        height: 35,
        child: ElevatedButton(
          onPressed: () async {
            onSubmit?.call();
          },
          style: ElevatedButton.styleFrom(
            elevation: 0,
            backgroundColor: AppColor.primary,
          ),
          child: Text(
            submitText ?? L10n.of(context)!.submit,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
            ),
          ),
        ),
      ),
    ],
  );
}

void showPriceUpdateDialog(
    {required num originalPrice,
      required GlobalKey<FormState> formKey,
      required BuildContext context,
      required TextEditingController priceController,
      required VoidCallback onCancel,
      required VoidCallback onConfirm}) async {
  final minimumPrice = num.parse(Global.settings['minimum_price']);
  num price = originalPrice;
  priceController.clear();
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(8),
        topRight: Radius.circular(8),
      ),
    ),
    isScrollControlled: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: SizedBox(
            height: MediaQuery.of(context).size.width * 0.7,
            child: Column(
              children: [
                const SizedBox(
                  height: 15,
                ),
                Text(
                  L10n.of(context)!.extraFee,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Text(
                  L10n.of(context)!.hkd,
                  style: TextStyle(
                    color: AppColor.paragraph,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Text(
                  '${getCurrencySymbol()}${price.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: AppColor.paragraph,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(
                  height: 15,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.85,
                  child: Form(
                    key: formKey,
                    child: TextFormField(
                      validator: (value) {
                        if (value == null || value == '0' || value.isEmpty) {
                          return L10n.of(context)!.priceLimit(minimumPrice);
                        }
                        final extra = double.tryParse(value);
                        if (extra == null) {
                          return L10n.of(context)!.inputNumber;
                        }
                        final total = originalPrice + extra;
                        if (total > DealPriceLimits.maxHkd) {
                          return L10n.of(context)!
                              .dealPriceTooHigh(DealPriceLimits.maxHkdDisplay);
                        }
                        return null;
                      },
                      controller: priceController,
                      onChanged: (value) {
                        setState(() {
                          price =
                              originalPrice + (double.tryParse(value) ?? 0.0);
                        });
                      },
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        hintText: L10n.of(context)!.enterFee,
                        hintStyle: TextStyle(
                          color: AppColor.paragraph,
                          fontSize: 15,
                        ),
                        contentPadding:
                        const EdgeInsets.symmetric(horizontal: 8),
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        labelText: L10n.of(context)!.extraFeeAmount,
                        labelStyle: TextStyle(
                          color: AppColor.primary,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 15,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize:
                        Size(MediaQuery.of(context).size.width * 0.42, 40),
                        backgroundColor: Colors.transparent,
                        foregroundColor: AppColor.paragraph,
                      ),
                      onPressed: onCancel,
                      child: Text(
                        L10n.of(context)!.cancel,
                        style: TextStyle(
                          color: AppColor.paragraph,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize:
                        Size(MediaQuery.of(context).size.width * 0.42, 40),
                        elevation: 0,
                        backgroundColor: AppColor.primary,
                      ),
                      onPressed: onConfirm,
                      child: Text(
                        L10n.of(context)!.confirm,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

void showPriceUpdateModal({
  required Order order,
  required num originalPrice,
  required GlobalKey<FormState> formKey,
  required BuildContext context,
}) async {
  final minimumPrice = num.parse(Global.settings['minimum_price']);
  num price = originalPrice;
  final TextEditingController priceController = TextEditingController();
  priceController.clear();
  showModalBottomSheet(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.only(
        topLeft: Radius.circular(8),
        topRight: Radius.circular(8),
      ),
    ),
    isScrollControlled: true,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets,
          child: SizedBox(
            height: MediaQuery.of(context).size.width * 0.7,
            child: Column(
              children: [
                const SizedBox(
                  height: 15,
                ),
                Text(
                  L10n.of(context)!.extraFee,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Text(
                  L10n.of(context)!.hkd,
                  style: TextStyle(
                    color: AppColor.paragraph,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Text(
                  '${getCurrencySymbol()}${price.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: AppColor.paragraph,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(
                  height: 15,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.85,
                  child: Form(
                    key: formKey,
                    child: TextFormField(
                      validator: (value) {
                        if (value == null || value == '0' || value.isEmpty) {
                          return L10n.of(context)!.priceLimit(minimumPrice);
                        }
                        final extra = double.tryParse(value);
                        if (extra == null) {
                          return L10n.of(context)!.inputNumber;
                        }
                        final total = originalPrice + extra;
                        if (total > DealPriceLimits.maxHkd) {
                          return L10n.of(context)!
                              .dealPriceTooHigh(DealPriceLimits.maxHkdDisplay);
                        }
                        return null;
                      },
                      controller: priceController,
                      onChanged: (value) {
                        setState(() {
                          price =
                              originalPrice + (double.tryParse(value) ?? 0.0);
                        });
                      },
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        hintText: L10n.of(context)!.enterFee,
                        hintStyle: TextStyle(
                          color: AppColor.paragraph,
                          fontSize: 15,
                        ),
                        contentPadding:
                        const EdgeInsets.symmetric(horizontal: 8),
                        floatingLabelBehavior: FloatingLabelBehavior.always,
                        labelText: L10n.of(context)!.extraFeeAmount,
                        labelStyle: TextStyle(
                          color: AppColor.primary,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 15,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        minimumSize:
                        Size(MediaQuery.of(context).size.width * 0.42, 40),
                        backgroundColor: Colors.transparent,
                        foregroundColor: AppColor.paragraph,
                      ),
                      onPressed: () {
                        closeKeyboard();
                        Navigator.of(context).pop();
                      },
                      child: Text(
                        L10n.of(context)!.cancel,
                        style: TextStyle(
                          color: AppColor.paragraph,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 10,
                    ),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        minimumSize:
                        Size(MediaQuery.of(context).size.width * 0.42, 40),
                        elevation: 0,
                        backgroundColor: AppColor.primary,
                      ),
                      onPressed: () async {
                        closeKeyboard();
                        if (!(formKey.currentState as FormState).validate()) {
                          return;
                        }
                        context.loaderOverlay.show();
                        await Order.getDealById(context: context, ids: order.id)
                            .then((deal) async {
                          if ((deal as Order).applicantsId?.isEmpty ?? true) {
                            await Order.priceUpdate(
                                id: order.id, price: price as double);
                            if (context.mounted) {
                              context.loaderOverlay.hide();
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (context) =>
                                  const PostDealRecordsScreen(tabIndex: 1),
                                ),
                              );
                            }
                          } else {
                            genericDialog(
                              context: context,
                              title: L10n.of(context)!.cantEdit,
                              msg: L10n.of(context)!.userApplying,
                              buttonText: L10n.of(context)!.checkNow,
                              onDismissed: () async {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        ApplicationSelectionScreen(order: deal),
                                  ),
                                );
                              },
                            );
                            context.loaderOverlay.hide();
                          }
                        });
                      },
                      child: Text(
                        L10n.of(context)!.confirm,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    ),
  );
}

void Function()? showCloseDialog({
  required BuildContext context,
  required MysteryDeal order,
  required GlobalKey<FormState> formKey,
  required TextEditingController controller,
}) {
  String? errorMsg;
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.closeItem,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msg: '*${L10n.of(context)!.closeItemTip}',
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    customViewPosition: CustomViewPosition.BEFORE_ACTION,
    customView: Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return L10n.of(context)!.pwdEmpty;
                }
                if (errorMsg != null) {
                  return errorMsg;
                }
                return null;
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                contentPadding: const EdgeInsets.only(
                  left: 12,
                ),
                floatingLabelBehavior: FloatingLabelBehavior.always,
                labelText: L10n.of(context)!.enterPwd,
                labelStyle: TextStyle(
                  fontSize: 20,
                  color: AppColor.primary,
                ),
                errorStyle: const TextStyle(
                  fontSize: 12,
                ),
              ),
              obscureText: true,
              style: const TextStyle(
                fontSize: 15,
              ),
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
                foregroundColor: AppColor.paragraph,
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                L10n.of(context)!.close,
                style: TextStyle(
                  color: AppColor.paragraph,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          StatefulBuilder(
            builder: (context, setState) {
              return SizedBox(
                width: MediaQuery.of(context).size.width * 0.32,
                height: 35,
                child: ElevatedButton(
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
                    await MysteryApi()
                        .closeDeal(
                      id: order.id,
                      password: controller.text,
                    )
                        .then((value) {
                      Navigator.of(context).pop();
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => MysteryAllRecord(),
                        ),
                      );
                    }).catchError((error) {
                      setState(() {
                        errorMsg =
                            error.toString().replaceFirst('Exception: ', '');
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
            },
          ),
        ],
      ),
    ],
  );
  return null;
}

void Function()? closeDealDialog({
  required BuildContext context,
  required Order order,
  required GlobalKey<FormState> formKey,
  required TextEditingController controller,
}) {
  String? errorMsg;
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.userCloseDeal,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msg: '*${L10n.of(context)!.closeDealTip}',
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    customViewPosition: CustomViewPosition.BEFORE_ACTION,
    customView: Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return L10n.of(context)!.pwdEmpty;
                }
                if (errorMsg != null) {
                  return errorMsg;
                }
                return null;
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                contentPadding: const EdgeInsets.only(
                  left: 12,
                ),
                floatingLabelBehavior: FloatingLabelBehavior.always,
                labelText: L10n.of(context)!.enterPwd,
                labelStyle: TextStyle(
                  fontSize: 20,
                  color: AppColor.primary,
                ),
                errorStyle: const TextStyle(
                  fontSize: 12,
                ),
              ),
              obscureText: true,
              style: const TextStyle(
                fontSize: 15,
              ),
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
                foregroundColor: AppColor.paragraph,
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                L10n.of(context)!.close,
                style: TextStyle(
                  color: AppColor.paragraph,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          StatefulBuilder(
            builder: (context, setState) {
              return SizedBox(
                width: MediaQuery.of(context).size.width * 0.32,
                height: 35,
                child: ElevatedButton(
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
                            isPost: true,
                          ),
                        ),
                      );
                    }).catchError((error) {
                      setState(() {
                        errorMsg =
                            error.toString().replaceFirst('Exception: ', '');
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
            },
          ),
        ],
      ),
    ],
  );
  return null;
}

void Function()? finishDealDialog({
  required BuildContext context,
  required Order order,
  required Partner partner,
  required GlobalKey<FormState> formKey,
  required TextEditingController controller,
}) {
  String? errorMsg;
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.completeDeal,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    customViewPosition: CustomViewPosition.BEFORE_ACTION,
    customView: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return L10n.of(context)!.pwdEmpty;
                }
                if (errorMsg != null) {
                  return errorMsg;
                }
                return null;
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                contentPadding: const EdgeInsets.only(
                  left: 12,
                ),
                floatingLabelBehavior: FloatingLabelBehavior.always,
                labelText: L10n.of(context)!.enterPwd,
                labelStyle: TextStyle(
                  fontSize: 20,
                  color: AppColor.primary,
                ),
                errorStyle: const TextStyle(
                  fontSize: 12,
                ),
              ),
              obscureText: true,
              style: const TextStyle(
                fontSize: 15,
              ),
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
                foregroundColor: AppColor.paragraph,
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                L10n.of(context)!.close,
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
                errorMsg = null;
                closeKeyboard();
                if (!((formKey.currentState as FormState).validate())) {
                  return;
                }
                context.loaderOverlay.show();
                await Order.getDealById(
                    context: context, ids: order.id, cancelled: true)
                    .then(
                      (deal) async {
                    if ((deal as Order).acceptStatusId == null) {
                      Cancellation? cancellation =
                      await Cancellation.fetchById(id: deal.cancelId!);
                      if (!context.mounted) return;
                      context.loaderOverlay.hide();
                      Navigator.of(context).pop();
                      // Order cancelled -> accept status set to null
                      genericDialog(
                        context: context,
                        title: L10n.of(context)!.cannotFinishDeal,
                        msg: L10n.of(context)!.doerCancelled,
                        buttonText: L10n.of(context)!.checkNow,
                        onDismissed: () async {
                          Payment? payment = await Payment.fetchPaymentDetails(
                            dealId: order.id,
                            doerId: cancellation!.cancelUser.id,
                          );
                          if (!context.mounted) return;
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => CancelledDealScreen(
                                order: deal,
                                payment: payment,
                                userId: deal.owner!.id,
                                cancellation: cancellation,
                                onWillPop: () {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                      const PostDealRecordsScreen(
                                          tabIndex: 1),
                                    ),
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      );
                    } else {
                      if (!context.mounted) return;
                      context.loaderOverlay.hide();
                      await Order.finishDeal(
                        id: deal.id,
                        password: controller.text,
                      ).then((newDeal) async {
                        if (!context.mounted) return;
                        Navigator.of(context).pop();
                        Order orderForReview = (newDeal ?? deal) as Order;
                        final dynamic fetched = await Order.getDealById(
                          context: context,
                          ids: deal.id,
                        );
                        if (!context.mounted) return;
                        if (fetched is Order) {
                          orderForReview = fetched;
                        }
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => ReviewScreen(
                              order: orderForReview,
                              partner: partner,
                              payment: orderForReview.payment ?? deal.payment,
                              isOwner: true,
                            ),
                          ),
                        );
                        context.loaderOverlay.hide();
                      }).catchError((e) {
                        context.loaderOverlay.hide();
                        errorMsg =
                            e.toString().replaceAll(RegExp(r'Exception: '), '');
                        (formKey.currentState as FormState).validate();
                      });
                    }
                  },
                );
              },
              child: Text(
                L10n.of(context)!.confirm,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
  return null;
}

/// 弹窗：标题「此任务要在范围内才可申请」，内容「您還有 xxx Km進入範圍」+ 提示（格式与 genericDialog 一致，按钮为「关闭」；提示句用小号字）
/// [onDismissed] 可选；勿在此弹窗关闭时恢复接任务按钮（仍超出范围时应保持置灰，由订单页定时检测进范围后再亮起）。
void showKmToEnterRangeStaticDialog(BuildContext context, String km,
    {VoidCallback? onDismissed}) {
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.apply800Alert,
    customViewPosition: CustomViewPosition.BEFORE_ACTION,
    customView: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Text(
            L10n.of(context)!.kmToEnterRange(km),
            style: TextStyle(color: AppColor.paragraph),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),
          Text(
            L10n.of(context)!.kmToEnterRangeHint,
            style: TextStyle(color: AppColor.paragraph, fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    ),
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    actions: [
      ElevatedButton(
        onPressed: () => Navigator.of(navigatorKey.currentContext!).pop(),
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppColor.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
          ),
          padding: EdgeInsets.zero,
          fixedSize: const Size(75, 5),
        ),
        child: Text(
          L10n.of(context)!.close,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
          ),
        ),
      ),
    ],
  ).then((_) => onDismissed?.call());
}

void applyConfirmationDialog({
  required BuildContext context,
  required Order order,
  SearchQuery? query,
}) async {
  double? myLat;
  double? myLng;

  if (order.address != null && order.address?.radius != 0) {
    context.loaderOverlay.show();
    try {
      Position? position = await getCurrentPosition();
      myLat = position?.latitude;
      myLng = position?.longitude;
    } on LocationServiceDisabledException {
      if (context.mounted) {
        locationServiceDisabledDialog(context,
            onDismissed: () => _onApplyFlowDialogDismissed?.call())
            .then((_) => _onApplyFlowDialogDismissed?.call());
      }
    } catch (e) {
      if (!context.mounted) return;
      context.loaderOverlay.hide();
      Dialogs.materialDialog(
        context: context,
        title: L10n.of(context)!.turnOnLocation,
        msg: L10n.of(context)!.withinCircle,
        titleStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        msgStyle: TextStyle(
          color: AppColor.paragraph,
        ),
        actions: [
          ElevatedButton(
            onPressed: () {
              _onApplyFlowDialogDismissed?.call();
              Navigator.of(context).pop();
            },
            style: ElevatedButton.styleFrom(
              elevation: 0,
              backgroundColor: AppColor.primary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(5),
              ),
              padding: EdgeInsets.zero,
              fixedSize: const Size(75, 5),
            ),
            child: Text(
              L10n.of(context)!.back,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ).then((_) => _onApplyFlowDialogDismissed?.call());
    }
    final radiusMeters = order.address!.radius ?? 0;
    final inRange = isWithinOrderApplyRange(
      userLat: myLat!,
      userLng: myLng!,
      orderLat: order.address!.latitude!,
      orderLng: order.address!.longitude!,
      radiusMeters: radiusMeters,
    );
    if (!inRange) {
      if (context.mounted) {
        context.loaderOverlay.hide();
        showKmToEnterRangeStaticDialog(
          context,
          kmRemainingToEnterOrderRange(
            userLat: myLat!,
            userLng: myLng!,
            orderLat: order.address!.latitude!,
            orderLng: order.address!.longitude!,
            radiusMeters: radiusMeters,
          ),
        );
      }
    } else {
      if (context.mounted) {
        context.loaderOverlay.hide();
        Dialogs.materialDialog(
          context: context,
          titleStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
          msgStyle: TextStyle(
            color: AppColor.paragraph,
          ),
          title: L10n.of(context)!.apply,
          msg: L10n.of(context)!.sureApply,
          msgAlign: TextAlign.center,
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
                      foregroundColor: AppColor.paragraph,
                    ),
                    onPressed: () {
                      _onApplyFlowDialogDismissed?.call();
                      Navigator.of(context).pop();
                    },
                    child: Text(
                      L10n.of(context)!.close,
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
                      context.loaderOverlay.show();
                      await Order.getDealById(
                        context: context,
                        ids: order.id,
                      ).then((deal) async {
                        context.loaderOverlay.hide();
                        if (Global.dealUpdateTime != null &&
                            ((deal as Order).updateTime)
                                .isAfter(Global.dealUpdateTime!)) {
                          genericDialog(
                            context: context,
                            title: L10n.of(context)!.newVersionDeal,
                            msg: L10n.of(context)!.dealerEdited,
                            buttonText: L10n.of(context)!.refresh,
                            onDismissed: () {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) => DealAppLayout(
                                    lastIndex: Global.lastIndex,
                                    index: query != null ? 1 : 0,
                                    sortingOptions: query?.sortingOptions,
                                  ),
                                ),
                                    (route) => false,
                              );
                              if (query != null) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => SearchResultScreen(
                                      query: query,
                                    ),
                                  ),
                                );
                              }
                              context.loaderOverlay.show();
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ViewOrderScreen(
                                    order: deal,
                                    floatingButtonColor: AppColor.primary,
                                    reportable: true,
                                    floatingButtonText: Text(
                                      L10n.of(context)!.apply,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                      ),
                                    ),
                                    floatingButtonAction: () async {
                                      if (!GetIt.instance
                                          .get<User>()
                                          .isLoggedIn) {
                                        AppToast.warn(
                                            L10n.of(context)!.notLoggedIn);
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                            const AuthenticationScreen(),
                                          ),
                                        );
                                        return;
                                      }
                                      applyConfirmationDialog(
                                        context: context,
                                        order: deal,
                                      );
                                    },
                                  ),
                                ),
                              );
                            },
                          );
                        } else if (deal.statusId != 12) {
                          genericDialog(
                            context: context,
                            title: L10n.of(context)!.cannotApply,
                            msg: L10n.of(context)!.dealInactive,
                            buttonText: L10n.of(context)!.back,
                            onDismissed: () {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) => DealAppLayout(
                                    lastIndex: Global.lastIndex,
                                    index: query != null ? 1 : 0,
                                    sortingOptions: query?.sortingOptions,
                                  ),
                                ),
                                    (route) => false,
                              );
                              if (query != null) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => SearchResultScreen(
                                      query: query,
                                    ),
                                  ),
                                );
                              }
                            },
                          );
                        } else {
                          await Order.applyDeal(
                            id: order.id,
                            context: context,
                            query: query,
                          ).then((success) {
                            if (success) {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) =>
                                  const DealAppLayout(index: 0),
                                ),
                                    (route) => false,
                              );
                            }
                            context.loaderOverlay.hide();
                          });
                        }
                      });
                    },
                    child: Text(
                      L10n.of(context)!.yes,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ).then((_) => _onApplyFlowDialogDismissed?.call());
      }
    }
  } else {
    if (context.mounted) {
      Dialogs.materialDialog(
        context: context,
        titleStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        msgStyle: TextStyle(
          color: AppColor.paragraph,
        ),
        title: L10n.of(context)!.apply,
        msg: L10n.of(context)!.sureApply,
        msgAlign: TextAlign.center,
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
                    foregroundColor: AppColor.paragraph,
                  ),
                  onPressed: () {
                    _onApplyFlowDialogDismissed?.call();
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    L10n.of(context)!.cancel,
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
                    context.loaderOverlay.show();
                    await Order.getDealById(
                      context: context,
                      ids: order.id,
                    ).then((deal) async {
                      context.loaderOverlay.hide();
                      if (Global.dealUpdateTime != null &&
                          ((deal as Order).updateTime)
                              .isAfter(Global.dealUpdateTime!)) {
                        genericDialog(
                          context: context,
                          title: L10n.of(context)!.newVersionDeal,
                          msg: L10n.of(context)!.dealerEdited,
                          buttonText: L10n.of(context)!.refresh,
                          onDismissed: () {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) => DealAppLayout(
                                  lastIndex: Global.lastIndex,
                                  index: query != null ? 1 : 0,
                                  sortingOptions: query?.sortingOptions,
                                ),
                              ),
                                  (route) => false,
                            );
                            if (query != null) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => SearchResultScreen(
                                    query: query,
                                  ),
                                ),
                              );
                            }
                            context.loaderOverlay.show();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ViewOrderScreen(
                                  order: deal,
                                  floatingButtonColor: AppColor.primary,
                                  reportable: true,
                                  floatingButtonText: Text(
                                    L10n.of(context)!.apply,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                  floatingButtonAction: () async {
                                    if (!GetIt.instance
                                        .get<User>()
                                        .isLoggedIn) {
                                      AppToast.warn(
                                          L10n.of(context)!.notLoggedIn);
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) =>
                                          const AuthenticationScreen(),
                                        ),
                                      );
                                      return;
                                    }
                                    applyConfirmationDialog(
                                      context: context,
                                      order: deal,
                                    );
                                  },
                                ),
                              ),
                            );
                          },
                        );
                      } else if (deal.statusId != 12) {
                        genericDialog(
                          context: context,
                          title: L10n.of(context)!.cannotApply,
                          msg: L10n.of(context)!.dealInactive,
                          buttonText: L10n.of(context)!.back,
                          onDismissed: () {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) => DealAppLayout(
                                  lastIndex: Global.lastIndex,
                                  index: query != null ? 1 : 0,
                                  sortingOptions: query?.sortingOptions,
                                ),
                              ),
                                  (route) => false,
                            );
                            if (query != null) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => SearchResultScreen(
                                    query: query,
                                  ),
                                ),
                              );
                            }
                          },
                        );
                      } else {
                        await Order.applyDeal(
                          id: order.id,
                          context: context,
                          query: query,
                        ).then((success) {
                          if (success) {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) =>
                                const DealAppLayout(index: 0),
                              ),
                                  (route) => false,
                            );
                          }
                          context.loaderOverlay.hide();
                        });
                      }
                    });
                  },
                  child: Text(
                    L10n.of(context)!.confirm,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ).then((_) => _onApplyFlowDialogDismissed?.call());
    }
  }
}

// 删除弹窗
void deleteDealsDialog(
    {required BuildContext context,
      required VoidCallback cannelPressed, // 取消事件
      required VoidCallback confirmPressed, // 确认事件
      String? title,
      String? msg}) {
  Dialogs.materialDialog(
    context: context,
    title: title ?? L10n.of(context)!.deleteDeal,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    msg: msg ?? L10n.of(context)!.sureDelete,
    msgAlign: TextAlign.center,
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
                foregroundColor: AppColor.paragraph,
              ),
              onPressed: cannelPressed,
              child: Text(
                L10n.of(context)!.cancel,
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
                backgroundColor: AppColor.error,
              ),
              onPressed: confirmPressed,
              child: Text(
                L10n.of(context)!.confirm,
                style: const TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

void deleteDealDialog({
  required Order order,
  required BuildContext context,
}) {
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.deleteDeal,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    msg: L10n.of(context)!.sureDelete,
    msgAlign: TextAlign.center,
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
                foregroundColor: AppColor.paragraph,
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                L10n.of(context)!.cancel,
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
                backgroundColor: AppColor.error,
              ),
              onPressed: () async {
                await Order.delete(
                  id: order.id,
                ).then((value) {
                  Navigator.of(context).pop();
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => const PostDealRecordsScreen(
                        tabIndex: 0,
                      ),
                    ),
                  );
                });
              },
              child: Text(
                L10n.of(context)!.confirm,
                style: const TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

void showUnpublishDealDialog({
  required MysteryDeal deal,
  required BuildContext context,
}) {
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.unpublish,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    msg:
    '${L10n.of(context)!.sureUnpublish}\n${L10n.of(context)!.sureUnpublish2}',
    msgAlign: TextAlign.center,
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
                foregroundColor: AppColor.paragraph,
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                L10n.of(context)!.cancel,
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
                backgroundColor: AppColor.error,
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                await MysteryApi()
                    .unpublishDeal(
                  context,
                  id: deal.id,
                )
                    .then((success) {
                  if (success) {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) =>
                        const PostMysteryScreen(tabIndex: 0),
                      ),
                    );
                  } else {
                    // TODO 取消失败
                  }
                });
              },
              child: Text(
                L10n.of(context)!.confirm,
                style: const TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

void unpublishDealDialog({
  required Order order,
  required BuildContext context,
}) {
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.unpublish,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    msg: L10n.of(context)!.sureUnpublish,
    msgAlign: TextAlign.center,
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
                foregroundColor: AppColor.paragraph,
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                L10n.of(context)!.cancel,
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
                backgroundColor: AppColor.error,
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                await Order.unpublishDeal(
                  context,
                  id: order.id,
                  fromCreate: false,
                ).then((success) {
                  if (success) {
                    Navigator.of(context).pushReplacement(
                      MaterialPageRoute(
                        builder: (context) =>
                        const PostDealRecordsScreen(tabIndex: 0),
                      ),
                    );
                  } else {
                    genericDialog(
                      context: context,
                      title: L10n.of(context)!.cantEdit,
                      msg: L10n.of(context)!.userApplying,
                      buttonText: L10n.of(context)!.checkNow,
                      onDismissed: () async {
                        await Order.getDealById(context: context, ids: order.id)
                            .then((newOrder) {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (context) =>
                                  ApplicationSelectionScreen(order: newOrder),
                            ),
                          );
                        });
                      },
                    );
                  }
                });
              },
              child: Text(
                L10n.of(context)!.confirm,
                style: const TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

void dealDisputeDialog({
  required Order order,
  required Partner partner,
  required bool isOwner,
  required bool notComplete,
  required BuildContext context,
}) {
  final User user = GetIt.instance.get<User>();
  Dialogs.materialDialog(
    context: context,
    title: (notComplete && isOwner)
        ? '${L10n.of(context)!.propose}${L10n.of(context)!.notComplete}'
        : L10n.of(context)!.proposeCancelDeal,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msg: (notComplete && isOwner)
        ? L10n.of(context)!.sureNotComplete
        : '${L10n.of(context)!.cancelDealConfirm}\n${L10n.of(context)!.cancelDealRecordTip}',
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    msgAlign: TextAlign.center,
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
                foregroundColor: AppColor.paragraph,
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                L10n.of(context)!.cancel,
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
                backgroundColor: AppColor.error,
              ),
              onPressed: () async {
                if (context.mounted) {
                  Navigator.of(context).pop();
                  await Order.getDealById(context: context, ids: order.id)
                      .then((deal) {
                    if ((deal as Order).acceptStatusId == 23 &&
                        deal.statusId == 15) {
                      genericDialog(
                        context: context,
                        title: L10n.of(context)!.cannotCancel,
                        msg: L10n.of(context)!.dealerConfirmed,
                        buttonText: isOwner
                            ? L10n.of(context)!.checkNow
                            : L10n.of(context)!.goToReview,
                        onDismissed: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (context) => ReviewScreen(
                                order: deal,
                                partner: partner,
                                payment: deal.payment,
                                isOwner: isOwner,
                              ),
                            ),
                          );
                        },
                      );
                    } else if (!notComplete &&
                        isOwner &&
                        deal.acceptStatusId == 22) {
                      genericDialog(
                        context: context,
                        title: L10n.of(context)!.cannotCancel,
                        msg: L10n.of(context)!.doerFinished,
                        buttonText: isOwner
                            ? L10n.of(context)!.checkNow
                            : L10n.of(context)!.goToReview,
                        onDismissed: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (context) => WaitingDealScreen(
                                order: deal,
                                partner: partner,
                                isOwner: isOwner,
                                payment: deal.payment,
                              ),
                            ),
                          );
                        },
                      );
                    } else if (deal.acceptStatusId == null ||
                        deal.acceptStatusId == 25) {
                      genericDialog(
                        context: context,
                        title: L10n.of(context)!.cannotCancel,
                        msg: L10n.of(context)!.partnerCancelled,
                        buttonText: L10n.of(context)!.checkNow,
                        onDismissed: () async {
                          await Order.getDealById(
                              context: context, ids: deal.id)
                              .then((newOrder) async {
                            Cancellation? cancellation =
                            await Cancellation.fetchById(
                                id: (newOrder as Order)
                                    .cancelRecord!
                                    .last['id']);
                            Payment? payment =
                            await Payment.fetchPaymentDetails(
                              dealId: newOrder.id,
                              doerId: user.id == newOrder.owner?.id
                                  ? cancellation!.cancelUser.id
                                  : cancellation!.partner.id,
                            );
                            if (!context.mounted) return;
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (context) => CancelledDealScreen(
                                  order: newOrder,
                                  payment: payment,
                                  cancellation: cancellation,
                                  userId: user.id!,
                                  onWillPop: () {
                                    Navigator.of(context).pushAndRemoveUntil(
                                      MaterialPageRoute(
                                        builder: (context) =>
                                        const DealAppLayout(index: 4),
                                      ),
                                          (route) => false,
                                    );
                                  },
                                ),
                              ),
                            );
                          });
                        },
                      );
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => (notComplete && isOwner)
                              ? NotCompleteScreen(
                            order: deal,
                            partner: partner,
                            payment: deal.payment,
                          )
                              : CancelDealScreen(
                            order: deal,
                            isOwner: isOwner,
                            partner: partner,
                          ),
                        ),
                      );
                    }
                  });
                }
              },
              child: Text(
                L10n.of(context)!.confirm,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

/// 陪審相關確認彈窗。
Future<bool> _showJuryMaterialConfirmDialog(
    BuildContext context, {
      required String title,
      required String msg,
      required String confirmLabel,
    }) async {
  final l = L10n.of(context)!;
  var confirmed = false;
  await Dialogs.materialDialog(
    context: context,
    onClose: (dynamic value) {
      confirmed = value == true;
    },
    title: title,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msg: msg,
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    msgAlign: TextAlign.center,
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
                foregroundColor: AppColor.paragraph,
              ),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                l.cancel,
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
                backgroundColor: AppColor.primary,
              ),
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(
                confirmLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
  return confirmed;
}

Future<bool> showNotCompleteRejectConfirmDialog(BuildContext context) {
  final l = L10n.of(context)!;
  return _showJuryMaterialConfirmDialog(
    context,
    title: l.reject,
    msg: l.rejectNotCompleteConfirmMsg,
    confirmLabel: l.submit,
  );
}

Future<bool> showJuryInviteAcceptConfirmDialog(BuildContext context) {
  final l = L10n.of(context)!;
  return _showJuryMaterialConfirmDialog(
    context,
    title: l.juryInviteAcceptConfirmTitle,
    msg: l.juryInviteAcceptConfirmMsg,
    confirmLabel: l.confirm,
  );
}

Future<bool> showJuryInviteDeclineConfirmDialog(BuildContext context) {
  final l = L10n.of(context)!;
  return _showJuryMaterialConfirmDialog(
    context,
    title: l.juryInviteDeclineConfirmTitle,
    msg: l.juryInviteDeclineConfirmMsg,
    confirmLabel: l.confirm,
  );
}

/// 可選填補充說明；確認回傳 trimmed 字串（可為空），取消回傳 null。
Future<String?> _showJurySupplementMaterialDialog(
    BuildContext context, {
      required String title,
      String? msg,
    }) {
  final l = L10n.of(context)!;
  return showDialog<String>(
    context: context,
    barrierDismissible: true,
    builder: (dialogContext) => _JurySupplementDialog(
      title: title,
      msg: msg,
      hintText: l.juryPartyConsentAcceptSupplementHint,
      cancelLabel: l.cancel,
      confirmLabel: l.confirm,
    ),
  );
}

class _JurySupplementDialog extends StatefulWidget {
  const _JurySupplementDialog({
    required this.title,
    required this.hintText,
    required this.cancelLabel,
    required this.confirmLabel,
    this.msg,
  });

  final String title;
  final String? msg;
  final String hintText;
  final String cancelLabel;
  final String confirmLabel;

  @override
  State<_JurySupplementDialog> createState() => _JurySupplementDialogState();
}

class _JurySupplementDialogState extends State<_JurySupplementDialog> {
  late final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      backgroundColor: const Color(0xfffefefe),
      title: Text(
        widget.title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        textAlign: TextAlign.center,
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.msg != null) ...[
              Text(
                widget.msg!,
                style: TextStyle(color: AppColor.paragraph),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _controller,
              maxLength: 500,
              maxLines: 4,
              keyboardType: TextInputType.multiline,
              decoration: InputDecoration(
                hintText: widget.hintText,
                hintStyle: TextStyle(
                  fontSize: 14,
                  color: AppColor.paragraph.withOpacity(0.85),
                ),
                counterStyle: TextStyle(color: AppColor.paragraph, fontSize: 12),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
                contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              ),
              style: const TextStyle(fontSize: 14),
            ),
          ],
        ),
      ),
      actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      actions: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            SizedBox(
              width: MediaQuery.sizeOf(context).width * 0.32,
              height: 35,
              child: OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  foregroundColor: AppColor.paragraph,
                ),
                onPressed: () => Navigator.of(context).pop(),
                child: Text(
                  widget.cancelLabel,
                  style: TextStyle(color: AppColor.paragraph, fontSize: 14),
                ),
              ),
            ),
            SizedBox(
              width: MediaQuery.sizeOf(context).width * 0.32,
              height: 35,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: AppColor.primary,
                ),
                onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
                child: Text(
                  widget.confirmLabel,
                  style: const TextStyle(color: Colors.white, fontSize: 14),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// 申請陪審裁決確認；可選填補充證明（最多 500 字）。取消回傳 null。
Future<String?> showJuryDisputeConfirmDialog(BuildContext context) {
  final l = L10n.of(context)!;
  return _showJurySupplementMaterialDialog(
    context,
    title: l.juryDisputeConfirmTitle,
    msg: l.juryDisputeConfirmMsg,
  );
}

/// 陪審員提交投票前確認。
Future<bool> showJuryVoteConfirmDialog(
    BuildContext context, String partyLabel) {
  final l = L10n.of(context)!;
  return _showJuryMaterialConfirmDialog(
    context,
    title: l.juryVoteConfirmTitle,
    msg: l.juryVoteConfirmBody(partyLabel),
    confirmLabel: l.juryVoteConfirmButton,
  );
}

/// 陪審介入確認頁：點「不接受」後之後果說明（取消 / 確認）。
Future<bool> showJuryPartyConsentDeclineConfirmDialog(
    BuildContext context, {
      required String title,
      required String message,
    }) {
  final l = L10n.of(context)!;
  return _showJuryMaterialConfirmDialog(
    context,
    title: title,
    msg: message,
    confirmLabel: l.confirm,
  );
}

/// 陪審介入確認頁：點「接受」後確認；可選填補充證明（最多 500 字）。取消回傳 null。
Future<String?> showJuryPartyConsentAcceptConfirmDialog(BuildContext context) {
  final l = L10n.of(context)!;
  return _showJurySupplementMaterialDialog(
    context,
    title: l.juryPartyConsentAcceptDialogTitle,
  );
}

Future<void> mysteryDisputeProceedAfterConfirm(
    BuildContext context, {
      required MysteryOrder order,
      required Partner partner,
      required bool isOwner,
      required bool notComplete,
      /// 若调用方刚拉过最新订单，可传入以避免重复请求（须与 [order] 为同一笔）。
      MysteryOrder? alreadyRefreshedOrder,
    }) async {
  final newOrder = alreadyRefreshedOrder ??
      await MysteryOrderApi.getOrderById(orderId: order.id);
  if (!context.mounted) return;
  if (newOrder.orderStatus == MysteryOrderStatus.rate.id) {
    genericDialog(
      context: context,
      title: L10n.of(context)!.cannotCancel,
      msg: L10n.of(context)!.dealerConfirmed,
      buttonText: isOwner ? L10n.of(context)!.checkNow : L10n.of(context)!.goToReview,
      onDismissed: () {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) =>
            isOwner ? PostMysteryScreen(tabIndex: 3) : DoMysteryScreen(tabIndex: 3),
          ),
        );
      },
    );
  } else if (newOrder.orderStatus == MysteryOrderStatus.confirm.id) {
    genericDialog(
      context: context,
      title: L10n.of(context)!.cannotCancel,
      msg: L10n.of(context)!.doerFinished,
      buttonText: isOwner ? L10n.of(context)!.checkNow : L10n.of(context)!.goToReview,
      onDismissed: () async {
        final payment = await MysteryPayment.fetchPaymentDetails(orderId: newOrder.id);
        if (!context.mounted) return;
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => WaitingMysteryScreen(
              order: newOrder,
              partner: partner,
              isApplicant: !isOwner,
              payment: payment,
            ),
          ),
        );
      },
    );
  } else if (newOrder.orderStatus == MysteryOrderStatus.cancel.id) {
    // TODO 已取消界面
  } else {
    if ((notComplete && isOwner)) {
      final res = await Future.wait([
        MysteryApi.getDealById(id: newOrder.mysteryId),
        MysteryPayment.fetchPaymentDetails(orderId: newOrder.id)
      ]);
      final deal = res[0] as MysteryDeal;
      final payment = res[1] as MysteryPayment;
      if (context.mounted) {
        Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => MysteryNotCompleteScreen(
                deal: deal, order: newOrder, payment: payment)));
      }
    } else {
      if (isOwner && newOrder.isMystery) {
        if (!context.mounted) return;
        showPaymentVerifyDialog(
          context: context,
          title: L10n.of(context)!.mysterySellerUnableToComplete,
          message: L10n.of(context)!.mysterySellerVoluntaryFailConfirm,
          onVerified: (_) async {
            if (!context.mounted) return;
            context.loaderOverlay.show();
            try {
              final updated = await MysteryOrderApi.cancelOrder(
                orderId: newOrder.id,
                comment: null,
                reasonId: '[]',
              );
              if (!context.mounted) return;
              final pay = await MysteryPayment.fetchPaymentDetails(orderId: updated.id);
              final notCompleteDebate = await MysteryDebateApi.getDebate(orderId: updated.id);
              if (!context.mounted) return;
              final orderForFailed = updated.fillMissingFrom(newOrder).fillMissingFrom(order);
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => FailedMysteryScreen(
                    order: orderForFailed,
                    isOwner: true,
                    payment: pay,
                    notCompleted: notCompleteDebate,
                  ),
                ),
              );
            } catch (e) {
              if (context.mounted) {
                AppToast.alert(e.toString());
              }
            } finally {
              if (context.mounted) {
                context.loaderOverlay.hide();
              }
            }
          },
        );
      } else {
        final payment = await MysteryPayment.fetchPaymentDetails(orderId: newOrder.id);
        if (!context.mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => CancelMysteryScreen(
              order: newOrder,
              isOwner: isOwner,
              partner: partner,
              payment: payment,
            ),
          ),
        );
      }
    }
  }
}

// 处理盲盒提出取消
Future<void> mysteryDisputeDialog({
  required MysteryOrder order,
  required Partner partner,
  required bool isOwner,
  required bool notComplete,
  required BuildContext context,
  /// 仅盲盒发单方直进密码流程时使用：与 [order] 相同、且已由上层刚 [getOrderById]。
  MysteryOrder? alreadyRefreshedOrder,
}) async {
  // 盲盒發單方：跳過「取消 / 確定」雙按鈕，直接進輸密碼（說明併入密碼彈窗）
  if (isOwner && order.isMystery && !notComplete) {
    if (!context.mounted) return;
    await mysteryDisputeProceedAfterConfirm(
      context,
      order: order,
      partner: partner,
      isOwner: isOwner,
      notComplete: notComplete,
      alreadyRefreshedOrder: alreadyRefreshedOrder,
    );
    return;
  }

  Dialogs.materialDialog(
    context: context,
    title: (notComplete && isOwner)
        ? '${L10n.of(context)!.propose}${L10n.of(context)!.notComplete}'
        : L10n.of(context)!.proposeCancelDeal,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msg: (notComplete && isOwner)
        ? L10n.of(context)!.sureNotComplete
        : (order.isMystery && isOwner)
        ? L10n.of(context)!.mysterySellerVoluntaryFailConfirm
        : '${L10n.of(context)!.cancelDealConfirm}\n${L10n.of(context)!.cancelDealRecordTip}',
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    msgAlign: TextAlign.center,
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
                foregroundColor: AppColor.paragraph,
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                L10n.of(context)!.cancel,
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
                backgroundColor: AppColor.error,
              ),
              onPressed: () async {
                if (context.mounted) {
                  Navigator.of(context).pop();
                  await mysteryDisputeProceedAfterConfirm(
                    context,
                    order: order,
                    partner: partner,
                    isOwner: isOwner,
                    notComplete: notComplete,
                  );
                }
              },
              child: Text(
                L10n.of(context)!.confirm,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

void showNoInternetDialog({
  Function()? action,
  required BuildContext context,
}) {
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.noConnection,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msg: L10n.of(context)!.connectToInternet,
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    msgAlign: TextAlign.center,
    barrierDismissible: false,
    actions: [
      ElevatedButton(
        onPressed: () async {
          context.loaderOverlay.show();
          // This timer is for checking connectivity repeatedly until available / no connection after 15 seconds
          Timer.periodic(const Duration(seconds: 1), (timer) async {
            if (timer.tick == 15) {
              AppToast.alert(L10n.of(context)!.failToConnect);
              timer.cancel();
              context.loaderOverlay.hide();
            } else {
              List<ConnectivityResult> res =
              await Connectivity().checkConnectivity();
              if (!res.contains(ConnectivityResult.none) && context.mounted) {
                timer.cancel(); // Stop the timer if connection is available
                if (action != null) {
                  action.call();
                } else {
                  Navigator.of(context).pop();
                }
                context.loaderOverlay.hide();
              }
            }
          });
        },
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: AppColor.primary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(5),
          ),
          padding: EdgeInsets.zero,
          fixedSize: const Size(75, 5),
        ),
        child: Text(
          L10n.of(context)!.retry,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
          ),
        ),
      ),
    ],
  );
}

void languageSwitch(
    BuildContext context, {
      void Function(BuildContext context)? afterLocaleChanged,
    }) {
  LocalStorage lstorage = GetIt.instance.get<LocalStorage>();
  Dialogs.materialDialog(
      context: context,
      dialogShape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      title: L10n.of(context)!.langSetting,
      titleStyle: TextStyle(
        color: AppColor.primary,
        fontSize: 18,
      ),
      customViewPosition: CustomViewPosition.BEFORE_ACTION,
      customView: FutureBuilder(
          future: AppLanguage.fetchLanguages(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16.0),
                child: Center(child: CircularProgressIndicator()),
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(L10n.of(context)!.currentlyNoRecord),
              );
            }

            final visibleLanguages =
            snapshot.data!.where((lang) => lang.status == 1).toList();

            if (visibleLanguages.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(L10n.of(context)!.currentlyNoRecord),
              );
            }

            List<Widget> items = [];
            for (int i = 0; i < visibleLanguages.length; i++) {
              final lang = visibleLanguages[i];
              Locale locale = localeFromLocal(normalizeLocaleCode(lang.locale))!;
              final support =
              SupportedLocale.values.firstWhere((l) => l.locale == locale, orElse: () => AppLocalization.currentLocale!,);
              bool isSelected = support == AppLocalization.currentLocale;
              items.add(Divider(color: AppColor.paragraph, height: 0));
              items.add(
                TextButton(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          lang.name,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        if (isSelected)
                          Icon(
                            Icons.check,
                            color: AppColor.primary,
                          ),
                      ],
                    ),
                  ),
                  onPressed: () {
                    DealApp.setLocale(context, locale);
                    WidgetsBinding.instance.addPostFrameCallback((_) {
                      AppLocalization.currentLocale =
                          AppLocalization.getCurrentLocale(context);
                    });
                    lstorage.write(key: 'lang', value: lang.locale);
                    User.updateLocale(parseLocale(lang.locale));
                    if (afterLocaleChanged != null) {
                      afterLocaleChanged(context);
                    } else {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (context) => const DealAppLayout(index: 0),
                        ),
                            (route) => false,
                      );
                    }
                  },
                ),
              );
              items.add(Divider(color: AppColor.paragraph, height: 0));
            }
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: items,
            );
          }));
}

void countrySwitch(BuildContext context) {
  LocalStorage lstorage = GetIt.instance.get<LocalStorage>();
  Dialogs.materialDialog(
    context: context,
    dialogShape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(8),
    ),
    title: L10n.of(context)!.selectLocation,
    titleStyle: TextStyle(
      color: AppColor.primary,
      fontSize: 18,
    ),
    customViewPosition: CustomViewPosition.BEFORE_ACTION,
    customView: ListView.builder(
      shrinkWrap: true,
      itemCount: AppLocalization.countries!.length,
      itemBuilder: (context, index) {
        return Column(
          children: [
            Divider(
              color: AppColor.paragraph,
              height: 0,
            ),
            TextButton(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      Translation.fromFieldName(
                          'name', AppLocalization.countries![index])
                          .get(AppLocalization.currentLocale!),
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    if (AppLocalization.currentCountryCode ==
                        AppLocalization.countries![index]['code'])
                      Icon(
                        Icons.check,
                        color: AppColor.primary,
                      ),
                  ],
                ),
              ),
              onPressed: () {
                lstorage.write(
                    key: 'country',
                    value: AppLocalization.countries![index]['code']!);
                AppLocalization.currentCountryCode =
                AppLocalization.countries![index]['code'];
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => const DealAppLayout(index: 0),
                  ),
                      (route) => false,
                );
              },
            ),
          ],
        );
      },
    ),
  );
}

void cancelApplyDialog({
  required BuildContext context,
  required Order order,
}) {
  final User user = GetIt.instance.get<User>();
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.cancelApply,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    msg:
    '${L10n.of(context)!.sureCancelApply}\n*${L10n.of(context)!.cancelApplyTip}',
    msgAlign: TextAlign.center,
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
                L10n.of(context)!.cancel,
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
                backgroundColor: AppColor.error,
              ),
              onPressed: () async {
                await Order.getDealById(
                  context: context,
                  ids: order.id,
                ).then((deal) async {
                  Navigator.of(context).pop();
                  if ((deal as Order).finalApplicant?.id == user.id) {
                    genericDialog(
                      context: context,
                      title: L10n.of(context)!.cannotCancelApply,
                      msg: L10n.of(context)!.selectedAsDoer,
                      onDismissed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) =>
                            const DoDealRecordsScreen(tabIndex: 1),
                          ),
                        );
                      },
                    );
                  } else if (deal.statusId == 17) {
                    genericDialog(
                      context: context,
                      title: L10n.of(context)!.cannotCancelApply,
                      msg: L10n.of(context)!.dealIsClosed,
                      buttonText: L10n.of(context)!.checkNow,
                      onDismissed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => ClosedDealScreen(order: deal),
                          ),
                        );
                      },
                    );
                  } else {
                    await Order.cancelApplication(id: order.id).then((value) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (context) => const DealAppLayout(index: 4),
                        ),
                            (route) => false,
                      );
                    });
                  }
                });
              },
              child: Text(
                L10n.of(context)!.confirm,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

Future<void> captchaDialog({
  required BuildContext context,
  required Function() onConfirm,
}) async {
  SliderController controller = SliderController();

  await showAdaptiveDialog(
    context: context,
    barrierDismissible: true,
    builder: (context) => Align(
      alignment: Alignment.center,
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.9,
        child: StatefulBuilder(builder: (context, setState) {
          return SliderCaptcha(
            title: L10n.of(context)!.captchaTip,
            titleStyle: const TextStyle(
              color: Colors.white,
              fontSize: 11,
              decoration: TextDecoration.none,
              fontWeight: FontWeight.w400,
            ),
            controller: controller,
            image: Image.asset(
              dotenv.env['CAPTCHA_IMAGE']!,
              fit: BoxFit.fitWidth,
              errorBuilder: (context, error, stackTrace) => Image.asset(
                'assets/images/captcha_image.png',
                fit: BoxFit.fitWidth,
              ),
            ),
            colorBar: AppColor.secondary,
            colorCaptChar: AppColor.secondary,
            onConfirm: (confirm) async {
              await Future.delayed(
                const Duration(milliseconds: 500),
              );
              if (confirm && context.mounted) {
                Navigator.of(context).pop();
                onConfirm();
              } else {
                if (!context.mounted) return;
                AppToast.alert(L10n.of(context)!.authFailed);
                controller.create();
              }
            },
          );
        }),
      ),
    ),
  );
}

void afterCancelDialog(
    BuildContext context, {
      required Order order,
      required String reasons,
      String? comment,
    }) async {
  context.loaderOverlay.show();
  await Order.cancelDeal(
    id: order.id,
    comment: comment,
    reasonId: reasons,
  );
  if (!context.mounted) return;
  context.loaderOverlay.hide();
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.cancelSuccess,
    msg: L10n.of(context)!.contPublishOrClose,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    msgAlign: TextAlign.center,
    actions: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.32,
            height: 35,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: AppColor.secondary,
              ),
              onPressed: () async {
                // 与 cancel_deal_screen 接单方同理：勿只 replace 弹窗/顶层，否则返回仍回到已过期的进行中页
                Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) =>
                    const PostDealRecordsScreen(tabIndex: 2),
                  ),
                      (route) => route.isFirst,
                );
              },
              child: Text(
                L10n.of(context)!.contPublish,
                style: const TextStyle(
                  color: Colors.white,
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
                backgroundColor: AppColor.primary,
              ),
              onPressed: () async {
                Navigator.of(context).pop();
                closeDealDialog(
                  context: context,
                  order: order,
                  formKey: GlobalKey<FormState>(),
                  controller: TextEditingController(),
                );
              },
              child: Text(
                L10n.of(context)!.userCloseDeal,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}

Future<void> locationServiceDisabledDialog(BuildContext context,
    {VoidCallback? onDismissed}) {
  return Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.locationDisabled,
    msg: L10n.of(context)!.turnOnLocation,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    msgAlign: TextAlign.center,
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
                onDismissed?.call();
                Navigator.of(context).pop();
              },
              child: Text(
                L10n.of(context)!.cancel,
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
              onPressed: () async {
                await AppSettings.openAppSettings(
                    type: AppSettingsType.location)
                    .then((value) {
                  onDismissed?.call();
                  Navigator.of(context).pop();
                });
              },
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: AppColor.primary,
              ),
              child: Text(
                L10n.of(context)!.goToSettings,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      )
    ],
  );
}

void replyCsDialog({
  required BuildContext context,
  required Order order,
  required Partner partner,
  required bool isOwner,
}) {
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.customerService,
    msg: L10n.of(context)!.requestCsTip,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    msgAlign: TextAlign.center,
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
                L10n.of(context)!.cancel,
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
              onPressed: () async {
                final record = await NotCompleted.requestCustomerSupport(order.id);
                if (!context.mounted) return;
                Navigator.of(context).pop();
                if (record == null) return;
                final page = await JuryDisputeEntry.buildDealReplyOrJuryProgress(
                  order: order,
                  partner: partner,
                  payment: order.payment,
                  notCompleted: record,
                  isOwner: isOwner,
                );
                if (!context.mounted) return;
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(builder: (_) => page),
                );
              },
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: AppColor.primary,
              ),
              child: Text(
                L10n.of(context)!.confirmSubmit,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      )
    ],
  );
}


void userDeclinedCsDialog({
  required BuildContext context,
}) {
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.contactCs2,
    msg: L10n.of(context)!.contactCs2Tip,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    msgAlign: TextAlign.center,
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
                L10n.of(context)!.cancel,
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
              onPressed: () async {
                Navigator.of(context).pop();
              },
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: AppColor.primary,
              ),
              child: Text(
                L10n.of(context)!.confirmSubmit,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      )
    ],
  );
}

void acceptReplyDialog({
  required BuildContext context,
  required Order order,
  required GlobalKey<FormState> formKey,
  required TextEditingController controller,
  required bool isOwner,
}) {
  String? errorMsg;
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.acceptResponse,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msg:
    '*${isOwner ? L10n.of(context)!.dealerAgreeNotCompleteTip : L10n.of(context)!.doerAgreeNotCompleteTip}',
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    customViewPosition: CustomViewPosition.BEFORE_ACTION,
    customView: Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return L10n.of(context)!.pwdEmpty;
                }
                if (errorMsg != null) {
                  return errorMsg;
                }
                return null;
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                contentPadding: const EdgeInsets.only(
                  left: 12,
                ),
                floatingLabelBehavior: FloatingLabelBehavior.always,
                labelText: L10n.of(context)!.enterPwd,
                labelStyle: TextStyle(
                  fontSize: 20,
                  color: AppColor.primary,
                ),
                errorStyle: const TextStyle(
                  fontSize: 12,
                ),
              ),
              obscureText: true,
              style: const TextStyle(
                fontSize: 15,
              ),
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
                foregroundColor: AppColor.paragraph,
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                L10n.of(context)!.close,
                style: TextStyle(
                  color: AppColor.paragraph,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          StatefulBuilder(
            builder: (context, setState) {
              return SizedBox(
                width: MediaQuery.of(context).size.width * 0.32,
                height: 35,
                child: ElevatedButton(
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
                    context.loaderOverlay.show();
                    await Order.replyToNotCompleted(
                      id: order.id,
                      accept: 1,
                      password: controller.text,
                    ).then((notCompleted) async {
                      await Order.getDealById(context: context, ids: order.id)
                          .then((deal) {
                        context.loaderOverlay.hide();
                        Navigator.of(context)
                            .popUntil((route) => route.isFirst);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => isOwner
                                ? ReviewScreen(
                              order: deal as Order,
                              partner: deal.finalApplicant!,
                              payment: deal.payment,
                              isOwner: true,
                            )
                                : FailedDealScreen(
                              order: deal as Order,
                              isOwner: false,
                              payment: deal.payment,
                              notCompleted: notCompleted!,
                            ),
                          ),
                        );
                      });
                    }).catchError((error) {
                      context.loaderOverlay.hide();
                      setState(() {
                        errorMsg =
                            error.toString().replaceFirst('Exception: ', '');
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
            },
          ),
        ],
      ),
    ],
  );
}

void mysteryAcceptReplyDialog({
  required BuildContext context,
  required MysteryOrder order,
  required GlobalKey<FormState> formKey,
  required TextEditingController controller,
  required bool isOwner,
}) {
  String? errorMsg;
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.acceptResponse,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msg:
    '*${isOwner ? L10n.of(context)!.doerAgreeNotCompleteTip2 : L10n.of(context)!.dealerAgreeNotCompleteTip2}',
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    customViewPosition: CustomViewPosition.BEFORE_ACTION,
    customView: Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Form(
            key: formKey,
            child: TextFormField(
              controller: controller,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return L10n.of(context)!.pwdEmpty;
                }
                if (errorMsg != null) {
                  return errorMsg;
                }
                return null;
              },
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
                contentPadding: const EdgeInsets.only(
                  left: 12,
                ),
                floatingLabelBehavior: FloatingLabelBehavior.always,
                labelText: L10n.of(context)!.enterPwd,
                labelStyle: TextStyle(
                  fontSize: 20,
                  color: AppColor.primary,
                ),
                errorStyle: const TextStyle(
                  fontSize: 12,
                ),
              ),
              obscureText: true,
              style: const TextStyle(
                fontSize: 15,
              ),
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
                foregroundColor: AppColor.paragraph,
              ),
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                L10n.of(context)!.close,
                style: TextStyle(
                  color: AppColor.paragraph,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          StatefulBuilder(
            builder: (context, setState) {
              return SizedBox(
                width: MediaQuery.of(context).size.width * 0.32,
                height: 35,
                child: ElevatedButton(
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
                    context.loaderOverlay.show();

                    await MysteryDebateApi.reply(
                      orderId: order.id,
                      agree: 1,
                      password: controller.text,
                    ).then((notCompleted) async {
                      final payment = await MysteryPayment.fetchPaymentDetails(
                          orderId: order.id);
                      final deal =
                      await MysteryApi.getDealById(id: order.mysteryId);
                      Refund? refund;
                      if (payment != null && payment.refundedId != null) {
                        refund =
                        await Refund.fetchRefund(id: payment.refundedId!);
                      }
                      if (context.mounted) {
                        context.loaderOverlay.hide();
                        Navigator.of(context)
                            .popUntil((route) => route.isFirst);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => isOwner
                                ? PostMysteryScreen(tabIndex: 3)
                                : MysteryFailedOrderScreen(
                              deal: deal,
                              order: order,
                              isOwner: isOwner,
                              notCompleted: notCompleted,
                              payment: payment,
                              refund: refund,
                            ),
                          ),
                        );
                      }
                    }).catchError((error) {
                      if (context.mounted) context.loaderOverlay.hide();
                      setState(() {
                        errorMsg =
                            error.toString().replaceFirst('Exception: ', '');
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
            },
          ),
        ],
      ),
    ],
  );
}

// 密码验证
void showPaymentVerifyDialog({
  required BuildContext context,
  required String title,
  /// 顯示在標題與密碼框之間。
  String? message,
  // 验证通过后的动作，传入密码供后续业务使用
  required Function(String password) onVerified,
}) {
  final TextEditingController _pwdController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  String? errorMsg;
  bool isVerifying = false;

  Dialogs.materialDialog(
    context: context,
    title: title,
    msg: message,
    msgStyle: message != null
        ? TextStyle(color: AppColor.paragraph, fontSize: 14)
        : null,
    msgAlign: TextAlign.center,
    titleStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
    customViewPosition: CustomViewPosition.BEFORE_ACTION,
    customView: StatefulBuilder(
      builder: (context, setDialogState) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            message != null ? 18 : 0,
            20,
            0,
          ),
          child: Form(
            key: _formKey,
            child: TextFormField(
              controller: _pwdController,
              obscureText: true,
              onChanged: (val) {
                if (errorMsg != null) {
                  setDialogState(() {
                    errorMsg = null; // 用户开始输入新密码时，清除之前的后端报错
                  });
                  _formKey.currentState?.validate();
                }
              },
              enabled: !isVerifying,
              decoration: InputDecoration(
                border:
                OutlineInputBorder(borderRadius: BorderRadius.circular(5)),
                labelText: L10n.of(context)!.enterPwd,
                errorText: errorMsg,
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return L10n.of(context)!.pwdEmpty;
                }
                if (errorMsg != null) {
                  return errorMsg;
                }
                return null;
              },
            ),
          ),
        );
      },
    ),
    actions: [
      StatefulBuilder(builder: (context, setDialogState) {
        return Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildDialogButton(context, L10n.of(context)!.close,
                isSecondary: true,
                onPressed: isVerifying ? null : () => Navigator.pop(context)),
            _buildDialogButton(context, L10n.of(context)!.confirm,
                isLoading: isVerifying,
                onPressed: isVerifying
                    ? null
                    : () async {
                  if (!(_formKey.currentState!.validate())) return;

                  setDialogState(() {
                    isVerifying = true;
                    errorMsg = null;
                  });

                  try {
                    // 只负责身份验证
                    var response = await Api().post(
                      path: '/api/user/check-password',
                      payload: {'password': _pwdController.text.trim()},
                    );

                    if (response?.success == true) {
                      if (context.mounted)
                        Navigator.pop(context); // 验证成功关闭弹窗
                      onVerified(_pwdController.text.trim()); // 触发后续业务逻辑
                    } else {
                      setDialogState(() {
                        isVerifying = false;
                        errorMsg = L10n.of(context)!.confirmPwdException;
                      });
                      // 手动触发 Form 校验，使 validator 重新执行并显示 errorMsg
                      _formKey.currentState?.validate();
                    }
                  } catch (e) {
                    setDialogState(() {
                      isVerifying = false;
                    });
                    AppToast.alert(e.toString());
                  }
                }),
          ],
        );
      }),
    ],
  );
}

Widget _buildDialogButton(
    BuildContext context,
    String title, {
      required VoidCallback? onPressed,
      bool isSecondary = false,
      bool isLoading = false,
    }) {
  return SizedBox(
    width: MediaQuery.of(context).size.width * 0.32,
    height: 35,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        elevation: 0,
        backgroundColor: isSecondary ? Colors.grey[200] : AppColor.secondary,
        foregroundColor: isSecondary ? AppColor.paragraph : Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(5),
        ),
        disabledBackgroundColor: isSecondary
            ? Colors.grey[100]
            : AppColor.secondary.withOpacity(0.6),
      ),
      onPressed: onPressed,
      child: isLoading
          ? const SizedBox(
        width: 18,
        height: 18,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
        ),
      )
          : Text(
        title,
        style: TextStyle(
          fontSize: 14,
          color: isSecondary ? AppColor.paragraph : Colors.white,
        ),
      ),
    ),
  );
}

Future<void> showConfirmDialog({
  required BuildContext context,
  required String title,
  required String msg,
  String? cancelText, // 默认“取消”
  String? confirmText, // 默认“确认”
  VoidCallback? onCancel,
  VoidCallback? onConfirm,
}) async {
  await Dialogs.materialDialog(
    context: context,
    title: title,
    msg: msg,
    msgAlign: TextAlign.center,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    actions: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          // 取消按钮
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.32,
            height: 35,
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: AppColor.paragraph,
                side: BorderSide(color: AppColor.paragraph.withOpacity(0.5)),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                onCancel?.call();
              },
              child: Text(
                cancelText ?? L10n.of(context)!.cancel,
                style: TextStyle(
                  color: AppColor.paragraph,
                  fontSize: 14,
                ),
              ),
            ),
          ),
          // 确认按钮
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.32,
            height: 35,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                elevation: 0,
                backgroundColor: AppColor.secondary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(5),
                ),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                onConfirm?.call();
              },
              child: Text(
                confirmText ?? L10n.of(context)!.confirm,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      ),
    ],
  );
}
Future<void> showEntrySelectDialog(BuildContext context) async {
  final t = L10n.of(context)!;

  await showDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierColor: Colors.black.withValues(alpha: 0.4), // 略微调淡遮罩，让主色调更突出
    builder: (context) {
      return PopScope(
        canPop: false,
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
          child: Dialog(
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
              decoration: BoxDecoration(
                // 弹窗主体也加入极为细腻的极淡渐变，打破死白
                gradient: const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.white, Color(0xFFFBFDFF)],
                ),
                borderRadius: BorderRadius.circular(24), // 增大圆角，视觉更圆润现代
                boxShadow: [
                  BoxShadow(
                    color: AppColor.primary.withOpacity(0.15),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  )
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    t.wantToGo,
                    style: TextStyle(
                      fontSize: 22, // 略微放大
                      fontWeight: FontWeight.w800, // 更加浑厚
                      color: AppColor.title,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  FeatureZoneCard(data: FeatureCardData(
                      title: L10n.of(context)!.timeTrading,
                      subtitle:  L10n.of(context)!.timeTradingSubtitle,
                      iconAsset: 'assets/images/more_time_96dp_000000.png',
                      gradient: const LinearGradient(
                        colors: [Color(0xFFFDAB5F), Color(0xFFFADC9E)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      onTap: () =>Navigator.of(context).pop(),
                      imageSize: 45
                  ),),
                  const SizedBox(height: 32),
                  FeatureZoneCard(data: FeatureCardData(
                    title: L10n.of(context)!.idleGoodsMarketplace,
                    subtitle: L10n.of(context)!.idleGoodsSubtitle,
                    iconAsset: 'assets/images/shelves_96dp_FFFFFF.png',
                    gradient:  LinearGradient(
                      colors: [AppColor.primary, Colors.grey],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    onTap: () => pushReplaceScreen(context, IdleGoodsMainScreen()),
                    fontColor: Colors.white,
                  ),)
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}

class FeatureCardData {
  const FeatureCardData({
    required this.title,
    required this.subtitle,
    required this.iconAsset,
    required this.gradient,
    required this.onTap,
    this.fontColor,
    this.imageSize,
  });

  final String title;
  final String subtitle;
  final String iconAsset;
  final Gradient gradient;
  final VoidCallback onTap;
  final Color? fontColor;
  final double? imageSize;
}

class FeatureZoneCard extends StatelessWidget {
  const FeatureZoneCard({super.key, required this.data});

  final FeatureCardData data;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: data.onTap,
        borderRadius: BorderRadius.circular(12),
        child: Ink(
          decoration: BoxDecoration(
            gradient: data.gradient,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 14), // 略微加宽内边距，视觉更舒展
            child: Row(
              children: [
                Image.asset(
                  data.iconAsset,
                  width: data.imageSize ?? 32, // 稍微放大一点图标
                  height: data.imageSize ?? 32,
                  fit: BoxFit.contain,
                ),
                const SizedBox(width: 12), // 增大图标和文字的间距

                // 💡 重点：把 Expanded 移到 Row 这一层来包裹 Column
                // 这样能确保当文字极长时，整个文本区域在水平方向安全受控，不会溢出
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min, // 确保高度包裹内容
                    children: [
                      Text(
                        data.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: data.fontColor ?? AppColor.title,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        data.subtitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: data.fontColor?.withValues(alpha: 0.8) ?? AppColor.title.withValues(alpha: 0.8), // 让副标题颜色稍微柔和一点，更有层次
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          height: 1.3,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}