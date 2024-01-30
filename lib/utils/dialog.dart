import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:photo_view/photo_view.dart';
import 'package:photo_view/photo_view_gallery.dart';
import 'package:slider_captcha/slider_captcha.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:hl_image_picker/hl_image_picker.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:material_dialogs/shared/types.dart';

import '../../../models/order.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../config/definition.dart';
import '../enums/payment_method.dart';
import '../enums/supported_locale.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/partner.dart';
import '../models/payment.dart';
import '../models/review.dart';
import '../models/user.dart';
import '../screens/user_profile/deal_record/accept_application_screen.dart';
import '../screens/user_profile/deal_record/all_record_screen.dart';
import '../screens/user_profile/deal_record/cancel_deal_screen.dart';
import '../screens/user_profile/deal_record/not_complete_screen.dart';
import '../screens/user_profile/deal_record/partner_details_screen.dart';
import '../screens/user_profile/deal_record/post_deal_records_screen.dart';
import '../screens/user_profile/deal_record/review_screen.dart';
import '../services/local_storage.dart';
import '../styles/color.dart';
import '../widgets/navigation.dart';

import 'location.dart';

/// Every dialogs / modals used in this project

void showPriceUpdateModal({
  required Order order,
  required num originalPrice,
  required GlobalKey<FormState> formKey,
  required BuildContext context,
}) async {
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
                  style: TextStyle(
                    color: AppColor.primary,
                    fontSize: 18,
                  ),
                ),
                Divider(
                  thickness: 1.2,
                  color: AppColor.secondary,
                ),
                const SizedBox(
                  height: 5,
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
                  '\$${price.toStringAsFixed(2)}',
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
                          return L10n.of(context)!.priceLimit;
                        }
                        return null;
                      },
                      controller: priceController,
                      onChanged: (value) {
                        setState(() {
                          price = originalPrice + (double.tryParse(value) ?? 0.0);
                        });
                      },
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        border: const OutlineInputBorder(),
                        hintText: L10n.of(context)!.enterFee,
                        hintStyle: TextStyle(
                          color: AppColor.hint.withOpacity(0.7),
                          fontSize: 15,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 8),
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
                        minimumSize: Size(MediaQuery.of(context).size.width * 0.42, 40),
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
                        minimumSize: Size(MediaQuery.of(context).size.width * 0.42, 40),
                        elevation: 0,
                        backgroundColor: AppColor.primary,
                      ),
                      onPressed: () async {
                        closeKeyboard();
                        if (!(formKey.currentState as FormState).validate()) {
                          return;
                        }
                        context.loaderOverlay.show();
                        await Order.priceUpdate(id: order.id, price: price as double);
                        if (context.mounted) {
                          context.loaderOverlay.hide();
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (context) => const PostDealRecordsScreen(tabIndex: 1),
                            ),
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

void viewApplicationDialog({
  required Order order,
  required BuildContext context,
}) async {
  int applicantListLength = (order.applicantsId?.length ?? 0) + (order.cancelApplicantsId?.length ?? 0);
  if (context.mounted) {
    showDialog(
      context: context,
      builder: (context) {
        return FutureBuilder(
          future: Order.fetchApplicantsData(id: order.id),
          builder: (context, snapshot) {
            return SizedBox(
              height: 300,
              child: AlertDialog(
                actions: [
                  OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      minimumSize: Size(MediaQuery.of(context).size.width * 0.9, 35),
                      backgroundColor: Colors.transparent,
                      foregroundColor: AppColor.paragraph,
                    ),
                    onPressed: () {
                      closeKeyboard();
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
                ],
                title: Column(
                  children: [
                    const SizedBox(
                      height: 15,
                    ),
                    Text(
                      '${L10n.of(context)!.total}${L10n.of(context)!.application(applicantListLength)}',
                      style: TextStyle(
                        color: AppColor.primary,
                        fontSize: 18,
                      ),
                    ),
                    Divider(
                      thickness: 1.2,
                      color: AppColor.secondary,
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                  ],
                ),
                titlePadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                actionsPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                contentPadding: const EdgeInsets.symmetric(horizontal: 20),
                content: snapshot.connectionState == ConnectionState.done
                    ? Container(
                        constraints: const BoxConstraints(maxHeight: 300),
                        child: ScrollConfiguration(
                          behavior: DisableScrollGlow(),
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                for (int i = 0; i < snapshot.data![0].length; i++)
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      SizedBox(
                                        width: 66,
                                        child: Text(
                                          timeago.format(
                                            DateTime.fromMillisecondsSinceEpoch(
                                              snapshot.data![0][i].applyTimestamp! * 1000,
                                            ),
                                            locale: AppLocalization.currentLocale == SupportedLocale.en
                                                ? 'en'
                                                : AppLocalization.currentLocale == SupportedLocale.zhCn
                                                    ? 'zh_CN'
                                                    : 'zh',
                                          ),
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 13,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.fade,
                                          softWrap: false,
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) => PartnerDetailsScreen(partner: snapshot.data![0][i]),
                                            ),
                                          );
                                        },
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.person,
                                              size: 18,
                                              color: AppColor.paragraph,
                                            ),
                                            Text(
                                              snapshot.data![0][i].username,
                                              style: TextStyle(
                                                color: AppColor.paragraph,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) => AcceptApplicationScreen(
                                                order: order,
                                                partner: snapshot.data![0][i],
                                              ),
                                            ),
                                          );
                                        },
                                        style: ElevatedButton.styleFrom(
                                          elevation: 0,
                                          backgroundColor: AppColor.secondary,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(5),
                                          ),
                                          padding: EdgeInsets.zero,
                                          fixedSize: const Size(75, 5),
                                        ),
                                        child: Text(
                                          L10n.of(context)!.acceptApplication,
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 12,
                                            fontWeight: FontWeight.w400,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      )
                                    ],
                                  ),
                                for (int i = 0; i < snapshot.data![1].length; i++)
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      SizedBox(
                                        width: 66,
                                        child: Text(
                                          timeago.format(
                                            DateTime.fromMillisecondsSinceEpoch(
                                              snapshot.data![1][i].applyTimestamp! * 1000,
                                            ),
                                            locale: AppLocalization.currentLocale == SupportedLocale.en
                                                ? 'en'
                                                : AppLocalization.currentLocale == SupportedLocale.zhCn
                                                    ? 'zh_CN'
                                                    : 'zh',
                                          ),
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 13,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.fade,
                                          softWrap: false,
                                          textAlign: TextAlign.center,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) => PartnerDetailsScreen(partner: snapshot.data![1][i]),
                                            ),
                                          );
                                        },
                                        child: Row(
                                          children: [
                                            Icon(
                                              Icons.person,
                                              size: 18,
                                              color: AppColor.paragraph,
                                            ),
                                            Text(
                                              snapshot.data![1][i].username,
                                              style: TextStyle(
                                                color: AppColor.paragraph,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      ElevatedButton(
                                        onPressed: null,
                                        style: ElevatedButton.styleFrom(
                                          elevation: 0,
                                          backgroundColor: AppColor.paragraph.withOpacity(0.5),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(5),
                                          ),
                                          padding: EdgeInsets.zero,
                                          fixedSize: const Size(75, 5),
                                        ),
                                        child: Text(
                                          L10n.of(context)!.cancel,
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 13,
                                          ),
                                        ),
                                      )
                                    ],
                                  )
                              ],
                            ),
                          ),
                        ),
                      )
                    : const SizedBox(
                        height: 50,
                        child: Center(
                          child: CircularProgressIndicator(),
                        ),
                      ),
              ),
            );
          },
        );
      },
    );
  }
}

