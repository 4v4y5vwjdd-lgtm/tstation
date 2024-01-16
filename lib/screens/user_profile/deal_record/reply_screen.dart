import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import 'package:loader_overlay/loader_overlay.dart';

import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/payment.dart';
import '../../../models/translation.dart';
import '../../../styles/color.dart';
import '../../../styles/input_decorations.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../widgets/deal_record.dart';

import 'do_deal_records_screen.dart';
import 'partner_details_screen.dart';
import 'post_deal_records_screen.dart';

class ReplyScreen extends StatefulWidget {
  final Order order;
  final Partner partner;
  final Payment? payment;
  final Map<String, dynamic>? replyDetails;
  final Order? cancelledOrder;
  final bool isOwner;
  const ReplyScreen({
    super.key,
    required this.order,
    required this.partner,
    required this.payment,
    this.replyDetails,
    this.cancelledOrder,
    required this.isOwner,
  });

  @override
  State<ReplyScreen> createState() => _ReplyScreenState();
}

class _ReplyScreenState extends State<ReplyScreen> {
  final TextEditingController _controller = TextEditingController();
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
      paymentId = widget.payment?.id;
      paymentMethod = widget.payment?.paymentMethod;
      paymentTime = widget.payment?.paymentTime;
      finishTime = widget.payment?.finishTime;
      replyTime = localTimezone(DateTime.parse(widget.replyDetails!['created_at']));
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
        title: Text(
          widget.isOwner ? L10n.of(context)!.postDeal : L10n.of(context)!.doDeal,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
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
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              widget.cancelledOrder == null
                                  ? L10n.of(context)!.notComplete
                                  : L10n.of(context)!.cancelDeal,
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.black,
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
                                  '${L10n.of(context)!.transactionNumber}: ${widget.cancelledOrder?.id ?? widget.order.id}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${L10n.of(context)!.createdAt}: ${localTimezone(widget.order.createTime)}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                  ),
                                ),
                                if (widget.cancelledOrder != null) ...[
                                  if (widget.isOwner) ...[
                                    Text(
                                      '${L10n.of(context)!.paymentNumber}: ${paymentId ?? ''}',
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      '${L10n.of(context)!.paymentMethod}: ${paymentMethod ?? ''}',
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      '${L10n.of(context)!.paymentTime}: ${paymentTime ?? ''}',
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                  Text(
                                    '${L10n.of(context)!.cancelDeal}: ${replyTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    L10n.of(context)!.proposedBy(L10n.of(context)!.doer),
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  widget.isOwner
                                      ? Text(
                                          L10n.of(context)!.changeToApply,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColor.primary,
                                          ),
                                        )
                                      : Container(),
                                ] else ...[
                                  Text(
                                    '${L10n.of(context)!.startTime}: ${paymentTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${L10n.of(context)!.finishTime}: ${finishTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${L10n.of(context)!.receiveMethod}: ${paymentMethod ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${L10n.of(context)!.propose}${L10n.of(context)!.notComplete}: ${replyTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${L10n.of(context)!.proposeNotCompleteCount}: ${complainCount ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  SizedBox(
                                    width: MediaQuery.of(context).size.width * 0.9,
                                    child: Text(
                                      L10n.of(context)!.noRespondTip,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColor.primary,
                                      ),
                                      maxLines: 2,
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
                      Row(
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              capitalize(L10n.of(context)!.dealDetail),
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.black,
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
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 5),
                        child: DealRecord(
                          order: widget.order,
                          disableDate: true,
                          onTap: () async {
                            if ((await Connectivity().checkConnectivity()) != ConnectivityResult.none &&
                                context.mounted) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ViewOrderScreen(
                                    order: widget.order,
                                  ),
                                ),
                              );
                            } else {
                              AppToast.alert(L10n.of(context)!.noConnection);
                            }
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
                        children: [
                          Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: Text(
                              widget.cancelledOrder == null
                                  ? '${L10n.of(context)!.propose}${L10n.of(context)!.notComplete} - ${L10n.of(context)!.times(int.parse(complainCount ?? '0'))}'
                                  : L10n.of(context)!.cancelReasons,
                              style: const TextStyle(
                                fontSize: 18,
                                color: Colors.black,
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
                                        '${L10n.of(context)!.proposedBy('doer')}: ',
                                        style: TextStyle(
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
                                            side: BorderSide(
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
                                            style: TextStyle(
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
                              '${widget.cancelledOrder != null ? L10n.of(context)!.reason : L10n.of(context)!.proposedReasons}: ',
                              style: TextStyle(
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
                                      '#${Translation.fromFieldName('name', reason).get(AppLocalization.currentLocale!)}',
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
                            Text(
                              '${L10n.of(context)!.detailResponse}: ',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.primary,
                              ),
                            ),
                            Text(
                              widget.replyDetails?['comment'] ??
                                  L10n.of(context)!.haveNo + L10n.of(context)!.detailResponse,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.paragraph,
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            Text(
                              '${L10n.of(context)!.respond}: ',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.primary,
                              ),
                            ),
                            if (widget.cancelledOrder == null)
                              Text(
                                '*${L10n.of(context)!.agreeNotCompleteTip}',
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
                                      L10n.of(context)!.agree,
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
                                      L10n.of(context)!.disagree,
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
                            TextFormField(
                              maxLength: 800,
                              controller: _controller,
                              onChanged: (_) => setState(() {
                                // to update the counterText
                              }),
                              maxLines: 5,
                              keyboardType: TextInputType.multiline,
                              decoration: OlDealInputDecoration(
                                counterText: '${_controller.text.length} / 800',
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 10.0,
                                  horizontal: 10.0,
                                ),
                                hintText: L10n.of(context)!.comment,
                                hintStyle: const TextStyle(
                                  fontSize: 15,
                                ),
                              ),
                              style: const TextStyle(
                                fontSize: 15,
                              ),
                              minLines: 5,
                              validator: (String? value) => null,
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
                      highlightElevation: 0,
                      backgroundColor: AppColor.primary.withOpacity(0.7),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      onPressed: () async {
                        setState(() {});
                        context.loaderOverlay.show();
                        if (widget.cancelledOrder != null) {
                          await Order.replyToCancelled(
                            context,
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
                            context,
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
                      label: Text(
                        L10n.of(context)!.submit,
                        style: const TextStyle(color: Colors.white),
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
