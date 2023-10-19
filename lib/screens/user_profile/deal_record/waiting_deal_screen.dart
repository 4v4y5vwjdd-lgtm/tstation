import 'package:flutter/material.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:loader_overlay/loader_overlay.dart';

import 'package:material_dialogs/dialogs.dart';
import 'package:material_dialogs/shared/types.dart';
import 'package:url_launcher/url_launcher.dart' as broswer;

import '../../../enums/payment_method.dart';
import '../../../enums/supported_locale.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../styles/text.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../order/view_order_screen.dart';
import '../widgets/deal_record.dart';

import 'do_deal_records_screen.dart';
import 'cancel_deal_screen.dart';
import 'post_deal_records_screen.dart';
import 'not_complete_screen.dart';
import 'partner_details_screen.dart';
import 'review_screen.dart';

class WaitingDealScreen extends StatefulWidget {
  final Order order;
  final Partner partner;
  final bool isOwner;
  final bool enableReminder;
  final Map<String, dynamic> paymentDetails;
  final Map<String, dynamic>? replyDetails;
  const WaitingDealScreen({
    super.key,
    required this.order,
    required this.partner,
    required this.isOwner,
    this.enableReminder = false,
    required this.paymentDetails,
    required this.replyDetails,
  });

  @override
  State<WaitingDealScreen> createState() => _WaitingDealScreenState();
}