void imageViewer({
  required BuildContext context,
  MapEntry<int, Uri?>? initialImg,
  required List<Uri?>? imageUrls,
}) {
  final PageController pageController = PageController(
    initialPage: initialImg?.key ?? 0,
  );
  int numberOfImg = imageUrls?.length ?? 0;

  numberOfImg > 0
      ? showDialog(
          context: context,
          barrierDismissible: false,
          useSafeArea: false,
          builder: (context) => AlertDialog(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            insetPadding: const EdgeInsets.only(top: 50),
            contentPadding: EdgeInsets.zero,
            alignment: Alignment.center,
            content: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  constraints: const BoxConstraints(),
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  onPressed: numberOfImg > 1
                      ? () {
                          pageController.previousPage(
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.decelerate,
                          );
                        }
                      : null,
                  icon: Icon(
                    Icons.arrow_back_ios,
                    size: 18,
                    color: numberOfImg > 1 ? Colors.white : Colors.transparent,
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.7,
                  height: MediaQuery.of(context).size.height * 0.5,
                  child: PhotoViewGallery.builder(
                    itemCount: numberOfImg,
                    builder: (context, index) => PhotoViewGalleryPageOptions(
                      imageProvider: NetworkImage(
                        imageUrls![index].toString(),
                      ),
                      initialScale: PhotoViewComputedScale.contained,
                      minScale: PhotoViewComputedScale.contained * 0.8,
                      maxScale: PhotoViewComputedScale.contained * 5.0,
                    ),
                    scrollPhysics: const BouncingScrollPhysics(),
                    loadingBuilder: (context, event) => const Center(
                      child: CircularProgressIndicator(),
                    ),
                    backgroundDecoration: const BoxDecoration(
                      color: Colors.transparent,
                    ),
                    pageController: pageController,
                    gaplessPlayback: true,
                    allowImplicitScrolling: true,
                  ),
                ),
                IconButton(
                  constraints: const BoxConstraints(),
                  splashColor: Colors.transparent,
                  highlightColor: Colors.transparent,
                  onPressed: numberOfImg > 1
                      ? () {
                          pageController.nextPage(
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.decelerate,
                          );
                        }
                      : null,
                  icon: Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 18,
                    color: numberOfImg > 1 ? Colors.white : Colors.transparent,
                  ),
                ),
              ],
            ),
            actionsAlignment: MainAxisAlignment.center,
            actionsPadding: const EdgeInsets.only(top: 50),
            actions: [
              TextButton(
                style: TextButton.styleFrom(
                  splashFactory: NoSplash.splashFactory,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  foregroundColor: Colors.transparent,
                  minimumSize: const Size(0, 0),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: ColorFiltered(
                  colorFilter: const ColorFilter.mode(
                    Colors.white,
                    BlendMode.srcIn,
                  ),
                  child: Image.asset(
                    'assets/images/btn/cancel-outlined.png',
                    height: 40,
                  ),
                ),
              ),
            ],
          ),
        )
      : null;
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
      color: Colors.black,
      fontSize: 17,
    ),
    customViewPosition: CustomViewPosition.BEFORE_ACTION,
    customView: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '*${L10n.of(context)!.closeDealTip}',
                  style: TextStyle(
                    color: AppColor.paragraph,
                    fontSize: 12,
                  ),
                  maxLines: 2,
                ),
              )
            ],
          ),
          const SizedBox(
            height: 10,
          ),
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
                  fontSize: 16,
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
    titleStyle: TextStyle(
      color: AppColor.primary,
      fontSize: 17,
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
              onTap: () {},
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
                  fontSize: 16,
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
                    backgroundColor: AppColor.secondary,
                  ),
                  onPressed: () async {
                    errorMsg = null;
                    closeKeyboard();
                    if (!((formKey.currentState as FormState).validate())) {
                      return;
                    }
                    Payment? updatedPayment;
                    context.loaderOverlay.show();
                    await Order.finishDeal(
                      id: order.id,
                      password: controller.text,
                    ).then((value) async {
                      updatedPayment = (await Payment.fetchPaymentDetails(id: order.id));
                      setState(() {});
                    }).then((value) {
                      Navigator.of(context).pop();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => ReviewScreen(
                            order: order,
                            partner: partner,
                            payment: updatedPayment,
                            isOwner: true,
                          ),
                        ),
                      );
                      context.loaderOverlay.hide();
                    }).catchError((error) {
                      setState(() {
                        errorMsg = error.toString().replaceFirst('Exception: ', '');
                      });
                      (formKey.currentState as FormState).validate();
                      context.loaderOverlay.hide();
                    });
                  },
                  child: Text(
                    L10n.of(context)!.confirm,
                    style: TextStyle(
                      color: AppColor.paragraph,
                      fontSize: 14,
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

void showDistanceLimitationDialog({
  required BuildContext context,
  required double remainingDistance,
}) {
  Dialogs.materialDialog(
    context: context,
    customViewPosition: CustomViewPosition.BEFORE_ACTION,
    customView: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Text(
            L10n.of(context)!.apply800Alert,
            style: TextStyle(
              color: AppColor.primary,
              fontSize: 17,
            ),
          ),
          Divider(
            color: AppColor.secondary,
            thickness: 2,
          ),
          const SizedBox(
            height: 10,
          ),
          Text(
            '${remainingDistance.abs()} Km ${L10n.of(context)!.enter800Area}',
            style: TextStyle(
              color: AppColor.paragraph,
            ),
          ),
        ],
      ),
    ),
    actions: [
      ElevatedButton(
        onPressed: () {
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
          L10n.of(context)!.close,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
          ),
        ),
      ),
    ],
  );
}

