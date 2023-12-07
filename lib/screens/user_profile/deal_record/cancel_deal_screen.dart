import 'dart:convert';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/payment.dart';
import '../../../models/translation.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../widgets/deal_record.dart';

import 'do_deal_records_screen.dart';
import 'post_deal_records_screen.dart';

GetIt _getIt = GetIt.instance;

class CancelDealScreen extends StatefulWidget {
  final Order order;
  final bool isOwner;
  const CancelDealScreen({
    super.key,
    required this.order,
    required this.isOwner,
  });

  @override
  State<CancelDealScreen> createState() => _CancelDealScreenState();
}

class _CancelDealScreenState extends State<CancelDealScreen> {
  final TextEditingController _controller = TextEditingController();
  bool validateReason = true;
  int? paymentId;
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
    for (var reason in (await Order.getCancellationReason(context, id: widget.order.id))) {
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
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(Duration.zero, () async {
        paymentId = (await Payment.fetchPaymentDetails(context, id: widget.order.id))?.id;
      });
      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    bool isOwner = widget.order.ownerId == _user.id;
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          L10n.of(context)!.cancelDeal,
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
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color.fromRGBO(255, 255, 255, 1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.18),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              L10n.of(context)!.proposeCancelDeal,
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.9,
                        height: 1.2,
                        color: AppColor.secondary,
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '${L10n.of(context)!.transactionNumber}: ${widget.order.id}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                AppLocalization.currentLocale == SupportedLocale.en
                                    ? const SizedBox(
                                        height: 3,
                                      )
                                    : Container(),
                                Text(
                                  '${L10n.of(context)!.createdAt}: ${DateFormat('yyyy-MM-dd hh:mm:ss').format(widget.order.createTime)}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(
                                  height: 8,
                                ),
                                isOwner
                                    ? SizedBox(
                                        width: MediaQuery.of(context).size.width * 0.9,
                                        child: Text(
                                          L10n.of(context)!.afterCancelDealTip,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColor.primary,
                                          ),
                                          maxLines: 2,
                                        ),
                                      )
                                    : Container(),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color.fromRGBO(255, 255, 255, 1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.18),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              L10n.of(context)!.dealDetail,
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.9,
                        height: 1.2,
                        color: AppColor.secondary,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: DealRecord(
                          order: widget.order,
                          disableDate: true,
                          onTap: () async {
                            if ((await Connectivity().checkConnectivity()) != ConnectivityResult.none &&
                                context.mounted) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ViewOrderScreen(
                                    order: widget.order,
                                  ),
                                ),
                              );
                            } else {
                              AppToast.alert(L10n.of(context)!.noConnection);
                            }
                          },
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color.fromRGBO(255, 255, 255, 1),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.18),
                        spreadRadius: 1,
                        blurRadius: 2,
                        offset: const Offset(0, 0),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              L10n.of(context)!.cancelReasons,
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        width: MediaQuery.of(context).size.width * 0.9,
                        height: 1.2,
                        color: AppColor.secondary,
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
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
                              height: 125,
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
                                                  fontWeight: FontWeight.w400,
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
                            TextFormField(
                              maxLength: 800,
                              controller: _controller,
                              onChanged: (_) => setState(() {
                                // to update the counterText
                              }),
                              maxLines: 5,
                              keyboardType: TextInputType.multiline,
                              decoration: OlDealInputDecoration(
                                counterText: '${_controller.text.length} / 800',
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
                              validator: (String? value) => null,
                            ),
                          ],
                        ),
                      ),
                    ],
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
                      backgroundColor: AppColor.primary.withOpacity(0.7),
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
                        if (!validateReason) {
                          return;
                        }
                        context.loaderOverlay.show();
                        await Order.cancelDeal(
                          context,
                          id: widget.order.id,
                          comment: _controller.text == '' ? null : _controller.text,
                          reasonId: json.encode(selectedReasonIds),
                        );
                        if (context.mounted) {
                          context.loaderOverlay.hide();
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (context) => widget.isOwner
                                  ? const PostDealRecordsScreen(tabIndex: 2)
                                  : const DoDealRecordsScreen(tabindex: 1),
                            ),
                          );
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
    );
  }
}
