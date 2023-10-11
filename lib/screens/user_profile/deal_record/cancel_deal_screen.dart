import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../models/order.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/misc.dart';
import '../../order/view_order_screen.dart';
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
  bool _textException = false;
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
    for (var reason in (await Order.getCancellationReason(id: widget.order.id))) {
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
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      paymentId = (await Order.getDealPaymentDetails(id: widget.order.id))['id'];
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
        title: const Text(
          '取消合作',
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
                              '提出取消合作',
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
                                  '創建時間: ${DateFormat('yyyy-MM-dd hh:mm:ss').format(widget.order.createTime)}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(
                                  height: 8,
                                ),
                                isOwner
                                    ? const Text(
                                        '遞交取消合作後系統會為你把任務轉為<待申請>',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColor.primary,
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
                              '取消原因',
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
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '*請考慮才遞交，取消合作會記錄在你的個人評級檔案',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColor.paragraph,
                          fontStyle: FontStyle.italic,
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
                        context.loaderOverlay.show();
                        await Order.cancelDeal(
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