void showDoerFinishDealDialog({
  required BuildContext context,
  required int id,
}) {
  bool aliPay = false;
  bool wechatPay = false;
  final GlobalKey<FormState> formKey = GlobalKey();
  final GlobalKey<FormFieldState> toggleFieldKey = GlobalKey();
  bool validate = true;
  File? image;
  final picker = HLImagePicker();

  int paymentMethodId() {
    if (aliPay) {
      return PaymentGateway.aliPay.id;
    } else if (wechatPay) {
      return PaymentGateway.wechatPay.id;
    }
    return 0;
  }

  Dialogs.materialDialog(
    context: context,
    customViewPosition: CustomViewPosition.BEFORE_ACTION,
    customView: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        children: [
          Text(
            L10n.of(context)!.completeDeal,
            style: TextStyle(
              color: AppColor.primary,
              fontSize: 17,
            ),
          ),
          // 调整标题和线之间的间距
          Divider(
            color: AppColor.secondary,
            thickness: 2,
          ),
          const SizedBox(
            height: 10,
          ),
          Text(
            L10n.of(context)!.canAddPhoto,
            style: TextStyle(
              color: AppColor.primary,
            ),
          ),
          const SizedBox(
            height: 10,
          ),
          StatefulBuilder(
            builder: (context, setState) {
              void imageUpload(FormFieldState<File> state) async {
                final images = await picker.openPicker(
                  pickerOptions: const HLPickerOptions(
                    maxSelectedAssets: 1,
                    mediaType: MediaType.image,
                    enablePreview: true,
                  ),
                  localized: LocalizedImagePicker(
                    doneText: L10n.of(context)!.done,
                    maxSelectedAssetsErrorText: L10n.of(context)!.maxPhoto(3),
                    okText: 'OK',
                    defaultAlbumName: L10n.of(context)!.recent,
                  ),
                );

                setState(() {
                  image = File(images[0].path);
                  state.didChange(image);
                });
              }

              return FormField(builder: (FormFieldState<File> state) {
                return GestureDetector(
                  onTap: () async {
                    imageUpload(state);
                  },
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.rectangle,
                      border: Border.all(
                        color: Colors.grey,
                        width: 1.0,
                      ),
                      borderRadius: const BorderRadius.all(Radius.circular(8.0)),
                      image: image != null
                          ? DecorationImage(
                              image: FileImage(image!),
                              fit: BoxFit.cover,
                            )
                          : null,
                    ),
                    child: image != null
                        ? null
                        : const Icon(
                            Icons.image,
                            size: 40,
                          ),
                  ),
                );
              });
            },
          ),
          const SizedBox(
            height: 20,
          ),
          Text(
            L10n.of(context)!.selectReceiveMethod,
            style: TextStyle(color: AppColor.primary),
          ),
          StatefulBuilder(builder: (context, setState) {
            return Form(
              key: formKey,
              child: FormField(
                key: toggleFieldKey,
                initialValue: false,
                validator: (value) {
                  if (value == false) {
                    return L10n.of(context)!.selectReceiveMethod;
                  }
                  return null;
                },
                builder: (FormFieldState<bool> field) {
                  return InputDecorator(
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      errorBorder: InputBorder.none,
                      error: !validate
                          ? Padding(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              child: Center(
                                child: Text(
                                  field.errorText ?? '',
                                  style: const TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.w500,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            )
                          : null,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        TextButton(
                          onPressed: () {
                            setState(() {
                              validate = true;
                              wechatPay = false;
                              aliPay = true;
                              field.didChange(true);
                            });
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            splashFactory: NoSplash.splashFactory,
                            foregroundColor: Colors.white,
                          ),
                          child: Container(
                            height: 100,
                            width: 115,
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: !validate
                                    ? Colors.red
                                    : aliPay
                                        ? AppColor.primary
                                        : AppColor.paragraph.withOpacity(0.2),
                                width: 1,
                              ),
                            ),
                            child: Image.asset(
                              'assets/images/alipay.png',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            setState(() {
                              validate = true;
                              aliPay = false;
                              wechatPay = true;
                              field.didChange(true);
                            });
                          },
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.fromLTRB(0, 10, 0, 10),
                            splashFactory: NoSplash.splashFactory,
                            foregroundColor: Colors.white,
                          ),
                          child: Container(
                            height: 100,
                            width: 115,
                            padding: const EdgeInsets.all(5),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(
                                color: !validate
                                    ? Colors.red
                                    : wechatPay
                                        ? AppColor.primary
                                        : AppColor.paragraph.withOpacity(0.2),
                                width: 1,
                              ),
                            ),
                            child: Image.asset(
                              'assets/images/wechatpay.jpg',
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          })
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
          StatefulBuilder(builder: (context, setState) {
            return SizedBox(
              width: MediaQuery.of(context).size.width * 0.32,
              height: 35,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  elevation: 0,
                  backgroundColor: AppColor.secondary,
                ),
                onPressed: () async {
                  if (!formKey.currentState!.validate()) {
                    setState(() {
                      validate = false;
                    });
                    return;
                  }
                  await Order.doerFinishDeal(
                    id: id,
                    image: image != null ? base64Encode(image!.readAsBytesSync()) : null,
                    receiveMethod: paymentMethodId(),
                  ).then((value) {
                    Navigator.of(context).popUntil(
                      (route) => route.isFirst,
                    );
                  });
                },
                child: Text(
                  L10n.of(context)!.confirm,
                  style: TextStyle(
                    color: AppColor.paragraph,
                    fontSize: 14,
                  ),
                ),
              ),
            );
          }),
        ],
      ),
    ],
  );
}

