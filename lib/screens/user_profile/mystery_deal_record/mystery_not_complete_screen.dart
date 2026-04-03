import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/mystery_order.dart';
import '../../../models/mystery_payment.dart';
import '../../../models/order.dart';
import '../../../models/translation.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/misc.dart';
import '../../../widgets/layout_box.dart';
import '../../jury/jury_dispute_api.dart';
import '../../jury/jury_party_case_screen.dart';
import '../../order/apis/mystery_order_api.dart';
import '../widgets/mystery_deal_record.dart';
import 'mystery_reply_screen.dart';


class MysteryNotCompleteScreen extends StatefulWidget {
  final MysteryOrder order;
  // final Partner partner;
  final MysteryDeal deal;
  final MysteryPayment? payment;
  const MysteryNotCompleteScreen({
    super.key,
    required this.order,
    required this.deal,
    required this.payment
    // required this.partner,

  });

  @override
  State<MysteryNotCompleteScreen> createState() => _MysteryNotCompleteScreenState();
}

class _MysteryNotCompleteScreenState extends State<MysteryNotCompleteScreen> {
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
                                  '${L10n.of(context)!.orderNumber}: ',
                                  style: TextStyle(
                                    color: AppColor.title,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${widget.payment?.orderId}',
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

                                  localTimezone(widget.order.createdAt!) ?? '',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),

                            if (widget.order.completedAt != null) ...[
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
                                    localTimezone(widget.order.completedAt) ?? '',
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
                  title: widget.deal.isMystery ? L10n.of(context)!.mysteryDetail: L10n.of(context)!.serviceDetail,
                  // 加载盲盒详情
                  child: MysteryDealRecord(
                    deal: widget.deal,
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
                      // 提交争议
                      onPressed: () async {
                        closeKeyboard();
                        if (!_formKey.currentState!.validate()) return;
                        setState(() {
                          validateReason = selectedReason.contains(true);
                        });
                        if (!validateReason) {
                          return;
                        }
                        // 提出争议
                        await MysteryOrderApi.notCompletedOrder(
                          id: widget.order.id,
                          comment: _controller.text == '' ? null : _controller.text,
                          reasonId: json.encode(selectedReasonIds),
                        ).then((notCompleted) async {
                          context.loaderOverlay.hide();
                          if (!context.mounted) return;
                          Navigator.of(context).pop();
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              //  回复界面
                              builder: (context) => MysteryReplyScreen(
                                order: widget.order,
                                partner: widget.deal.owner!,
                                notCompleted: notCompleted!,
                                isOwner: false,
                                deal: widget.deal,
                              ),
                            ),
                          );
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
                      final opened = await JuryDisputeApi.openCase(widget.order.id);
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
                          builder: (context) => JuryPartyCaseScreen.mystery(
                            mysteryOrderId: widget.order.id,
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