class _WaitingDealScreenState extends State<WaitingDealScreen> {
  final TextEditingController controller = TextEditingController();
  String? createdTime;
  int? paymentId;
  String? paymentMethod;
  String? receiveMethod;
  String? paymentTime;
  bool? doerFinish;
  String? complainCount;
  int? endTime;
  @override
  void initState() {
    endTime = DateTime.parse(widget.paymentDetails['created_at']).millisecondsSinceEpoch + 1800000;
    createdTime = getCurrentTimezone(widget.order.createTime);
    paymentId = widget.paymentDetails['id'];
    paymentMethod = PaymentGateway.fieldNamefromId(widget.paymentDetails['payment_method']);
    receiveMethod = PaymentGateway.fieldNamefromId(widget.paymentDetails['receive_method']);
    paymentTime = getCurrentTimezone(DateTime.parse(widget.paymentDetails['created_at']));
    doerFinish = widget.paymentDetails['finish_deal_at'] != null;
    if (widget.replyDetails?.isNotEmpty ?? false) {
      complainCount = widget.replyDetails!['count'].toString();
    }
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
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
                    ? const PostDealRecordsScreen(tabIndex: 2)
                    : widget.order.acceptStatusId == 21
                        ? const DoDealRecordsScreen(tabindex: 1)
                        : const DoDealRecordsScreen(tabindex: 2);
              }),
            );
          },
        ),
        title: Text(
          widget.isOwner ? '發DEAL内容' : '做DEAL内容',
          style: const TextStyle(
            fontSize: 18.0,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      resizeToAvoidBottomInset: false,
      body: WillPopScope(
        onWillPop: () async {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (context) {
              return widget.isOwner
                  ? const PostDealRecordsScreen(tabIndex: 2)
                  : widget.order.acceptStatusId == 21
                      ? const DoDealRecordsScreen(tabindex: 1)
                      : const DoDealRecordsScreen(tabindex: 2);
            }),
          );
          return true;
        },
        child: ScrollConfiguration(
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
                                '進行中',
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
                                    '創建時間: ${createdTime ?? ''}',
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
                                  widget.isOwner
                                      ? Text(
                                          '付款方式: ${paymentMethod ?? ''}',
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 14,
                                          ),
                                        )
                                      : receiveMethod != null
                                          ? Text(
                                              '收款方式: ${receiveMethod ?? ''}',
                                              style: TextStyle(
                                                color: AppColor.paragraph,
                                                fontSize: 14,
                                              ),
                                            )
                                          : Container(),
                                  widget.isOwner
                                      ? Text(
                                          '付款時間: ${paymentTime ?? ''}',
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 14,
                                          ),
                                        )
                                      : Container(),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  if (widget.replyDetails != null && widget.replyDetails?.isNotEmpty == true) ...[
                                    if (widget.isOwner) ...[
                                      widget.replyDetails?['agree'] == null
                                          ? const Text(
                                              '等候做DEAL者回應...',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: AppColor.primary,
                                              ),
                                            )
                                          : const Text(
                                              '如做DEAL者完成任務請按<確定完成>',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: AppColor.primary,
                                              ),
                                            ),
                                      const Text(
                                        '如做DEAL者3天內沒有回應系統將會為你自動確認任務沒有完成',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColor.primary,
                                        ),
                                      ),
                                    ] else ...[
                                      const Text(
                                        '等候發DEAL者確認...',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColor.primary,
                                        ),
                                      ),
                                      const Text(
                                        '如發DEAL者3天內沒有確認系統將會為你自動確認任務完成',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: AppColor.primary,
                                        ),
                                      ),
                                    ]
                                  ] else ...[
                                    widget.order.acceptStatusId == 21
                                        ? Text(
                                            widget.isOwner ? '如做DEAL者完成任務請按<確定完成>' : '如完成任務請按<任務完成>',
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: AppColor.primary,
                                            ),
                                          )
                                        : Container(),
                                    !widget.isOwner && widget.order.acceptStatusId == 21
                                        ? DateTime.now().isBefore(DateTime.fromMillisecondsSinceEpoch(endTime!))
                                            ? Padding(
                                                padding: const EdgeInsets.only(top: 4.0),
                                                child: SizedBox(
                                                  width: MediaQuery.of(context).size.width * 0.9,
                                                  child: const Text(
                                                    '*需至少等待30分鐘才可按下<任務完成>，如在30分鐘内完成請聯絡發DEAL者確認完成',
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      color: AppColor.primary,
                                                    ),
                                                    maxLines: 2,
                                                  ),
                                                ),
                                              )
                                            : Container()
                                        : Container(),
                                  ]
                                ],
                              )
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (widget.replyDetails?.isNotEmpty ?? false) ...[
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
                                  '提出沒有完成 - ${complainCount ?? ''}次',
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
                                    const Text(
                                      '提出理由: ',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppColor.primary,
                                      ),
                                    ),
                                    SizedBox(
                                      width: MediaQuery.of(context).size.width * 0.9,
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
                                      widget.replyDetails?['comment'] ?? '沒有詳細説明',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppColor.paragraph,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    if (widget.replyDetails?['agree'] != null) ...[
                                      const Text(
                                        '做DEAL者:',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColor.primary,
                                        ),
                                      ),
                                      Text(
                                        '#不同意',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColor.paragraph,
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 5,
                                      ),
                                      const Text(
                                        '詳細回應: ',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColor.primary,
                                        ),
                                      ),
                                      Text(
                                        widget.replyDetails?['response'] ?? '沒有詳細回應',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColor.paragraph,
                                        ),
                                      ),
                                    ] else ...[
                                      const Text(
                                        '做DEAL者: 待回應...',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColor.primary,
                                        ),
                                      ),
                                    ]
                                  ],
                                )
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(
                    height: 10,
                  ),
                  widget.order.evident != null
                      ? Container(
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
                                  '完成照片',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: AppColor.primary,
                                  ),
                                ),
                              ),
                              Container(
                                width: MediaQuery.of(context).size.width,
                                height: 1.2,
                                color: AppColor.secondary,
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 15),
                                child: GestureDetector(
                                  onTap: () {
                                    imageViewer(
                                      context: context,
                                      imageUrls: [widget.order.evident],
                                    );
                                  },
                                  child: Container(
                                    height: 100,
                                    width: 100,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.grey,
                                        width: 1.0,
                                      ),
                                      borderRadius: const BorderRadius.all(Radius.circular(8.0)),
                                      image: DecorationImage(
                                        image: NetworkImage(widget.order.evident.toString()),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                              )
                            ],
                          ),
                        )
                      : Container(),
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
                                '${widget.isOwner ? '做' : '發'}DEAL者',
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
                                  Row(
                                    children: [
                                      Text(
                                        '用戶名稱: ',
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                        ),
                                      ),
                                      SizedBox(
                                        height: 26,
                                        child: OutlinedButton(
                                          onPressed: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) => PartnerDetailsScreen(partner: widget.partner),
                                              ),
                                            );
                                          },
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 5.0),
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            minimumSize: const Size(0, 0),
                                            side: const BorderSide(
                                              color: AppColor.primary,
                                            ),
                                          ),
                                          child: Text(
                                            widget.partner.username,
                                            style: const TextStyle(
                                              color: AppColor.primary,
                                              fontSize: 13,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '姓氏稱謂: ${widget.partner.lastname} ${widget.partner.title.name.get(SupportedLocale.zhHk)}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        '手機號碼: ',
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                        ),
                                      ),
                                      UnderlineText(
                                        text: widget.partner.phone!,
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                        ),
                                        color: AppColor.paragraph,
                                      ),
                                      const SizedBox(
                                        width: 5,
                                      ),
                                      SizedBox(
                                        height: 26,
                                        width: 70,
                                        child: OutlinedButton(
                                          onPressed: () {
                                            broswer.launchUrl(Uri.parse('tel://${widget.partner.phone}'));
                                          },
                                          style: OutlinedButton.styleFrom(
                                            padding: const EdgeInsets.all(3.0),
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            minimumSize: const Size(0, 0),
                                            side: const BorderSide(
                                              color: AppColor.primary,
                                            ),
                                          ),
                                          child: const Text(
                                            '立即致電',
                                            style: TextStyle(
                                              color: AppColor.primary,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  !widget.enableReminder
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            SizedBox(
                              width: 150,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(0, 20, 0, 20),
                                child: FloatingActionButton.extended(
                                  // Disable scaling animation
                                  heroTag: null,
                                  elevation: 0,
                                  backgroundColor: widget.order.acceptStatusId == 32
                                      ? AppColor.paragraph.withOpacity(0.3)
                                      : AppColor.error.withOpacity(0.9),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                  label: Text(
                                    doerFinish != null
                                        ? (doerFinish! && widget.isOwner)
                                            ? widget.order.acceptStatusId == 32
                                                ? '等待做Deal者回應'
                                                : '沒有完成'
                                            : '取消合作'
                                        : '',
                                    style: TextStyle(
                                      color: widget.order.acceptStatusId == 32
                                          ? AppColor.paragraph.withOpacity(0.7)
                                          : Colors.white,
                                    ),
                                  ),
                                  onPressed: widget.order.acceptStatusId == 32
                                      ? null
                                      : widget.replyDetails?['count'] != 2
                                          ? () {
                                              Dialogs.materialDialog(
                                                context: context,
                                                customViewPosition: CustomViewPosition.BEFORE_ACTION,
                                                customView: Padding(
                                                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                                                    child: Column(
                                                      children: [
                                                        Text(
                                                          doerFinish != null
                                                              ? (doerFinish! && widget.isOwner)
                                                                  ? '提出沒有完成'
                                                                  : '提出取消合作'
                                                              : '',
                                                          style: const TextStyle(
                                                            color: AppColor.primary,
                                                            fontSize: 17,
                                                          ),
                                                        ),
                                                        // 调整标题和线之间的间距
                                                        const Divider(
                                                          color: AppColor.secondary,
                                                          thickness: 2,
                                                        ),
                                                        const SizedBox(
                                                          height: 20,
                                                        ),
                                                        Text(
                                                          doerFinish != null
                                                              ? (doerFinish! && widget.isOwner)
                                                                  ? '確定提出沒有完成?'
                                                                  : '確定要取消合作?'
                                                              : '',
                                                          style: TextStyle(color: AppColor.paragraph),
                                                          textAlign: TextAlign.center,
                                                        ),
                                                        const SizedBox(
                                                          height: 8,
                                                        ),
                                                        Text(
                                                          doerFinish != null
                                                              ? (doerFinish! && widget.isOwner)
                                                                  ? '*沒有完成最多只能提出兩次'
                                                                  : '*取消合作將會記錄在你的個人評級檔案'
                                                              : '',
                                                          style: TextStyle(
                                                            color: AppColor.paragraph,
                                                            fontSize: 12,
                                                            fontStyle: FontStyle.italic,
                                                          ),
                                                          textAlign: TextAlign.center,
                                                        ),
                                                      ],
                                                    )),
                                                actions: [
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                    children: [
                                                      SizedBox(
                                                        width: MediaQuery.of(context).size.width * 0.32,
                                                        height: 35,
                                                        child: OutlinedButton(
                                                          style: OutlinedButton.styleFrom(
                                                            backgroundColor: Colors.transparent,
                                                            foregroundColor: AppColor.paragraph,
                                                          ),
                                                          onPressed: () {
                                                            Navigator.of(context).pop();
                                                          },
                                                          child: Text(
                                                            '否',
                                                            style: TextStyle(
                                                              color: AppColor.paragraph,
                                                              fontSize: 14,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        width: MediaQuery.of(context).size.width * 0.32,
                                                        height: 35,
                                                        child: ElevatedButton(
                                                          style: ElevatedButton.styleFrom(
                                                            elevation: 0,
                                                            backgroundColor: AppColor.secondary,
                                                          ),
                                                          onPressed: () async {
                                                            Map<String, dynamic> paymentDetails =
                                                                await Order.getDealPaymentDetails(id: widget.order.id);
                                                            if (context.mounted) {
                                                              Navigator.of(context).pop();
                                                              Navigator.of(context).push(
                                                                MaterialPageRoute(
                                                                  builder: (context) => doerFinish != null
                                                                      ? (doerFinish! && widget.isOwner)
                                                                          ? NotCompleteScreen(
                                                                              order: widget.order,
                                                                              partner: widget.partner,
                                                                              paymentDetails: paymentDetails,
                                                                            )
                                                                          : CancelDealScreen(
                                                                              order: widget.order,
                                                                              isOwner: true,
                                                                            )
                                                                      : Container(),
                                                                ),
                                                              );
                                                            }
                                                          },
                                                          child: Text(
                                                            '是',
                                                            style: TextStyle(
                                                              color: AppColor.paragraph,
                                                              fontSize: 14,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              );
                                            }
                                          : () {
                                              Dialogs.materialDialog(
                                                context: context,
                                                customViewPosition: CustomViewPosition.BEFORE_ACTION,
                                                customView: Padding(
                                                    padding: const EdgeInsets.symmetric(horizontal: 20.0),
                                                    child: Column(
                                                      children: [
                                                        const Text(
                                                          '提出取消合作',
                                                          style: TextStyle(
                                                            color: AppColor.primary,
                                                            fontSize: 17,
                                                          ),
                                                        ),
                                                        // 调整标题和线之间的间距
                                                        const Divider(
                                                          color: AppColor.secondary,
                                                          thickness: 2,
                                                        ),
                                                        const SizedBox(
                                                          height: 20,
                                                        ),
                                                        Text(
                                                          '您已經提出兩次沒有完成，\n請聯絡客服處理本次投訴',
                                                          style: TextStyle(color: AppColor.paragraph),
                                                          textAlign: TextAlign.center,
                                                        ),
                                                        const SizedBox(
                                                          height: 8,
                                                        ),
                                                      ],
                                                    )),
                                                actions: [
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                                                    children: [
                                                      SizedBox(
                                                        width: MediaQuery.of(context).size.width * 0.32,
                                                        height: 35,
                                                        child: OutlinedButton(
                                                          style: OutlinedButton.styleFrom(
                                                            backgroundColor: Colors.transparent,
                                                            foregroundColor: AppColor.paragraph,
                                                          ),
                                                          onPressed: () {
                                                            Navigator.of(context).pop();
                                                          },
                                                          child: Text(
                                                            '返回',
                                                            style: TextStyle(
                                                              color: AppColor.paragraph,
                                                              fontSize: 14,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        width: MediaQuery.of(context).size.width * 0.32,
                                                        height: 35,
                                                        child: ElevatedButton(
                                                          style: ElevatedButton.styleFrom(
                                                            elevation: 0,
                                                            backgroundColor: AppColor.secondary,
                                                          ),
                                                          onPressed: () async {},
                                                          child: Text(
                                                            '聯絡客服',
                                                            style: TextStyle(
                                                              color: AppColor.paragraph,
                                                              fontSize: 14,
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  )
                                                ],
                                              );
                                            },
                                ),
                              ),
                            ),
                            CountdownTimer(
                              endTime: endTime,
                              widgetBuilder: (context, time) {
                                return SizedBox(
                                  width: 150,
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(0, 20, 0, 20),
                                    child: FloatingActionButton.extended(
                                      // Disable scaling animation
                                      heroTag: null,
                                      elevation: 0,
                                      backgroundColor: widget.isOwner
                                          ? AppColor.primary.withOpacity(0.7)
                                          : time == null
                                              ? AppColor.primary.withOpacity(0.7)
                                              : AppColor.paragraph.withOpacity(0.3),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                      label: Text(
                                        widget.isOwner
                                            ? '確定完成'
                                            : time == null
                                                ? '任務完成'
                                                : '${time.min == null ? '00' : time.min.toString().padLeft(2, '0')} : ${time.sec.toString().padLeft(2, '0')}',
                                        style: TextStyle(
                                          color: widget.isOwner
                                              ? Colors.white
                                              : time == null
                                                  ? Colors.white
                                                  : AppColor.paragraph.withOpacity(0.7),
                                        ),
                                      ),
                                      onPressed: widget.isOwner
                                          ? () {
                                              String? errorMsg;
                                              final GlobalKey formKey = GlobalKey<FormState>();
                                              passwordDialog(
                                                context: context,
                                                title: '任務完成',
                                                titleStyle: const TextStyle(
                                                  color: AppColor.primary,
                                                  fontSize: 17,
                                                ),
                                                controller: controller,
                                                formKey: formKey as GlobalKey<FormState>,
                                                validator: (value) {
                                                  if (value == null || value.isEmpty) {
                                                    return '密碼不得爲空';
                                                  }
                                                  if (errorMsg != null) {
                                                    return errorMsg;
                                                  }
                                                  return null;
                                                },
                                                mainButton: ElevatedButton(
                                                  style: ElevatedButton.styleFrom(
                                                    elevation: 0,
                                                    backgroundColor: AppColor.secondary,
                                                  ),
                                                  onPressed: () async {
                                                    errorMsg = null;
                                                    closeKeyboard();
                                                    if (!((formKey.currentState as FormState).validate())) {
                                                      return;
                                                    }
                                                    Map<String, dynamic> updatedPayment = {};
                                                    context.loaderOverlay.show();
                                                    await Order.finishDeal(
                                                      id: widget.order.id,
                                                      password: controller.text,
                                                    ).then((value) async {
                                                      updatedPayment =
                                                          (await Order.getDealPaymentDetails(id: widget.order.id));
                                                      setState(() {});
                                                    }).then((value) {
                                                      Navigator.of(context).pop();
                                                      Navigator.of(context).push(
                                                        MaterialPageRoute(
                                                          builder: (context) => ReviewScreen(
                                                            order: widget.order,
                                                            partner: widget.partner,
                                                            paymentDetails: updatedPayment,
                                                            isOwner: widget.isOwner,
                                                          ),
                                                        ),
                                                      );
                                                      context.loaderOverlay.hide();
                                                    }).catchError((error) {
                                                      setState(() {
                                                        errorMsg = error.toString().replaceFirst('Exception: ', '');
                                                      });
                                                      (formKey.currentState as FormState).validate();
                                                      context.loaderOverlay.hide();
                                                    });
                                                  },
                                                  child: Text(
                                                    '確定完成',
                                                    style: TextStyle(
                                                      color: AppColor.paragraph,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ),
                                                backButtonColor: Colors.transparent,
                                                backButtonTextColor: AppColor.paragraph,
                                              );
                                            }
                                          : time != null
                                              ? () {
                                                  showDoerFinishDealDialog(
                                                    context: context,
                                                    id: widget.order.id,
                                                  );
                                                }
                                              : null,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        )
                      : SizedBox(
                          width: 150,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(0, 20, 0, 20),
                            child: FloatingActionButton.extended(
                              // Disable scaling animation
                              heroTag: null,
                              elevation: 0,
                              backgroundColor: AppColor.primary.withOpacity(0.9),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                              label: const Text(
                                '提醒確認',
                                style: TextStyle(color: Colors.white),
                              ),
                              onPressed: () async {
                                await Order.finishDealreminder(
                                  id: widget.order.id,
                                ).then((value) {
                                  Dialogs.materialDialog(
                                    context: context,
                                    customViewPosition: CustomViewPosition.BEFORE_ACTION,
                                    customView: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                                        child: Column(
                                          children: [
                                            const Text(
                                              '已提醒',
                                              style: TextStyle(
                                                color: AppColor.primary,
                                                fontSize: 20,
                                              ),
                                            ),
                                            // 调整标题和线之间的间距
                                            const Divider(
                                              color: AppColor.secondary,
                                              thickness: 2,
                                            ),
                                            const SizedBox(
                                              height: 20,
                                            ),
                                            Text(
                                              '已聯絡發DEAL者確認完成任務!',
                                              style: TextStyle(color: AppColor.paragraph),
                                            ),
                                          ],
                                        )),
                                    actions: [
                                      OutlinedButton(
                                        style: OutlinedButton.styleFrom(
                                          backgroundColor: AppColor.primary,
                                          fixedSize: const Size(75, 5),
                                        ),
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                        },
                                        child: const Text(
                                          '關閉',
                                          style: TextStyle(
                                            color: Colors.white,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                });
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
