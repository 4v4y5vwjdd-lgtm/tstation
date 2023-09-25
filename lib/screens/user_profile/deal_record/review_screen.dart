import 'package:flutter/material.dart';
import 'package:flutter/material.dart';

import 'package:loader_overlay/loader_overlay.dart';

import '../../../enums/payment_method.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart' as toast;
import '../../../widgets/horizontal_icon_text_button.dart';
import '../../order/view_order_screen.dart';
import '../widgets/deal_record.dart';
import '../widgets/rating_bar.dart';

class ReviewScreen extends StatefulWidget {
  final Order order;
  final Partner partner;
  const ReviewScreen({
    super.key,
    required this.order,
    required this.partner,
  });

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  bool _textExeption = false;
  final TextEditingController _controller = TextEditingController();
  bool _good = true;
  bool _mid = false;
  bool _bad = false;
  final GlobalKey<FormState> _formKey = GlobalKey();
  bool validate = true;
  List<double?> ratings = List<double?>.filled(4, null);
  Map<String, dynamic> paymentDetails = {};
  int? paymentId;
  String? paymentMethod;
  String? paymentTime;

  void validateRating() {
    if (ratings.where((element) => element == null).toList().isNotEmpty) {
      setState(() {
        validate = false;
      });
      return;
    }
    setState(() {
      validate = true;
    });
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      paymentDetails = await Order.getDealPaymentDetails(id: widget.order.id);
      paymentId = paymentDetails['id'];
      paymentMethod =
          PaymentMethod.fieldNamefromId(paymentDetails['payment_method']);
      paymentTime =
          getCurrentTimezone(DateTime.parse(paymentDetails['created_at']));
      setState(() {});
    });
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
                                  '付款編號: ${paymentId ?? ''}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '付款方式: ${paymentMethod ?? ''}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '付款時間: ${paymentTime ?? ''}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '做者完成: ${getCurrentTimezone(widget.order.updateTime)}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '確認時間: ${getCurrentTimezone(widget.order.updateTime)}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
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
                          enableDate: false,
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              '評價做DEAL者 - ${widget.partner.username}',
                              style: const TextStyle(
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
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                HorizontalIconTextButton(
                                  image: 'assets/images/btn/king.png',
                                  text: '好評',
                                  isSelected: _good,
                                  onTap: () {
                                    setState(() {
                                      _good = true;
                                      _mid = false;
                                      _bad = false;
                                    });
                                  },
                                ),
                                HorizontalIconTextButton(
                                  image: 'assets/images/btn/pro.png',
                                  text: '中評',
                                  isSelected: _mid,
                                  onTap: () {
                                    setState(() {
                                      _good = false;
                                      _mid = true;
                                      _bad = false;
                                    });
                                  },
                                ),
                                HorizontalIconTextButton(
                                  image: 'assets/images/btn/new.png',
                                  text: '差評',
                                  isSelected: _bad,
                                  onTap: () {
                                    setState(() {
                                      _good = false;
                                      _mid = false;
                                      _bad = true;
                                    });
                                  },
                                ),
                              ],
                            ),
                            Form(
                              key: _formKey,
                              child: Container(
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: validate
                                        ? Colors.transparent
                                        : const Color.fromARGB(
                                            255, 212, 58, 47),
                                  ),
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                child: Column(
                                  children: [
                                    TextRatingBar(
                                      text: '完成效率: ',
                                      onChanged: (value) {
                                        setState(() {
                                          ratings[0] = value;
                                        });
                                      },
                                    ),
                                    TextRatingBar(
                                      text: '態度友善: ',
                                      onChanged: (value) {
                                        setState(() {
                                          ratings[1] = value;
                                        });
                                      },
                                    ),
                                    TextRatingBar(
                                      text: '認真處理: ',
                                      onChanged: (value) {
                                        setState(() {
                                          ratings[2] = value;
                                        });
                                      },
                                    ),
                                    TextRatingBar(
                                      text: '能力勝任: ',
                                      onChanged: (value) {
                                        setState(() {
                                          ratings[3] = value;
                                        });
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            !validate
                                ? const Padding(
                                    padding: EdgeInsets.only(top: 10),
                                    child: Text(
                                      '請選擇評分',
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                        color: Color.fromARGB(255, 212, 58, 47),
                                      ),
                                    ),
                                  )
                                : Container(),
                            const SizedBox(
                              height: 10,
                            ),
                            Stack(
                              children: [
                                Container(
                                  width: MediaQuery.of(context).size.width,
                                  padding: EdgeInsets.only(
                                    bottom: _textExeption ? 25 : 10,
                                  ),

                                  /// Custom validator for removing the message's default leading padding
                                  /// See: https://stackoverflow.com/questions/71654017/flutter-is-it-possible-to-change-textformfield-errortext-padding
                                  child: TextFormField(
                                    autovalidateMode: AutovalidateMode.always,
                                    validator: (value) {
                                      _textExeption = false;
                                      if (value!.length > 800) {
                                        _textExeption = true;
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
                                      hintText: '寫下評語...',
                                      hintStyle: TextStyle(
                                        color:
                                            AppColor.paragraph.withOpacity(0.9),
                                        fontSize: 14,
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          color: _textExeption
                                              ? const Color.fromARGB(
                                                  255, 212, 58, 47)
                                              : Colors.grey,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderSide: BorderSide(
                                          width: 1.8,
                                          color: _textExeption
                                              ? const Color.fromARGB(
                                                  255, 212, 58, 47)
                                              : AppColor.theme,
                                        ),
                                      ),
                                    ),
                                    style: const TextStyle(fontSize: 16),
                                  ),
                                ),
                                _textExeption
                                    ? const Positioned(
                                        bottom: 0,
                                        child: Text(
                                          '評語不可多於800個字元',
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
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(5)),
                      label: const Text(
                        '遞交',
                        style: TextStyle(
                          color: Colors.white,
                        ),
                      ),
                      onPressed: () async {
                        validateRating();
                        if (!validate ||
                            _textExeption ||
                            !_formKey.currentState!.validate()) {
                          return;
                        }
                        int ratingLevel;
                        if (_good) {
                          ratingLevel = 2;
                        } else if (_mid) {
                          ratingLevel = 1;
                        } else {
                          ratingLevel = 0;
                        }

                        context.loaderOverlay.show();
                        var res = await Api().post(
                          path: '/api/review',
                          payload: {
                            'deal_id': widget.order.id,
                            'user_id': widget.partner.id,
                            'rating': ratingLevel,
                            'criteria1': ratings[0],
                            'criteria2': ratings[1],
                            'criteria3': ratings[2],
                            'criteria4': ratings[3],
                            'des': _controller.text,
                          },
                        );
                        if (context.mounted) {
                          context.loaderOverlay.hide();

                          if (res.success) {
                            toast.success('已遞交評價');
                            Navigator.of(context).pop();
                          } else {
                            toast.success('無法遞交評價');
                          }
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
