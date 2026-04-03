import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:loader_overlay/loader_overlay.dart';

import '../../jury/jury_dispute_api.dart';
import '../../jury/jury_party_case_screen.dart';

import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';
import '../../../l10n/l10n.dart';
import '../../../models/cancellation.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/payment.dart';
import '../../../models/translation.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../widgets/layout_box.dart';
import '../widgets/deal_record.dart';

import 'reply_screen.dart';
import 'static_records/cancelled_deal_screen.dart';
import 'waiting_deal_screen.dart';

class NotCompleteScreen extends StatefulWidget {
  final Order order;
  final Partner partner;
  final Payment? payment;
  const NotCompleteScreen({
    super.key,
    required this.order,
    required this.partner,
    required this.payment,
  });

  @override
  State<NotCompleteScreen> createState() => _NotCompleteScreenState();
}

class _NotCompleteScreenState extends State<NotCompleteScreen> {
  final TextEditingController _controller = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool validateReason = true;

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
    for (var reason in (await Order.getNotCompletedReason())) {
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
          L10n.of(context)!.notComplete,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              children: [
                LayoutBox(
                  title: '${L10n.of(context)!.propose}${L10n.of(context)!.notComplete}',
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${L10n.of(context)!.transactionNumber}: ',
                                  style: TextStyle(
                                    color: AppColor.title,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  widget.payment?.orderId ?? '',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            Row(
                              children: [
                                Text(
                                  '${L10n.of(context)!.startTime}: ',
                                  style: TextStyle(
                                    color: AppColor.title,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  localTimezone(widget.order.startTime) ?? '',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                            if (widget.order.completeTime != null) ...[
                              const SizedBox(
                                height: 5,
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.finishTime}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    localTimezone(widget.order.completeTime) ?? '',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                            ]
                          ],
                        )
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
                  title: L10n.of(context)!.notCompleteReason,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: validateReason ? Colors.transparent : const Color.fromARGB(255, 212, 58, 47),
                            ),
                            borderRadius: BorderRadius.circular(5),
                          ),
                          height: 120,

                          /// Fix when loading is required,
                          /// but the time is too quick for the animation of CircularProgressIndicator to be played out
                          child: FutureBuilder(
                              future: future,
                              builder: (context, snapshot) {
                                if (snapshot.connectionState == ConnectionState.done) {
                                  return GridView.count(
                                    primary: false,
                                    crossAxisCount: 3,
                                    mainAxisSpacing: 10,
                                    crossAxisSpacing: 10,
                                    childAspectRatio: (MediaQuery.of(context).size.width * 0.3) /
                                        (AppLocalization.currentLocale == SupportedLocale.en ? 53 : 40),
                                    padding: EdgeInsets.zero,
                                    children: reasonText.map((text) {
                                      int index = reasonText.indexOf(text);
                                      return Container(
                                        decoration: BoxDecoration(
                                          color: selectedReason[index] ? AppColor.primary : Colors.white,
                                          border: Border.all(color: AppColor.primary),
                                          borderRadius: BorderRadius.circular(5),
                                        ),
                                        child: TextButton(
                                          onPressed: () {
                                            setState(() {
                                              if (selectedReason[index]) {
                                                selectedReasonIds.remove(reasonId[index]);
                                              } else {
                                                selectedReasonIds.add(reasonId[index]);
                                              }
                                              selectedReason[index] = !selectedReason[index];
                                            });
                                          },
                                          child: Text(
                                            text,
                                            style: TextStyle(
                                              color: selectedReason[index] ? Colors.white : AppColor.primary,
                                              fontSize: 13,
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                        ),
                                      );
                                    }).toList(),
                                  );
                                } else {
                                  return const Center(
                                    child: CircularProgressIndicator(),
                                  );
                                }
                              }),
                        ),
                        validateReason
                            ? Container()
                            : Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: Text(
                            L10n.of(context)!.selectReasonException,
                            style: const TextStyle(
                              color: Color.fromARGB(255, 212, 58, 47),
                              fontSize: 13,
                            ),
                          ),
                        ),
                        Form(
                          key: _formKey,
                          child: TextFormField(
                            maxLength: 100,
                            controller: _controller,
                            onChanged: (_) => setState(() {
                              // to update the counterText
                            }),
                            maxLines: 5,
                            keyboardType: TextInputType.multiline,
                            decoration: OlDealInputDecoration(
                              counterText: '${_controller.text.length} / 100',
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
                const SizedBox(
                  height: 16,
                ),
                Text(
                  '*${L10n.of(context)!.notCompleteSubmitTip}',
                  style: TextStyle(
                    color: AppColor.paragraph,
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                  ),
                ),
                const SizedBox(
                  height: 10,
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
                        if (!_formKey.currentState!.validate()) return;
                        setState(() {
                          validateReason = selectedReason.contains(true);
                        });
                        if (!validateReason) {
                          return;
                        }
                        int? originalStatus = widget.order.acceptStatusId;
                        context.loaderOverlay.show();
                        await Order.getDealById(context: context, ids: widget.order.id).then((deal) async {
                          if ((deal as Order).acceptStatusId == 22 && deal.acceptStatusId != originalStatus) {
                            context.loaderOverlay.hide();
                            genericDialog(
                              context: context,
                              title: L10n.of(context)!.cannotNotComplete,
                              msg: L10n.of(context)!.doerFinished,
                              buttonText: L10n.of(context)!.checkNow,
                              onDismissed: () async {
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => WaitingDealScreen(
                                      order: deal,
                                      payment: deal.payment,
                                      partner: deal.finalApplicant!,
                                      isOwner: true,
                                    ),
                                  ),
                                );
                              },
                            );
                          } else if (deal.statusId == 12) {
                            Cancellation? cancellation =
                            await Cancellation.fetchById(id: deal.cancelRecord!.last['id']);
                            if (!context.mounted) return;
                            context.loaderOverlay.hide();
                            genericDialog(
                              context: context,
                              title: L10n.of(context)!.cannotNotComplete,
                              msg: L10n.of(context)!.doerCancelled,
                              buttonText: L10n.of(context)!.checkNow,
                              onDismissed: () async {
                                Payment? payment = await Payment.fetchPaymentDetails(
                                  dealId: deal.id,
                                  doerId: cancellation!.cancelUser.id,
                                );
                                if (!context.mounted) return;
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => CancelledDealScreen(
                                      order: deal,
                                      payment: payment,
                                      cancellation: cancellation,
                                      userId: deal.owner!.id,
                                    ),
                                  ),
                                );
                              },
                            );
                          } else {
                            await Order.notCompletedDeal(
                              id: widget.order.id,
                              comment: _controller.text == '' ? null : _controller.text,
                              reasonId: json.encode(selectedReasonIds),
                            ).then((notCompleted) async {
                              context.loaderOverlay.hide();
                              if (!context.mounted) return;
                              Navigator.of(context).pop();
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (context) => ReplyScreen(
                                    order: deal,
                                    partner: deal.finalApplicant!,
                                    payment: deal.payment,
                                    notCompleted: notCompleted!,
                                    isOwner: true,
                                  ),
                                ),
                              );
                            });
                          }
                        });
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: 300,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColor.primary,
                      side: BorderSide(color: AppColor.primary),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                    ),
                    onPressed: () async {
                      final go = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: Text(L10n.of(ctx)!.juryDisputeConfirmTitle),
                          content: Text(L10n.of(ctx)!.juryDisputeConfirmMsg),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: Text(L10n.of(ctx)!.cancel),
                            ),
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: Text(L10n.of(ctx)!.confirm),
                            ),
                          ],
                        ),
                      );
                      if (go != true || !context.mounted) {
                        return;
                      }
                      context.loaderOverlay.show();
                      final opened = await JuryDisputeApi.openDealCase(widget.order.id);
                      if (context.mounted) {
                        context.loaderOverlay.hide();
                      }
                      if (!context.mounted) {
                        return;
                      }
                      if (opened == null) {
                        return;
                      }
                      await Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (context) => JuryPartyCaseScreen.deal(
                            dealId: widget.order.id,
                          ),
                        ),
                      );
                    },
                    child: Text(L10n.of(context)!.disputeThisOrder),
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
