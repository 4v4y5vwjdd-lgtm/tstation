import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../../config/definition.dart';
import '../../../enums/mystery_order_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_order.dart';
import '../../../models/mystery_payment.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/translation.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../../../widgets/layout_box.dart';
import '../../../widgets/mystery_details_box.dart';
import '../../authentication/authentication_screen.dart';
import '../../order/apis/mystery_order_api.dart';
import '../deal_record/partner_do_deal_screen.dart';
import '../deal_record/partner_post_deal_screen.dart';
import '../deal_record/post_mystery_screen.dart';
import 'waiting_mystery_screen.dart';

GetIt _getIt = GetIt.instance;

class CancelMysteryScreen extends StatefulWidget {
  final MysteryOrder order;
  final Partner partner;
  final MysteryPayment? payment;
  final bool isOwner;
  const CancelMysteryScreen({
    super.key,
    required this.order,
    required this.isOwner,
    required this.partner,
    required this.payment,
  });

  @override
  State<CancelMysteryScreen> createState() => _CancelMysteryScreenState();
}

class _CancelMysteryScreenState extends State<CancelMysteryScreen> {
  final TextEditingController _controller = TextEditingController();
  final GlobalKey _formKey = GlobalKey<FormState>();
  bool validateReason = true;
  final User _user = _getIt.get<User>();

  List<String> reasonText = [];
  List<int> reasonId = [];
  late List<bool> selectedReason = List.generate(reasonText.length, (index) => false);
  List<int> selectedReasonIds = [];

  late DateTime _startTime;
  final Duration minimumTime = const Duration(milliseconds: 700);
  late Future<void> future;

  Future<void> fetchReasons() async {
    setState(() {
      _startTime = DateTime.now();
    });
    reasonText.clear();
    reasonId.clear();
    for (var reason in (await Order.getMysteryCancellationReason(id: widget.order.id))) {
      reasonText.add(Translation.fromFieldName('name', reason).get(AppLocalization.currentLocale!));
      reasonId.add(reason['id']);
    }
    final elapsedTime = DateTime.now().difference(_startTime);
    final remainingTime = minimumTime - elapsedTime;
    if (remainingTime.isNegative) {
      return;
    } else {
      await Future.delayed(remainingTime);
      return;
    }
  }

