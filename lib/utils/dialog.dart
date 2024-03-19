import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:slider_captcha/slider_captcha.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:material_dialogs/shared/types.dart';

import '../../../models/order.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../config/definition.dart';
import '../enums/supported_locale.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/partner.dart';
import '../models/search_query.dart';
import '../models/translation.dart';
import '../models/user.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/search/search_result_screen.dart';
import '../screens/user_profile/deal_record/all_record_screen.dart';
import '../screens/user_profile/deal_record/application_selection/application_selection_screen.dart';
import '../screens/user_profile/deal_record/cancel_deal_screen.dart';
import '../screens/user_profile/deal_record/do_deal_records_screen.dart';
import '../screens/user_profile/deal_record/not_complete_screen.dart';
import '../screens/user_profile/deal_record/post_deal_records_screen.dart';
import '../screens/user_profile/deal_record/review_screen.dart';
import '../screens/user_profile/deal_record/waiting_deal_screen.dart';
import '../services/local_storage.dart';
import '../styles/color.dart';
import '../widgets/navigation.dart';

import '../widgets/screen/view_order_screen.dart';
import 'location.dart';

/// Every dialogs / modals used in this project

// TODO refactor generic dialogs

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
                          color: AppColor.paragraph,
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
                        await Order.getDealById(context: context, ids: order.id).then((deal) async {
                          if ((deal as Order).applicantsId?.isEmpty ?? true) {
                            await Order.priceUpdate(id: order.id, price: price as double);
                            if (context.mounted) {
                              context.loaderOverlay.hide();
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (context) => const PostDealRecordsScreen(tabIndex: 1),
                                ),
                              );
                            }
                          } else {
                            Navigator.of(context).pop();
                            cannotSaveDialog(
                              navigatorKey.currentContext!,
                              order: order,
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
                    backgroundColor: AppColor.secondary,
                  ),
                  onPressed: () async {
                    errorMsg = null;
                    closeKeyboard();
                    if (!((formKey.currentState as FormState).validate())) {
                      return;
                    }
                    context.loaderOverlay.show();
                    await Order.getDealById(context: context, ids: order.id).then(
                      (deal) async {
                        if ((deal as Order).acceptStatusId == null) {
                          // Order cancelled -> accept status set to null
                          cancelledDealDialog(context);
                        } else {
                          await Order.finishDeal(
                            id: deal.id,
                            password: controller.text,
                          ).then((newDeal) {
                            if (!context.mounted) return;
                            Navigator.of(context).pop();
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ReviewScreen(
                                  order: newDeal ?? deal,
                                  partner: partner,
                                  payment: deal.payment,
                                  isOwner: true,
                                ),
                              ),
                            );
                            context.loaderOverlay.hide();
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
    title: L10n.of(context)!.apply800Alert,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    msg: '${remainingDistance.abs()} Km ${L10n.of(context)!.enter800Area}',
    msgAlign: TextAlign.center,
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

void applyConfirmationDialog({
  required BuildContext context,
  required Order order,
  SearchQuery? query,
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

  await Order.getDealById(
    context: context,
    ids: order.id,
  ).then((deal) async {
    if (Global.dealUpdateTime != null && (deal.updateTime as DateTime).isAfter(Global.dealUpdateTime!)) {
      newVersionDealDialog(
        context,
        order: deal,
        query: query,
      );
    } else {
      if (order.address != null && order.address?.radius != 0) {
        context.loaderOverlay.show();
        try {
          myLat = await getLat();
          myLng = await getLng();
        } catch (e) {
          if (!context.mounted) return;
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
                onPressed: () => Navigator.of(context).pop(),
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
          );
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
                          await Order.applyDeal(
                            id: order.id,
                            context: context,
                          ).then((success) {
                            if (success) {
                              Navigator.of(context).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) => const DealAppLayout(index: 0),
                                ),
                                (route) => false,
                              );
                            }
                            context.loaderOverlay.hide();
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
            );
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
                        await Order.applyDeal(
                          id: order.id,
                          context: context,
                        ).then((success) {
                          if (success) {
                            Navigator.of(context).pushAndRemoveUntil(
                              MaterialPageRoute(
                                builder: (context) => const DealAppLayout(index: 0),
                              ),
                              (route) => false,
                            );
                          }
                          context.loaderOverlay.hide();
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
      }
    }
  });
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
                        builder: (context) => const PostDealRecordsScreen(tabIndex: 0),
                      ),
                    );
                  } else {
                    cannotSaveDialog(
                      context,
                      order: order,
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
  required bool? doerFinish,
  required BuildContext context,
}) {
  Dialogs.materialDialog(
    context: context,
    title: doerFinish != null
        ? (doerFinish && isOwner)
            ? '${L10n.of(context)!.propose}${L10n.of(context)!.notComplete}'
            : L10n.of(context)!.proposeCancelDeal
        : '',
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msg: doerFinish != null
        ? (doerFinish && isOwner)
            ? '${L10n.of(context)!.sureNotComplete}\n*${L10n.of(context)!.notCompleteLimitTip}'
            : '${L10n.of(context)!.cancelDealConfirm}\n${L10n.of(context)!.cancelDealRecordTip}'
        : '',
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
                  await Order.getDealById(context: context, ids: order.id).then((deal) {
                    if ((deal as Order).acceptStatusId == 23 && deal.statusId == 15) {
                      genericDialog(
                        context: context,
                        title: '無法取消合作',
                        msg: '出單者已確認完成',
                        buttonText: isOwner ? L10n.of(context)!.checkNow : L10n.of(context)!.goToReview,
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
                    } else if (!((doerFinish ?? false) && isOwner) && deal.acceptStatusId == 22) {
                      genericDialog(
                        context: context,
                        title: '無法取消合作',
                        msg: '接單者已完成任務',
                        buttonText: isOwner ? L10n.of(context)!.checkNow : L10n.of(context)!.goToReview,
                        onDismissed: () {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (context) => WaitingDealScreen(
                                order: deal,
                                partner: partner,
                                isOwner: isOwner,
                                payment: deal.payment,
                                replyDetails: deal.replyDetails,
                              ),
                            ),
                          );
                        },
                      );
                    } else {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => doerFinish != null
                              ? (doerFinish && isOwner)
                                  ? NotCompleteScreen(
                                      order: deal,
                                      partner: partner,
                                      payment: deal.payment,
                                    )
                                  : CancelDealScreen(
                                      order: deal,
                                      isOwner: true,
                                      partner: partner,
                                    )
                              : Container(),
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

void maxNotCompleteCountDialog({
  required BuildContext context,
}) {
  Dialogs.materialDialog(
    context: context,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    title: L10n.of(context)!.proposeCancelDeal,
    msg: L10n.of(context)!.cannotComplainNotComplete,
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
                style: const TextStyle(
                  color: Colors.white,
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

void reminderDialog({
  required String msg,
  required BuildContext context,
}) {
  Dialogs.materialDialog(
    context: context,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    title: L10n.of(context)!.reminded,
    msg: msg,
    msgAlign: TextAlign.center,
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  L10n.of(context)!.zhHk,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                if (AppLocalization.currentLocale == SupportedLocale.zhHk)
                  Icon(
                    Icons.check,
                    color: AppColor.primary,
                  ),
              ],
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
                builder: (context) => const DealAppLayout(index: 0),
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  L10n.of(context)!.zhCH,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                if (AppLocalization.currentLocale == SupportedLocale.zhCn)
                  Icon(
                    Icons.check,
                    color: AppColor.primary,
                  ),
              ],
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
                builder: (context) => const DealAppLayout(index: 0),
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
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  L10n.of(context)!.en,
                  style: const TextStyle(
                    color: Colors.black,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                if (AppLocalization.currentLocale == SupportedLocale.en)
                  Icon(
                    Icons.check,
                    color: AppColor.primary,
                  ),
              ],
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
                builder: (context) => const DealAppLayout(index: 0),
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
                      Translation.fromFieldName('name', AppLocalization.countries![index])
                          .get(AppLocalization.currentLocale!),
                      style: const TextStyle(
                        color: Colors.black,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    if (AppLocalization.currentCountryCode == AppLocalization.countries![index]['code'])
                      Icon(
                        Icons.check,
                        color: AppColor.primary,
                      ),
                  ],
                ),
              ),
              onPressed: () {
                lstorage.write(key: 'country', value: AppLocalization.countries![index]['code']!);
                AppLocalization.currentCountryCode = AppLocalization.countries![index]['code'];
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
  required int id,
}) {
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
    msg: '${L10n.of(context)!.sureCancelApply}\n*${L10n.of(context)!.cancelApplyTip}',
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
                Navigator.of(context).pop();
                await Order.cancelApplication(id: id).then((success) {
                  if (success) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => const DealAppLayout(index: 4),
                      ),
                      (route) => false,
                    );
                  } else {
                    genericDialog(
                      context: context,
                      title: '無法取消申請',
                      msg: '您已經被選中為接單者',
                      onDismissed: () {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => const DoDealRecordsScreen(tabIndex: 1),
                          ),
                        );
                      },
                    );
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

void reportDialog(BuildContext context) {
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.reportSubmitted,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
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
            image: Image.network(
              Global.settings['captcha_image'],
              fit: BoxFit.fitWidth,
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

void reviewSubmittedDialog({
  required BuildContext context,
  required Function() onClosed,
}) {
  Dialogs.materialDialog(
    context: context,
    customViewPosition: CustomViewPosition.BEFORE_ACTION,
    title: L10n.of(context)!.reviewSubmitted,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    msg: L10n.of(context)!.reviewPublish,
    msgAlign: TextAlign.center,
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
          L10n.of(context)!.back,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
          ),
        ),
      ),
    ],
  );
}

void reviewNotPublishedDialog({
  required BuildContext context,
  required Order order,
  required Partner partner,
  required bool isOwner,
}) {
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.reviewFirst,
    msg: L10n.of(context)!.checkAfterReview,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    msgAlign: TextAlign.center,
    actions: [
      ElevatedButton(
        onPressed: () {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ReviewScreen(
                order: order,
                partner: partner,
                payment: order.payment,
                isOwner: isOwner,
              ),
            ),
          );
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
          L10n.of(context)!.goToReview,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
          ),
        ),
      ),
    ],
  );
}

void applyFailedDialog(
  BuildContext context, {
  SearchQuery? query,
}) {
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.cannotApply,
    msg: L10n.of(context)!.dealInactive,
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
          Navigator.of(context).pop();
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
  );
}

