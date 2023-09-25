import 'package:flutter/material.dart';

import '../../../models/order.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../styles/text.dart';
import '../../order/view_order_screen.dart';
import '../widgets/deal_record.dart';

class ReplyScreen extends StatefulWidget {
  final Order order;
  const ReplyScreen({super.key, required this.order});

  @override
  State<ReplyScreen> createState() => _ReplyScreenState();
}

class _ReplyScreenState extends State<ReplyScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _textException = false;
  bool agree = true;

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
          '發Deal内容',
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
                              '取消合作',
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
                                  '交易編號: 3',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '創建時間: 2023-08-31 10:40:59',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '付款編號: 2',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '付款方式: 支付寶',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '付款時間: 2023-08-31 13:15:34',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '取消合作: 2023-09-04 13:10:07',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '提出取消: 做者',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                const Text(
                                  '系統已為你把任務轉為<待申請>',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColor.primary,
                                  ),
                                ),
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
                                builder: (context) =>
                                    ViewOrderScreen(order: widget.order),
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
                            Row(
                              children: [
                                const Text(
                                  '提出-[做者]',
                                  style: TextStyle(
                                    color: AppColor.primary,
                                    fontSize: 14,
                                  ),
                                ),
                                TextButton(
                                  onPressed: () {},
                                  child: const UnderlineText(
                                    text: 'User1234',
                                    style: TextStyle(
                                      color: AppColor.primary, fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      // color: widget.isSelected ? Colors.white : AppColor.primary,
                                    ),
                                    color: AppColor.primary,
                                  ),
                                )
                              ],
                            ),
                            Row(
                              children: [
                                const Text(
                                  '原因: ',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColor.primary,
                                  ),
                                ),
                                Text(
                                  '#申請錯',
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: AppColor.paragraph,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            const Text(
                              '詳細説明: ',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.primary,
                              ),
                            ),
                            Text(
                              '沒有詳細回應',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.paragraph,
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            const Text(
                              '做出回應: ',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.primary,
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Container(
                                  width:
                                      MediaQuery.of(context).size.width * 0.3,
                                  height: 35,
                                  decoration: BoxDecoration(
                                    color:
                                        agree ? AppColor.primary : Colors.white,
                                    border: Border.all(color: AppColor.primary),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: TextButton(
                                    onPressed: () {
                                      setState(() {
                                        agree = true;
                                      });
                                    },
                                    child: Text(
                                      '同意',
                                      style: TextStyle(
                                        color: agree
                                            ? Colors.white
                                            : AppColor.primary,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  width:
                                      MediaQuery.of(context).size.width * 0.3,
                                  height: 35,
                                  decoration: BoxDecoration(
                                    color: !agree
                                        ? AppColor.primary
                                        : Colors.white,
                                    border: Border.all(color: AppColor.primary),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: TextButton(
                                    onPressed: () {
                                      setState(() {
                                        agree = false;
                                      });
                                    },
                                    child: Text(
                                      '不同意',
                                      style: TextStyle(
                                        color: !agree
                                            ? Colors.white
                                            : AppColor.primary,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                )
                              ],
                            ),
                            const SizedBox(
                              height: 10,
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
                                    autovalidateMode: AutovalidateMode.always,
                                    validator: (value) {
                                      _textException = false;
                                      if (value!.length > 800) {
                                        _textException = true;
                                        return null;
                                      }
                                      return null;
                                    },
                                    textCapitalization:
                                        TextCapitalization.sentences,
                                    controller: _controller,
                                    maxLines: 5,
                                    minLines: 5,
                                    keyboardType: TextInputType.multiline,
                                    decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 12,
                                      ),
                                      hintText: '詳細回應...',
                                      hintStyle: TextStyle(
                                        color:
                                            AppColor.paragraph.withOpacity(0.9),
                                        fontSize: 14,
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: _textException
                                              ? const Color.fromARGB(
                                                  255, 212, 58, 47)
                                              : Colors.grey,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          width: 1.8,
                                          color: _textException
                                              ? const Color.fromARGB(
                                                  255, 212, 58, 47)
                                              : AppColor.theme,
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
                                            color: Color.fromARGB(
                                                255, 201, 55, 44),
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
                  padding: const EdgeInsets.only(bottom: 16),
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {});
                      if (_textException) {
                        return;
                      }
                      Navigator.of(context).pop();
                    },
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      fixedSize: Size(MediaQuery.of(context).size.width, 20),
                      backgroundColor: AppColor.primary,
                    ),
                    child: const Text(
                      '遞交',
                      style: TextStyle(color: Colors.white),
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
