import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'package:loader_overlay/loader_overlay.dart';

import '../../../enums/payment_method.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/user.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart' as toast;
import '../../../widgets/horizontal_icon_text_button.dart';
import '../../order/view_order_screen.dart';
import '../widgets/deal_record.dart';
import '../widgets/rating_bar.dart';
import 'accepted_deal_screen.dart';
import 'created_deal_screen.dart';

GetIt _getIt = GetIt.instance;

class ReviewScreen extends StatefulWidget {
  final Order order;
  final Partner partner;
  final Map<String, dynamic> paymentDetails;
  final bool isOwner;
  const ReviewScreen({
    super.key,
    required this.order,
    required this.partner,
    required this.paymentDetails,
    required this.isOwner,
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
  int? paymentId;
  String? paymentMethod;
  String? receiveMethod;
  String? paymentTime;
  String? finishTime;
  late List<String> doerRatingTexts = widget.isOwner
      ? [
          '完成效率: ',
          '態度友善: ',
          '認真處理: ',
          '能力勝任: ',
        ]
      : [
          '付款速度: ',
          '態度友善: ',
          '描述相符: ',
          '合作順利: ',
        ];
  final User _user = _getIt.get<User>();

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
      paymentId = widget.paymentDetails['id'];
      paymentMethod = PaymentGateway.fieldNamefromId(widget.paymentDetails['payment_method']);
      receiveMethod = PaymentGateway.fieldNamefromId(widget.paymentDetails['receive_method']);
      paymentTime = getCurrentTimezone(DateTime.parse(widget.paymentDetails['created_at']));
      finishTime = getCurrentTimezone(DateTime.parse(widget.paymentDetails['finish_deal_at']));
      setState(() {});
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) {
            return widget.isOwner ? const CreatedDealScreen(tabindex: 3) : const AcceptedDealScreen(tabindex: 3);
          }),
        );
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) {
                  return widget.isOwner ? const CreatedDealScreen(tabindex: 3) : const AcceptedDealScreen(tabindex: 3);
                }),
              );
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
                                    '${widget.isOwner ? '付款' : '收款'}編號: ${paymentId ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    widget.isOwner ? '付款方式: ${paymentMethod ?? ''}' : '收款方式: ${receiveMethod ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    widget.isOwner
                                        ? '付款時間: ${paymentTime ?? ''}'
                                        : '收款時間: ${getCurrentTimezone(widget.order.updateTime)}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '做者完成: ${finishTime ?? ''}',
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                '評價${widget.isOwner ? '做' : '出'}DEAL者 - ${widget.partner.username}',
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
                                      color: validate ? Colors.transparent : const Color.fromARGB(255, 212, 58, 47),
                                    ),
                                    borderRadius: BorderRadius.circular(5),
                                  ),
                                  child: SizedBox(
                                    height: 140,
                                    width: MediaQuery.of(context).size.width * 0.6,
                                    child: ListView.builder(
                                      itemCount: doerRatingTexts.length,
                                      itemBuilder: (context, index) {
                                        return TextRatingBar(
                                          text: doerRatingTexts[index],
                                          onChanged: (value) {
                                            setState(() {
                                              ratings[index] = value;
                                            });
                                          },
                                        );
                                      },
                                    ),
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
                                        hintText: '寫下評語...',
                                        hintStyle: TextStyle(
                                          color: AppColor.paragraph.withOpacity(0.9),
                                          fontSize: 14,
                                        ),
                                        enabledBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            color: _textExeption ? const Color.fromARGB(255, 212, 58, 47) : Colors.grey,
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderSide: BorderSide(
                                            width: 1.8,
                                            color:
                                                _textExeption ? const Color.fromARGB(255, 212, 58, 47) : AppColor.theme,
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
                          validateRating();
                          if (!validate || _textExeption || !_formKey.currentState!.validate()) {
                            return;
                          }
                          String ratingLevel = _good ? 'good' : (_mid ? 'mid' : 'bad');

                          context.loaderOverlay.show();
                          var res = await Api().post(
                            path: '/api/review',
                            payload: {
                              'deal_id': widget.order.id,
                              'recipient_id': widget.partner.id,
                              'reviewer_id': _user.id,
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
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (context) => widget.isOwner
                                      ? const CreatedDealScreen(tabindex: 3)
                                      : const AcceptedDealScreen(tabindex: 3),
                                ),
                              );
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
      ),
    );
  }
}