  @override
  void initState() {
    future = fetchReasons();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    bool isOwner = widget.order.owner?.id == _user.id;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          L10n.of(context)!.orderContent,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        top: false,
        child: ScrollConfiguration(
          behavior: DisableScrollGlow(),
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  LayoutBox(
                    title: L10n.of(context)!.proposeCancelDeal,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.orderNumber}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    widget.order.orderNo ?? widget.payment?.orderId ?? widget.order.id.toString(),
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                              if (!isOwner) ...[
                                const SizedBox(
                                  height: 5,
                                ),
                                SizedBox(
                                  width: MediaQuery.of(context).size.width * 0.9,
                                  child: Text(
                                    L10n.of(context)!.afterCancelDealTip,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColor.paragraph,
                                    ),
                                    maxLines: 2,
                                  ),
                                )
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  /*LayoutBox(
                  title: L10n.of(context)!.dealDetail,
                  child: MysteryOrderDetailCard(
                    order: widget.order,
                    isPublisher: widget.order.owner?.id == _user.id,
                  ),
                ),*/
                  MysteryDetailsBox(
                    order: widget.order,
                    isOwner: isOwner,
                    counterparty: widget.partner,
                    showBackground: false,
                  ),
                  const SizedBox(
                    height: 10,
                  ),
                  LayoutBox(
                    title: L10n.of(context)!.cancelReasons,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          FutureBuilder(
                              future: future,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.done) {
                                  return AlignedGridView.count(
                                    primary: false,
                                    shrinkWrap: true,
                                    padding: EdgeInsets.zero,
                                    itemCount: reasonText.length,
                                    crossAxisCount: 3,
                                    itemBuilder: (context, index) {
                                      return Container(
                                        margin: const EdgeInsets.all(5),
                                        decoration: BoxDecoration(
                                          color: selectedReason[index] ? AppColor.primary : Colors.white,
                                          border: Border.all(
                                            color: validateReason ? AppColor.primary : AppColor.error,
                                            width: validateReason ? 1 : 1.5,
                                          ),
                                          borderRadius: BorderRadius.circular(5),
                                        ),
                                        child: TextButton(
                                          style: TextButton.styleFrom(
                                            padding: const EdgeInsets.all(8),
                                            minimumSize: Size.zero,
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          ),
                                          onPressed: () {
                                            setState(() {
                                              validateReason = true;
                                              if (selectedReason[index]) {
                                                selectedReasonIds.remove(reasonId[index]);
                                              } else {
                                                selectedReasonIds.add(reasonId[index]);
                                              }
                                              selectedReason[index] = !selectedReason[index];
                                            });
                                          },
                                          child: Text(
                                            reasonText[index],
                                            style: TextStyle(
                                              color: selectedReason[index] ? Colors.white : AppColor.primary,
                                              fontSize: 14,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                } else {
                                  return const SizedBox(
                                    height: 100,
                                    child: Center(
                                      child: CircularProgressIndicator(),
                                    ),
                                  );
                                }
                              }),
                          validateReason
                              ? Container()
                              : Text(
                            L10n.of(context)!.selectReasonException,
                            style: const TextStyle(
                              color: Color.fromARGB(255, 212, 58, 47),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Form(
                            key: _formKey,
                            child: TextFormField(
                              autovalidateMode: AutovalidateMode.onUserInteraction,
                              maxLength: 500,
                              controller: _controller,
                              onChanged: (_) => setState(() {
                                // to update the counterText
                              }),
                              maxLines: 5,
                              keyboardType: TextInputType.multiline,
                              decoration: OlDealInputDecoration(
                                counterText: '${_controller.text.length} / 500',
                                counterStyle: TextStyle(
                                  color: AppColor.paragraph,
                                ),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10.0,
                                  horizontal: 10.0,
                                ),
                                hintText: L10n.of(context)!.comment,
                                hintStyle: const TextStyle(
                                  fontSize: 15,
                                ),
                              ),
                              style: const TextStyle(
                                fontSize: 15,
                              ),
                              minLines: 5,
                              validator: (value) {
                                if (value == null || value.isEmpty || value.length < 10) {
                                  return L10n.of(context)!.commentLimit;
                                }
                                return null;
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Expanded(
                          child: Text(
                            '*${L10n.of(context)!.considerBeforeSubmitting}, ${L10n.of(context)!.cancelDealRecordTip[1].toLowerCase()}${(L10n.of(context)!.cancelDealRecordTip).substring(2)}',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppColor.paragraph,
                              fontStyle: FontStyle.italic,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 300,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: FloatingActionButton.extended(
                        // Disable scaling animation
                        heroTag: null,
                        elevation: 0,
                        highlightElevation: 0,
                        backgroundColor: AppColor.primary,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                        label: Text(
                          L10n.of(context)!.submit,
                          style: const TextStyle(
                            color: Colors.white,
                          ),
                        ),
                        onPressed: () async {
                          closeKeyboard();
                          final order =
                          await MysteryOrderApi.getOrderById(orderId: widget.order.id);
                          if (!context.mounted) return;

                          if (order.orderStatus == MysteryOrderStatus.confirm.id ||
                              order.orderStatus == MysteryOrderStatus.rate.id) {
                            genericDialog(
                              context: context,
                              title: L10n.of(context)!.cannotCancel,
                              msg: isOwner ? L10n.of(context)!.doerFinished : L10n.of(context)!.dealerConfirmed,
                              buttonText: isOwner ? L10n.of(context)!.checkNow : L10n.of(context)!.goToReview,
                              onDismissed: () {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => !isOwner
                                        ? WaitingMysteryScreen(
                                      order: order,
                                      partner: widget.partner,
                                      isApplicant: !isOwner,
                                      payment: widget.payment,
                                    )
                                        : PostMysteryScreen(tabIndex: 3),
                                  ),
                                );
                              },
                            );
                            return;
                          }

                          if (order.orderStatus == MysteryOrderStatus.cancel.id) {
                            genericDialog(
                              context: context,
                              title: L10n.of(context)!.cannotCancel,
                              msg: L10n.of(context)!.partnerCancelled,
                              buttonText: L10n.of(context)!.checkNow,
                              onDismissed: () async {},
                            );
                            return;
                          }

                          // 待支付未付款：cancelApply（不写 DealCancellation）；其余状态仍 cancelOrder
                          if (order.orderStatus == MysteryOrderStatus.pending.id) {
                            try {
                              context.loaderOverlay.show();
                              await MysteryOrderApi.cancelApply(orderId: widget.order.id);
                              if (context.mounted) {
                                Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                                  MaterialPageRoute(
                                    builder: (context) => isOwner
                                        ? PartnerDoDealScreen(
                                      tabIndex: 2,
                                      partnerId: _user.id!,
                                    )
                                        : PartnerPostDealScreen(
                                      tabIndex: 1,
                                      partnerId: _user.id!,
                                    ),
                                  ),
                                      (route) => route.isFirst,
                                );
                              }
                            } catch (e, s) {
                              _getIt.get<Logger>().e(e, stackTrace: s);
                              if (context.mounted) {
                                AppToast.alert(L10n.of(context)!.unknownError);
                              }
                            } finally {
                              if (context.mounted) {
                                context.loaderOverlay.hide();
                              }
                            }
                            return;
                          }

                          setState(() {
                            validateReason = selectedReason.contains(true);
                          });
                          if (!((_formKey.currentState as FormState).validate())) {
                            return;
                          }
                          if (!validateReason) {
                            return;
                          }

                          final String? comment =
                          _controller.text == '' ? null : _controller.text;
                          final String reasons = json.encode(selectedReasonIds);
                          try {
                            context.loaderOverlay.show();
                            await MysteryOrderApi.cancelOrder(
                              orderId: widget.order.id,
                              comment: comment,
                              reasonId: reasons,
                            );
                            if (context.mounted) {
                              Navigator.of(context, rootNavigator: true).pushAndRemoveUntil(
                                MaterialPageRoute(
                                  builder: (context) => isOwner
                                      ? PartnerDoDealScreen(
                                    tabIndex: 2,
                                    partnerId: _user.id!,
                                  )
                                      : PartnerPostDealScreen(
                                    tabIndex: 1,
                                    partnerId: _user.id!,
                                  ),
                                ),
                                    (route) => route.isFirst,
                              );
                            }
                          } catch (e, s) {
                            _getIt.get<Logger>().e(e, stackTrace: s);
                          } finally {
                            if (context.mounted) context.loaderOverlay.hide();
                          }
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