void applyConfirmationDialog({
  required BuildContext context,
  required Order order,
}) async {
  double? myLat;
  double? myLng;
  Future<double?> getLat() async {
    final position = await getCurrentPosition();
    return position?.latitude;
  }

  Future<double?> getLng() async {
    final position = await getCurrentPosition();
    return position?.longitude;
  }

  Future<double> calculateDistance(double lat1, double lon1, double lat2, double lon2) async {
    double distanceInMeters = Geolocator.distanceBetween(lat1, lon1, lat2, lon2);
    return double.parse((distanceInMeters / 1000).toStringAsFixed(3));
  }

  if (order.address != null && order.address?.radius != 0) {
    context.loaderOverlay.show();
    try {
      myLat = await getLat();
      myLng = await getLng();
    } catch (error) {
      AppToast.alert(error.toString());
    } finally {
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
    }
    double distance = await calculateDistance(
      myLat!,
      myLng!,
      order.address!.latitude!,
      order.address!.longitude!,
    );
    double remainingDis = double.parse((distance - 0.8).toStringAsFixed(3));
    if (distance > 0.08) {
      if (context.mounted) {
        await Future.delayed(
          const Duration(milliseconds: 0),
        ).then((value) {
          showDistanceLimitationDialog(
            context: context,
            remainingDistance: remainingDis,
          );
        });
      }
    } else {
      if (context.mounted) {
        Dialogs.materialDialog(
          context: context,
          customViewPosition: CustomViewPosition.BEFORE_ACTION,
          customView: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              children: [
                Text(
                  L10n.of(context)!.apply,
                  style: TextStyle(
                    color: AppColor.primary,
                    fontSize: 17,
                  ),
                ),
                Divider(
                  color: AppColor.secondary,
                  thickness: 2,
                ),
                const SizedBox(
                  height: 10,
                ),
                Text(
                  L10n.of(context)!.sureApply,
                  style: TextStyle(
                    color: AppColor.paragraph,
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
                      context.loaderOverlay.show();
                      await Order.applyDeal(id: order.id).then((value) {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) => DealAppLayout(index: 0),
                          ),
                          (route) => false,
                        );
                        context.loaderOverlay.hide();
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
      }
    }
  } else {
    if (context.mounted) {
      Dialogs.materialDialog(
        context: context,
        customViewPosition: CustomViewPosition.BEFORE_ACTION,
        customView: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              Text(
                L10n.of(context)!.apply,
                style: TextStyle(
                  color: AppColor.primary,
                  fontSize: 17,
                ),
              ),
              Divider(
                color: AppColor.secondary,
                thickness: 2,
              ),
              const SizedBox(
                height: 10,
              ),
              Text(
                L10n.of(context)!.sureApply,
                style: TextStyle(
                  color: AppColor.paragraph,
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
                    context.loaderOverlay.show();
                    await Order.applyDeal(id: order.id).then((value) {
                      Navigator.of(context).pushAndRemoveUntil(
                        MaterialPageRoute(
                          builder: (context) => DealAppLayout(index: 0),
                        ),
                        (route) => false,
                      );
                      context.loaderOverlay.hide();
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
    }
  }
}

void deleteDealDialog({
  required Order order,
  required BuildContext context,
}) {
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.deleteDeal,
    msg: L10n.of(context)!.sureDelete,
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

void dealDisputeDialog({
  required Order order,
  required Partner partner,
  required bool isOwner,
  required bool? doerFinish,
  required BuildContext context,
}) {
  Dialogs.materialDialog(
    context: context,
    customViewPosition: CustomViewPosition.BEFORE_ACTION,
    customView: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          children: [
            Text(
              doerFinish != null
                  ? (doerFinish && isOwner)
                      ? '${L10n.of(context)!.propose}${L10n.of(context)!.notComplete}'
                      : L10n.of(context)!.proposeCancelDeal
                  : '',
              style: TextStyle(
                color: AppColor.primary,
                fontSize: 17,
              ),
            ),
            // 调整标题和线之间的间距
            Divider(
              color: AppColor.secondary,
              thickness: 2,
            ),
            const SizedBox(
              height: 20,
            ),
            Text(
              doerFinish != null
                  ? (doerFinish && isOwner)
                      ? L10n.of(context)!.sureNotComplete
                      : L10n.of(context)!.cancelDealConfirm
                  : '',
              style: TextStyle(color: AppColor.paragraph),
              textAlign: TextAlign.center,
            ),
            const SizedBox(
              height: 8,
            ),
            Text(
              doerFinish != null
                  ? (doerFinish && isOwner)
                      ? '*${L10n.of(context)!.notCompleteLimitTip}'
                      : L10n.of(context)!.cancelDealRecordTip
                  : '',
              style: TextStyle(
                color: AppColor.paragraph,
                fontSize: 12,
                fontStyle: FontStyle.italic,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        )),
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
                Payment? payment = await Payment.fetchPaymentDetails(id: order.id);
                if (context.mounted) {
                  Navigator.of(context).pop();
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => doerFinish != null
                          ? (doerFinish && isOwner)
                              ? NotCompleteScreen(
                                  order: order,
                                  partner: partner,
                                  payment: payment,
                                )
                              : CancelDealScreen(
                                  order: order,
                                  isOwner: true,
                                )
                          : Container(),
                    ),
                  );
                }
              },
              child: Text(
                L10n.of(context)!.confirm,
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
}

void maxNotCompleteCountDialog({
  required BuildContext context,
}) {
  Dialogs.materialDialog(
    context: context,
    customViewPosition: CustomViewPosition.BEFORE_ACTION,
    customView: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          children: [
            Text(
              L10n.of(context)!.proposeCancelDeal,
              style: TextStyle(
                color: AppColor.primary,
                fontSize: 17,
              ),
            ),
            // 调整标题和线之间的间距
            Divider(
              color: AppColor.secondary,
              thickness: 2,
            ),
            const SizedBox(
              height: 20,
            ),
            Text(
              L10n.of(context)!.cannotComplainNotComplete,
              style: TextStyle(color: AppColor.paragraph),
              textAlign: TextAlign.center,
            ),
            const SizedBox(
              height: 8,
            ),
          ],
        )),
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
              onPressed: () async {},
              child: Text(
                L10n.of(context)!.contactCs,
                style: TextStyle(
                  color: AppColor.paragraph,
                  fontSize: 14,
                ),
              ),
            ),
          ),
        ],
      )
    ],
  );
}

void remindedDialog({
  required BuildContext context,
}) {
  Dialogs.materialDialog(
    context: context,
    customViewPosition: CustomViewPosition.BEFORE_ACTION,
    customView: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20.0),
        child: Column(
          children: [
            Text(
              L10n.of(context)!.reminded,
              style: TextStyle(
                color: AppColor.primary,
                fontSize: 20,
              ),
            ),
            // 调整标题和线之间的间距
            Divider(
              color: AppColor.secondary,
              thickness: 2,
            ),
            const SizedBox(
              height: 20,
            ),
            Text(
              L10n.of(context)!.remindedDealer,
              style: TextStyle(color: AppColor.paragraph),
            ),
          ],
        )),
    actions: [
      OutlinedButton(
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColor.primary,
          fixedSize: const Size(75, 5),
        ),
        onPressed: () {
          Navigator.of(context).pop();
        },
        child: Text(
          L10n.of(context)!.close,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
          ),
        ),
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
    msg: L10n.of(context)!.connectToInternet,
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
              ConnectivityResult res = await Connectivity().checkConnectivity();
              if (res != ConnectivityResult.none && context.mounted) {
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

void languageSwitch(BuildContext context) {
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
    customView: Column(
      children: [
        Divider(
          color: AppColor.paragraph,
          height: 0,
        ),
        TextButton(
          child: Text(
            L10n.of(context)!.zhHk,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w400,
            ),
          ),
          onPressed: () {
            DealApp.setLocale(context, const Locale('zh', 'HK'));
            WidgetsBinding.instance.addPostFrameCallback((_) {
              AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
            });
            lstorage.write(key: 'lang', value: 'zhHK');
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => DealAppLayout(index: 0),
              ),
              (route) => false,
            );
          },
        ),
        Divider(
          color: AppColor.paragraph,
          height: 0,
        ),
        TextButton(
          child: Text(
            L10n.of(context)!.zhCH,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w400,
            ),
          ),
          onPressed: () {
            DealApp.setLocale(context, const Locale('zh'));
            WidgetsBinding.instance.addPostFrameCallback((_) {
              AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
            });
            lstorage.write(key: 'lang', value: 'zh');
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => DealAppLayout(index: 0),
              ),
              (route) => false,
            );
          },
        ),
        Divider(
          color: AppColor.paragraph,
          height: 0,
        ),
        TextButton(
          child: Text(
            L10n.of(context)!.en,
            style: const TextStyle(
              color: Colors.black,
              fontWeight: FontWeight.w400,
            ),
          ),
          onPressed: () {
            DealApp.setLocale(context, const Locale('en'));
            WidgetsBinding.instance.addPostFrameCallback((_) {
              AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
            });
            lstorage.write(key: 'lang', value: 'en');
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => DealAppLayout(index: 0),
              ),
              (route) => false,
            );
          },
        ),
      ],
    ),
  );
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
      itemCount: AppLocalization.supportedCountries!.length,
      itemBuilder: (context, index) {
        final country = AppLocalization.supportedCountries![index];
        final countryCode = AppLocalization.countryMap![country.dialCode];
        final countryName = AppLocalization.getCurrentLocale(context) == SupportedLocale.en
            ? country.name
            : country.nameTranslations[AppLocalization.currentLanguageCode]!;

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
                      countryName,
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    if (AppLocalization.currentCountryCode == countryCode)
                      Icon(
                        Icons.check,
                        color: AppColor.primary,
                      ),
                  ],
                ),
              ),
              onPressed: () {
                lstorage.write(key: 'country', value: countryCode!);
                AppLocalization.currentCountryCode = countryCode;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => DealAppLayout(index: 0),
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
  required int id,
}) {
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
        )),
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
                await Order.cancelApplication(id: id).then((value) {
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
}

void reportDialog(BuildContext context) {
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.reportSubmitted,
    msg: L10n.of(context)!.reportTip,
    msgAlign: TextAlign.center,
    actions: [
      ElevatedButton(
        onPressed: () async {
          Navigator.pop(navigatorKey.currentContext!);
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
          L10n.of(context)!.close,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
          ),
        ),
      ),
    ],
  );
}

