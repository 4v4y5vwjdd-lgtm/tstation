import 'package:flutter/material.dart';

import 'package:loader_overlay/loader_overlay.dart';

import '../../../enums/payment_method.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/misc.dart';
import '../../order/view_order_screen.dart';
import '../widgets/deal_record.dart';

import 'do_deal_records_screen.dart';
import 'post_deal_records_screen.dart';
import 'partner_details_screen.dart';

class ReplyScreen extends StatefulWidget {
  final Order order;
  final Partner partner;
  final Map<String, dynamic> paymentDetails;
  final Map<String, dynamic>? replyDetails;
  final Order? cancelledOrder;
  final bool isOwner;
  const ReplyScreen({
    super.key,
    required this.order,
    required this.partner,
    required this.paymentDetails,
    this.replyDetails,
    this.cancelledOrder,
    required this.isOwner,
  });

  @override
  State<ReplyScreen> createState() => _ReplyScreenState();
}

class _ReplyScreenState extends State<ReplyScreen> {
  final TextEditingController _controller = TextEditingController();
  bool _textException = false;
  bool agree = true;
  int? paymentId;
  String? paymentMethod;
  String? paymentTime;
  String? finishTime;
  String? replyTime;
  String? complainCount;

  @override
  void initState() {
    if (widget.replyDetails != null) {
      paymentId = widget.paymentDetails['id'];
      paymentMethod = PaymentGateway.fieldNamefromId(widget.paymentDetails['payment_method']);
      paymentTime = getCurrentTimezone(DateTime.parse(widget.paymentDetails['created_at']));
      finishTime = widget.paymentDetails['finish_deal_at'] != null
          ? getCurrentTimezone(DateTime.parse(widget.paymentDetails['finish_deal_at']))
          : '';
      replyTime = getCurrentTimezone(DateTime.parse(widget.replyDetails!['created_at']));
      complainCount = widget.replyDetails!['count'].toString();
    }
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
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) {
                return widget.isOwner
                    ? const PostDealRecordsScreen(tabIndex: 4)
                    : const DoDealRecordsScreen(tabindex: 4);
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
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              widget.cancelledOrder == null ? '沒有完成' : '取消合作',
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
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  '交易編號: ${widget.cancelledOrder?.id ?? widget.order.id}',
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
                                if (widget.cancelledOrder != null) ...[
                                  if (widget.isOwner) ...[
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
                                  ],
                                  Text(
                                    '取消合作: ${replyTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '提出取消: ${widget.isOwner ? '做者' : '發者'}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  widget.isOwner
                                      ? const Text(
                                          '系統已為你把任務轉為<待申請>',
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColor.primary,
                                          ),
                                        )
                                      : Container(),
                                ] else ...[
                                  Text(
                                    '開始時間: ${paymentTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '完成時間: ${finishTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '收款方式: ${paymentMethod ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '提出沒有完成: ${replyTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '提出沒有完成次數: ${complainCount ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const Text(
                                    '3天內未能作出回應系統會自動確認任務沒有完成!',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColor.primary,
                                    ),
                                  ),
                                ],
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
                                builder: (context) => ViewOrderScreen(order: widget.cancelledOrder ?? widget.order),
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
                              widget.cancelledOrder == null ? '提出沒有完成 - ${complainCount ?? ''}次' : '取消原因',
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            widget.cancelledOrder != null
                                ? Row(
                                    children: [
                                      Text(
                                        '提出 (${widget.isOwner ? '做者' : '發者'}): ',
                                        style: const TextStyle(
                                          color: AppColor.primary,
                                          fontSize: 14,
                                        ),
                                      ),
                                      SizedBox(
                                        height: 26,
                                        child: OutlinedButton(
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 5.0),
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            minimumSize: const Size(0, 0),
                                            side: const BorderSide(
                                              color: AppColor.primary,
                                            ),
                                          ),
                                          onPressed: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) => PartnerDetailsScreen(partner: widget.partner),
                                              ),
                                            );
                                          },
                                          child: Text(
                                            widget.partner.username,
                                            style: const TextStyle(
                                              color: AppColor.primary,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                      )
                                    ],
                                  )
                                : Container(),
                            const SizedBox(
                              height: 10,
                            ),
                            Text(
                              '${widget.cancelledOrder != null ? '原因' : '提出理由'}: ',
                              style: const TextStyle(
                                fontSize: 14,
                                color: AppColor.primary,
                              ),
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width,
                              child: Wrap(
                                runSpacing: 5,
                                spacing: 5,
                                children: [
                                  for (var reason in widget.replyDetails?['reasons']) ...[
                                    Text(
                                      '#${reason['name']['zh-Hant']}',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppColor.paragraph,
                                      ),
                                    ),
                                  ]
                                ],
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
                              widget.replyDetails?['comment'] ?? '沒有詳細回應',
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
                            if (widget.cancelledOrder == null)
                              Text(
                                '*同意代表任務沒有完成因此不會獲得任務費',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColor.paragraph,
                                  fontStyle: FontStyle.italic,
                                ),
                              ),
                            const SizedBox(
                              height: 10,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                Container(
                                  width: MediaQuery.of(context).size.width * 0.3,
                                  height: 35,
                                  decoration: BoxDecoration(
                                    color: agree ? AppColor.primary : Colors.white,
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
                                        color: agree ? Colors.white : AppColor.primary,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ),
                                Container(
                                  width: MediaQuery.of(context).size.width * 0.3,
                                  height: 35,
                                  decoration: BoxDecoration(
                                    color: !agree ? AppColor.primary : Colors.white,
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
                                        color: !agree ? Colors.white : AppColor.primary,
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
                                      hintText: '詳細回應...',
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
                SizedBox(
                  width: 300,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: FloatingActionButton.extended(
                      heroTag: null,
                      elevation: 0,
                      backgroundColor: AppColor.primary.withOpacity(0.7),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      onPressed: () async {
                        setState(() {});
                        if (_textException) {
                          return;
                        }
                        context.loaderOverlay.show();
                        if (widget.cancelledOrder != null) {
                          print(widget.cancelledOrder!.id);
                          await Order.replyToCancelled(
                            id: widget.cancelledOrder!.id,
                            agree: agree ? 1 : 0,
                            response: _controller.text,
                          ).then((value) {
                            context.loaderOverlay.hide();
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (context) => widget.isOwner
                                    ? const PostDealRecordsScreen(tabIndex: 4)
                                    : const DoDealRecordsScreen(tabindex: 4),
                              ),
                            );
                          });
                        } else {
                          await Order.replyToNotCompleted(
                            id: widget.order.id,
                            agree: agree ? 1 : 0,
                            response: _controller.text,
                          ).then((value) {
                            context.loaderOverlay.hide();
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (context) => widget.isOwner
                                    ? const PostDealRecordsScreen(tabIndex: 4)
                                    : const DoDealRecordsScreen(tabindex: 4),
                              ),
                            );
                          });
                        }
                      },
                      label: const Text(
                        '遞交',
                        style: TextStyle(color: Colors.white),
                      ),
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
