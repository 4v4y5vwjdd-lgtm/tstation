import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../models/cancellation.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/payment.dart';
import '../../../models/translation.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../widgets/layout_box.dart';
import '../../../widgets/navigation.dart';
import '../widgets/deal_record.dart';

import 'partner_do_deal_screen.dart';
import 'review_screen.dart';
import 'static_records/cancelled_deal_screen.dart';
import 'waiting_deal_screen.dart';

GetIt _getIt = GetIt.instance;

class CancelDealScreen extends StatefulWidget {
  final Order order;
  final Partner partner;
  final bool isOwner;
  const CancelDealScreen({
    super.key,
    required this.order,
    required this.isOwner,
    required this.partner,
  });

  @override
  State<CancelDealScreen> createState() => _CancelDealScreenState();
}

class _CancelDealScreenState extends State<CancelDealScreen> {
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
    for (var reason in (await Order.getCancellationReason(id: widget.order.id))) {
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
                                    widget.order.dealId,
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                              if (isOwner) ...[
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
                  LayoutBox(
                    title: L10n.of(context)!.dealDetail,
                    child: DealRecord(
                      order: widget.order,
                      disableDate: true,
                    ),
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
                          setState(() {
                            validateReason = selectedReason.contains(true);
                          });
                          if (!((_formKey.currentState as FormState).validate())) {
                            return;
                          }
                          if (!validateReason) {
                            return;
                          }
                          await Order.getDealById(context: context, ids: widget.order.id).then((deal) async {
                            if ((deal as Order).acceptStatusId == 22 || deal.statusId == 15) {
                              genericDialog(
                                context: context,
                                title: L10n.of(context)!.cannotCancel,
                                msg: isOwner ? L10n.of(context)!.doerFinished : L10n.of(context)!.dealerConfirmed,
                                buttonText: isOwner ? L10n.of(context)!.checkNow : L10n.of(context)!.goToReview,
                                onDismissed: () {
                                  Navigator.of(context).pushReplacement(
                                    MaterialPageRoute(
                                      builder: (context) => isOwner
                                          ? WaitingDealScreen(
                                        order: deal,
                                        partner: widget.partner,
                                        isOwner: isOwner,
                                        payment: deal.payment,
                                      )
                                          : ReviewScreen(
                                        order: deal,
                                        partner: widget.partner,
                                        payment: deal.payment,
                                        isOwner: isOwner,
                                      ),
                                    ),
                                  );
                                },
                              );
                            } else if (deal.acceptStatusId == null || deal.acceptStatusId == 25) {
                              genericDialog(
                                context: context,
                                title: L10n.of(context)!.cannotCancel,
                                msg: L10n.of(context)!.partnerCancelled,
                                buttonText: L10n.of(context)!.checkNow,
                                onDismissed: () async {
                                  await Order.getDealById(context: context, ids: deal.id).then((newOrder) async {
                                    Cancellation? cancellation = await Cancellation.fetchById(id: (newOrder as Order).cancelRecord!.last['id']);
                                    Payment? payment = await Payment.fetchPaymentDetails(
                                      dealId: newOrder.id,
                                      doerId: _user.id == newOrder.owner?.id ? cancellation!.cancelUser.id : cancellation!.partner.id,
                                    );
                                    if (!context.mounted) return;
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(
                                        builder: (context) => CancelledDealScreen(
                                          order: newOrder,
                                          payment: payment,
                                          cancellation: cancellation,
                                          userId: _user.id!,
                                          onWillPop: () {
                                            Navigator.of(context).pushAndRemoveUntil(
                                              MaterialPageRoute(
                                                builder: (context) => const DealAppLayout(index: 4),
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
                              String? comment = _controller.text == '' ? null : _controller.text;
                              String reasons = json.encode(selectedReasonIds);
                              if (widget.isOwner) {
                                afterCancelDialog(
                                  context,
                                  order: deal,
                                  comment: comment,
                                  reasons: reasons,
                                );
                              } else {
                                context.loaderOverlay.show();
                                await Order.cancelDeal(
                                  id: deal.id,
                                  comment: comment,
                                  reasonId: reasons,
                                );
                                // TODO user_cancel 用户取消退款

                                if (context.mounted) {
                                  context.loaderOverlay.hide();
                                  Navigator.of(context).pushAndRemoveUntil(
                                    MaterialPageRoute(
                                      builder: (context) => PartnerDoDealScreen(
                                        tabIndex: 2,
                                        partnerId: _user.id!,
                                      ),
                                    ),
                                        (route) => route.isFirst,
                                  );
                                }
                              }
                            }
                          });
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