void captchaDialog({
  required BuildContext context,
  required Function() onConfirm,
}) async {
  SliderController controller = SliderController();
  if (Global.captchaImagePath != null) {
    context.loaderOverlay.show();
    await precacheImage(
      NetworkImage(
        Global.captchaImagePath!,
      ),
      context,
    );
    if (!context.mounted) return;
    context.loaderOverlay.hide();
  }
  showAdaptiveDialog(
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
            image: Global.captchaImagePath != null
                ? Image.network(
                    Global.captchaImagePath!,
                    fit: BoxFit.fitWidth,
                  )
                : Image.asset(
                    'assets/images/slider-photo-sample.jpeg',
                    fit: BoxFit.fitWidth,
                  ),
            colorBar: AppColor.primary.withOpacity(0.9),
            colorCaptChar: AppColor.primary.withOpacity(0.9),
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

void reviewSubmittedDialog({
  required BuildContext context,
  required String days,
  required String receipient,
  required Function() onClosed,
}) {
  Dialogs.materialDialog(
    context: context,
    customViewPosition: CustomViewPosition.BEFORE_ACTION,
    title: L10n.of(context)!.reviewSubmitted,
    msg: L10n.of(context)!.reviewPublish(days, receipient),
    actions: [
      ElevatedButton(
        onPressed: () {
          onClosed.call();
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
          L10n.of(context)!.close,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
          ),
        ),
      ),
    ],
  );
}

void unpublishedReviewDialog({
  required BuildContext context,
  required Review review,
  required String days,
}) async {
  Order order = await Order.getDealById(context: context, ids: review.dealId);
  bool isOwner = order.ownerId == GetIt.instance.get<User>().id;
  if (!context.mounted) return;
  Dialogs.materialDialog(
    context: context,
    customViewPosition: CustomViewPosition.BEFORE_ACTION,
    customView: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [
          Text.rich(
            TextSpan(
              style: const TextStyle(
                color: Colors.black,
                fontSize: 16,
              ),
              children: <TextSpan>[
                TextSpan(text: L10n.of(context)!.youReceive),
                TextSpan(text: review.reviewerName, style: const TextStyle(fontWeight: FontWeight.bold)),
                TextSpan(text: L10n.of(context)!.reviewFrom),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(
            height: 5,
          ),
          Text(
            capitalize(
              L10n.of(context)!.readReviewTip(
                days,
                isOwner ? L10n.of(context)!.doer : L10n.of(context)!.dealer,
              ),
            ),
            style: TextStyle(
              fontSize: 14,
              color: AppColor.paragraph,
            ),
            textAlign: TextAlign.center,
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
            child: OutlinedButton(
              style: OutlinedButton.styleFrom(
                backgroundColor: Colors.transparent,
              ),
              onPressed: () => Navigator.of(context).pop(),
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
                backgroundColor: AppColor.primary,
              ),
              onPressed: () async {
                Partner? partner;
                if (isOwner) {
                  partner = (await Order.fetchApplicantsData(id: order.id))[0][0];
                } else {
                  partner = (await Order.fetchOwnerData(id: order.id))[0];
                }
                Payment? payment = await Payment.fetchPaymentDetails(id: order.id);
                if (!context.mounted) return;
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ReviewScreen(
                      order: order,
                      partner: partner!,
                      payment: payment,
                      isOwner: isOwner,
                    ),
                  ),
                );
              },
              child: Text(
                L10n.of(context)!.goToReview,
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
