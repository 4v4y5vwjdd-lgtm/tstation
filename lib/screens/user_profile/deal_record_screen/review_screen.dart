import '../../../config/definition.dart';
import '../../../models/order.dart';
import '../../order/view_order_screen.dart';
import '../widgets/deal_record.dart';
import '../../../styles/scroll_behavior.dart';
import 'package:flutter/material.dart';

import '../../../widgets/horizontal_icon_text_button.dart';
import '../widgets/rating_bar.dart';

class ReviewScreen extends StatefulWidget {
  final Order order;
  const ReviewScreen({super.key, required this.order});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  bool _reviewTextExeption = false;
  final TextEditingController _reviewTextController = TextEditingController();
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
                              '待評價',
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
                                  ),
                                ),
                                Text(
                                  '創建時間: 2023-08-31 10:40:59',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                  ),
                                ),
                                Text(
                                  '付款編號: 2',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                  ),
                                ),
                                Text(
                                  '付款方式: 支付寶',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                  ),
                                ),
                                Text(
                                  '付款時間: 2023-08-31 13:15:34',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                  ),
                                ),
                                Text(
                                  '做者完成: 2023-08-31 17:44:44',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                  ),
                                ),
                                Text(
                                  '確認時間: 2023-08-31 17:44:44',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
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
                          deal: widget.order,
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
                              '評價做DEAL者 - User1234',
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
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                HorizontalIconTextButton(
                                  image: 'assets/images/btn/king.png',
                                  text: '好評',
                                  isSelected: true,
                                  onTap: () {},
                                ),
                                HorizontalIconTextButton(
                                  image: 'assets/images/btn/pro.png',
                                  text: '中評',
                                  isSelected: false,
                                  onTap: () {},
                                ),
                                HorizontalIconTextButton(
                                  image: 'assets/images/btn/new.png',
                                  text: '差評',
                                  isSelected: false,
                                  onTap: () {},
                                ),
                              ],
                            ),
                            const TextRatingBar(text: '完成效率: '),
                            const TextRatingBar(text: '態度友善: '),
                            const TextRatingBar(text: '認真處理: '),
                            const TextRatingBar(text: '能力勝任: '),
                            const SizedBox(
                              height: 10,
                            ),
                            Stack(
                              children: [
                                Container(
                                  width: MediaQuery.of(context).size.width,
                                  padding: EdgeInsets.only(
                                    bottom: _reviewTextExeption ? 25 : 10,
                                  ),

                                  /// Custom validator for removing the message's default leading padding
                                  /// See: https://stackoverflow.com/questions/71654017/flutter-is-it-possible-to-change-textformfield-errortext-padding
                                  child: TextFormField(
                                    validator: (value) {
                                      setState(() {
                                        _reviewTextExeption = false;
                                      });
                                      if (value!.length > 800) {
                                        setState(() {
                                          _reviewTextExeption = true;
                                        });
                                        return null;
                                      }
                                      return null;
                                    },
                                    textCapitalization: TextCapitalization.sentences,
                                    controller: _reviewTextController,
                                    maxLines: 5,
                                    minLines: 5,
                                    keyboardType: TextInputType.multiline,
                                    decoration: InputDecoration(
                                      contentPadding: const EdgeInsets.symmetric(
                                        horizontal: 10,
                                        vertical: 12,
                                      ),
                                      hintText: '寫下評語...',
                                      hintStyle: TextStyle(
                                        color: AppColor.paragraph.withOpacity(0.9),
                                        fontSize: 14,
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: _reviewTextExeption
                                              ? const Color.fromARGB(255, 212, 58, 47)
                                              : Colors.grey,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          width: 1.8,
                                          color: _reviewTextExeption
                                              ? const Color.fromARGB(255, 212, 58, 47)
                                              : AppColor.theme,
                                        ),
                                      ),
                                    ),
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ),
                                _reviewTextExeption
                                    ? const Positioned(
                                        bottom: 0,
                                        child: Text(
                                          '評語不可多於800個字元',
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
                  padding: const EdgeInsets.fromLTRB(0, 8, 0, 16),
                  child: ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      elevation: 0,
                      fixedSize: Size(MediaQuery.of(context).size.width, 20),
                      backgroundColor: AppColor.secondary,
                    ),
                    child: Text(
                      '遞交',
                      style: TextStyle(color: AppColor.paragraph),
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
