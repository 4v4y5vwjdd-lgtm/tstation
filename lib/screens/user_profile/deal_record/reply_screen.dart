import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../config/definition.dart';
import '../../../enums/payment_method.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/user.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/misc.dart';
import '../../order/view_order_screen.dart';
import '../widgets/deal_record.dart';
import 'partner_details_screen.dart';

GetIt _getIt = GetIt.instance;

class ReplyScreen extends StatefulWidget {
  final Order order;
  final Partner partner;
  const ReplyScreen({
    super.key,
    required this.order,
    required this.partner,
  });

  @override
  State<ReplyScreen> createState() => _ReplyScreenState();
}

class _ReplyScreenState extends State<ReplyScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _textException = false;
  bool agree = true;
  Map<String, dynamic> paymentDetails = {};
  Map<String, dynamic>? cancelDetails = {};
  int? paymentId;
  String? paymentMethod;
  String? paymentTime;
  String? cancelTime;
  bool cancelledByUser = false;
  final User _user = _getIt.get<User>();
  Order? _order;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      cancelDetails = await Order.getCancelDetails(id: widget.order.id);
      if (cancelDetails != null) {
        paymentDetails =
            await Order.getDealPaymentDetails(id: cancelDetails!['deal_id']);
        _order = await Order.getDealById(id: cancelDetails!['deal_id']);
        paymentId = paymentDetails['id'];
        paymentMethod =
            PaymentMethod.fieldNamefromId(paymentDetails['payment_method']);
        paymentTime =
            getCurrentTimezone(DateTime.parse(paymentDetails['created_at']));
        cancelTime =
            getCurrentTimezone(DateTime.parse(cancelDetails!['updated_at']));
        cancelledByUser = cancelDetails!['cacelled_by'] == _user.id;
      }
      setState(() {});
      if (context.mounted) {
        context.loaderOverlay.hide();
      }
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
                                    '交易編號: ${_order?.id}',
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
                                    '取消合作: ${cancelTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '提出取消: ${cancelledByUser ? '出者' : '做者'}',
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
                            enableDate: false,
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ViewOrderScreen(
                                      order: _order ?? widget.order),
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
                                  Text(
                                    '提出 (${cancelledByUser ? '出者' : '做者'}): ',
                                    style: const TextStyle(
                                      color: AppColor.primary,
                                      fontSize: 14,
                                    ),
                                  ),
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      tapTargetSize:
                                          MaterialTapTargetSize.shrinkWrap,
                                      minimumSize: const Size(0, 0),
                                    ),
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) =>
                                              PartnerDetailsScreen(
                                                  partner: widget.partner),
                                        ),
                                      );
                                    },
                                    child: Text(
                                      widget.partner.username,
                                      style: const TextStyle(
                                        color: AppColor.primary,
                                        fontSize: 14,
                                      ),
                                    ),
                                  )
                                ],
                              ),
                              const SizedBox(
                                height: 10,
                              ),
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
                                cancelDetails?['detail_response'] ?? '沒有詳細回應',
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  Container(
                                    width:
                                        MediaQuery.of(context).size.width * 0.3,
                                    height: 35,
                                    decoration: BoxDecoration(
                                      color: agree
                                          ? AppColor.primary
                                          : Colors.white,
                                      border:
                                          Border.all(color: AppColor.primary),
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
                                      border:
                                          Border.all(color: AppColor.primary),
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
                                          color: AppColor.paragraph
                                              .withOpacity(0.9),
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
        ));
  }
}