void cannotSaveDialog(
  BuildContext context, {
  required Order order,
}) {
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.cantSave,
    msg: L10n.of(context)!.userApplying,
    titleStyle: const TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w600,
    ),
    msgStyle: TextStyle(
      color: AppColor.paragraph,
    ),
    actions: [
      ElevatedButton(
        onPressed: () async {
          Navigator.of(context).pop();
          await Order.getDealById(context: context, ids: order.id).then((newOrder) {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => ApplicationSelectionScreen(order: newOrder),
              ),
            );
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
          L10n.of(context)!.checkNow,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
          ),
        ),
      ),
    ],
  );
}

void newVersionDealDialog(
  BuildContext context, {
  required Order order,
  SearchQuery? query,
}) async {
  Dialogs.materialDialog(
    context: context,
    title: L10n.of(context)!.newVersionDeal,
    msg: L10n.of(context)!.dealerEdited,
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
                order: order,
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
                  if (!GetIt.instance.get<User>().isLoggedIn) {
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
              ),
            ),
          );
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
          L10n.of(context)!.refresh,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 13,
          ),
        ),
      ),
    ],
  );
}

void locationDisabledDialog(BuildContext context) {
  Dialogs.materialDialog(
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
    actions: [
      ElevatedButton(
        onPressed: () => Navigator.of(context).pop(),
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

void cancelledDealDialog(BuildContext context) {
  Dialogs.materialDialog(
    context: context,
    title: '無法完成',
    msg: '接單者已取消合作',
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
          Navigator.of(context).pop();
          Navigator.of(context).pop();
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const PostDealRecordsScreen(tabIndex: 4),
            ),
          );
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
          Navigator.of(context).pop();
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
