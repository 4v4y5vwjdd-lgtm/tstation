import 'package:flutter/material.dart';

import '../../../config/definition.dart';
import '../../../models/order.dart';
import '../../../styles/scroll_behavior.dart';
import '../../order/view_order_screen.dart';
import '../widgets/deal_record.dart';

class CancelDealScreen extends StatefulWidget {
  final Order order;
  const CancelDealScreen({super.key, required this.order});

  @override
  State<CancelDealScreen> createState() => _CancelDealScreenState();
}

class _CancelDealScreenState extends State<CancelDealScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _textException = false;
  final GlobalKey<FormFieldState> _fieldKey = GlobalKey();
  final GlobalKey<FormState> _formKey = GlobalKey();
  bool validate = true;
  final List<String> buttonText = [
    '聯繫不上',
    '時間不合',
    '合作不來',
    '能力有限',
    '假冒/騙子',
  ];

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
                                const SizedBox(
                                  height: 8,
                                ),
                                const Text(
                                  '遞交取消合作後系統會為你把任務轉為<待申請>',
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
                            Form(
                              key: _formKey,
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: validate ? Colors.transparent : const Color.fromARGB(255, 212, 58, 47),
                                  ),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                height: 100,
                                child: FormField(
                                  autovalidateMode: AutovalidateMode.onUserInteraction,
                                  key: _fieldKey,
                                  validator: (value) {
                                    if (value == false) {
                                      setState(() {
                                        validate = false;
                                      });
                                      return null;
                                    }
                                    return null;
                                  },
                                  builder: (FormFieldState<bool> field) {
                                    return GridView.count(
                                      primary: false,
                                      crossAxisCount: 3,
                                      mainAxisSpacing: 10,
                                      crossAxisSpacing: 10,
                                      childAspectRatio: (MediaQuery.of(context).size.width * 0.3) / 40,
                                      padding: EdgeInsets.zero,
                                      children: buttonText.map((text) {
                                        return Container(
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            // color: widget.isSelected ? AppColor.primary : Colors.white,
                                            border: Border.all(color: AppColor.primary),
                                            borderRadius: BorderRadius.circular(5),
                                          ),
                                          child: TextButton(
                                            onPressed: () {
                                              setState(() {
                                                validate = true;
                                                field.didChange(true);
                                              });
                                            },
                                            child: Text(
                                              text,
                                              style: const TextStyle(
                                                color: AppColor.primary,
                                                // color: widget.isSelected ? Colors.white : AppColor.primary,
                                                fontSize: 13,
                                              ),
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                    );
                                  },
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
                        '請考慮才遞交，取消合作會記錄在你的個人評級檔案。',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColor.paragraph,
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
                      if (!validate || _textException) {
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
