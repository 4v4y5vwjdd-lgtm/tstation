import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/misc.dart';
import '../../order/view_order_screen.dart';
import '../widgets/deal_record.dart';
import 'waiting_deal_screen.dart';

class NotCompleteScreen extends StatefulWidget {
  final Order order;
  final Partner partner;
  final Map<String, dynamic> paymentDetails;
  const NotCompleteScreen({
    super.key,
    required this.order,
    required this.partner,
    required this.paymentDetails,
  });

  @override
  State<NotCompleteScreen> createState() => _NotCompleteScreenState();
}

class _NotCompleteScreenState extends State<NotCompleteScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _textException = false;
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
      reasonText.add(reason['name']['zh-Hant']);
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
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          '沒有完成',
          style: TextStyle(fontSize: 18.0, color: Colors.white),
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
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text(
                              '提出沒有完成',
                              style: TextStyle(
                                fontSize: 18,
                                color: AppColor.primary,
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
                                  '交易編號: ${widget.order.id}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '創建時間: ${getCurrentTimezone(widget.order.createTime)}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '接受時間: ${getCurrentTimezone(DateTime.parse(widget.paymentDetails['created_at']))}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '做者完成: ${getCurrentTimezone(DateTime.parse(widget.paymentDetails['finish_deal_at']))}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            )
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
                      const Padding(
                        padding: EdgeInsets.all(8.0),
                        child: Text(
                          '任務資料',
                          style: TextStyle(
                            fontSize: 18,
                            color: AppColor.primary,
                          ),
                        ),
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
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ViewOrderScreen(order: widget.order),
                              ),
                            );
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
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text(
                              '沒有完成理由',
                              style: TextStyle(
                                fontSize: 18,
                                color: AppColor.primary,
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
                              margin: const EdgeInsets.only(bottom: 8),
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
                                        childAspectRatio: (MediaQuery.of(context).size.width * 0.3) / 40,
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
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      );
                                    } else {
                                      return const Center(
                                        child: CircularProgressIndicator.adaptive(),
                                      );
                                    }
                                  }),
                            ),
                            validateReason
                                ? Container()
                                : const Padding(
                                    padding: EdgeInsets.only(bottom: 8.0),
                                    child: Text(
                                      '請選擇原因',
                                      style: TextStyle(
                                        color: Color.fromARGB(255, 212, 58, 47),
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                            Stack(
                              children: [
                                Container(
                                  width: MediaQuery.of(context).size.width,
                                  padding: EdgeInsets.only(
                                    bottom: _textException ? 25 : 10,
                                  ),

                                  /// Custom validator for removing the message's default leading padding
                                  /// See: https://stackoverflow.com/questions/71654017/flutter-is-it-possible-to-change-textformfield-errortext-padding
                                  child: TextFormField(
                                    validator: (value) {
                                      _textException = false;
                                      if (value!.length > 800) {
                                        _textException = true;
                                        return null;
                                      }
                                      return null;
                                    },
                                    textCapitalization: TextCapitalization.sentences,
                                    controller: _controller,
                                    maxLines: 5,
                                    minLines: 5,
                                    keyboardType: TextInputType.multiline,
                                    decoration: InputDecoration(
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 12,
                                      ),
                                      hintText: '詳細説明...',
                                      hintStyle: TextStyle(
                                        color: AppColor.paragraph.withOpacity(0.9),
                                        fontSize: 14,
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: _textException ? const Color.fromARGB(255, 212, 58, 47) : Colors.grey,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          width: 1.8,
                                          color:
                                              _textException ? const Color.fromARGB(255, 212, 58, 47) : AppColor.theme,
                                        ),
                                      ),
                                    ),
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ),
                                _textException
                                    ? const Positioned(
                                        bottom: 0,
                                        child: Text(
                                          '説明不可多於800個字元',
                                          style: TextStyle(
                                            color: Color.fromARGB(255, 201, 55, 44),
                                            fontSize: 13,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      )
                                    : Container()
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 16,
                ),
                Text(
                  '*請與做者協商解決才提出沒有完成',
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
                      backgroundColor: AppColor.primary.withOpacity(0.7),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      label: const Text(
                        '遞交',
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                      onPressed: () async {
                        closeKeyboard();
                        setState(() {
                          validateReason = selectedReason.contains(true);
                        });
                        if (!validateReason || _textException) {
                          return;
                        }
                        Order? newOrder;
                        Map<String, dynamic>? replyDetails;
                        context.loaderOverlay.show();
                        await Order.notCompletedDeal(
                          id: widget.order.id,
                          comment: _controller.text == '' ? null : _controller.text,
                          reasonId: json.encode(selectedReasonIds),
                        ).then((value) async {
                          newOrder = await Order.getDealById(id: widget.order.id);
                          replyDetails = await Order.getDealReplyDetails(id: widget.order.id);
                          setState(() {});
                        });
                        if (context.mounted) {
                          context.loaderOverlay.hide();
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (context) => WaitingDealScreen(
                                order: newOrder ?? widget.order,
                                partner: widget.partner,
                                isOwner: true,
                                paymentDetails: widget.paymentDetails,
                                replyDetails: replyDetails,
                              ),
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
