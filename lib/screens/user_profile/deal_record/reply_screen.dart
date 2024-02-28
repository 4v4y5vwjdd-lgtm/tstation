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
import '../../../widgets/layout_box.dart';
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
  late bool proposedByDealer;

  @override
  void initState() {
    if (widget.replyDetails != null) {
      paymentId = widget.payment?.id;
      paymentMethod = widget.payment?.paymentMethod;
      paymentTime = widget.payment?.paymentTime;
      finishTime = widget.payment?.finishTime;
      replyTime = localTimezone(DateTime.parse(widget.replyDetails!['created_at']));
      complainCount = widget.replyDetails!['count'].toString();
      proposedByDealer = widget.order.ownerId == widget.partner.id;
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (context) {
                return widget.isOwner
                    ? const PostDealRecordsScreen(tabIndex: 4)
                    : const DoDealRecordsScreen(tabIndex: 4);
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
                LayoutBox(
                  title: widget.cancelledOrder == null ? L10n.of(context)!.notComplete : L10n.of(context)!.cancelDeal,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                    child: Row(
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  '${L10n.of(context)!.transactionNumber}: ',
                                  style: TextStyle(
                                    color: AppColor.title,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${widget.cancelledOrder?.id ?? widget.order.id}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            Row(
                              children: [
                                Text(
                                  '${L10n.of(context)!.createdAt}: ',
                                  style: TextStyle(
                                    color: AppColor.title,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${localTimezone(widget.order.createTime)}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 14,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                            if (widget.cancelledOrder != null) ...[
                              if (widget.isOwner) ...[
                                const SizedBox(
                                  height: 5,
                                ),
                                Row(
                                  children: [
                                    Text(
                                      '${L10n.of(context)!.paymentNumber}: ',
                                      style: TextStyle(
                                        color: AppColor.title,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      '${paymentId ?? ''}',
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(
                                  height: 5,
                                ),
                                Row(
                                  children: [
                                    Text(
                                      '${L10n.of(context)!.paymentMethod}: ',
                                      style: TextStyle(
                                        color: AppColor.title,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      paymentMethod ?? '',
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(
                                  height: 5,
                                ),
                                Row(
                                  children: [
                                    Text(
                                      '${L10n.of(context)!.paymentTime}: ',
                                      style: TextStyle(
                                        color: AppColor.title,
                                        fontSize: 14,
                                      ),
                                    ),
                                    Text(
                                      paymentTime ?? '',
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              const SizedBox(
                                height: 5,
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.cancelDeal}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    replyTime ?? '',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.proposedBy}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    proposedByDealer ? L10n.of(context)!.dealer : L10n.of(context)!.doer,
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              if (widget.isOwner) ...[
                                const SizedBox(
                                  height: 5,
                                ),
                                SizedBox(
                                  width: MediaQuery.of(context).size.width * 0.9,
                                  child: Text(
                                    L10n.of(context)!.changeToApply,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColor.primary,
                                    ),
                                    maxLines: 2,
                                  ),
                                )
                              ],
                            ] else ...[
                              const SizedBox(
                                height: 5,
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.startTime}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    paymentTime ?? '',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.finishTime}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    finishTime ?? '',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.receiveMethod}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    paymentMethod ?? '',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.propose}${L10n.of(context)!.notComplete}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    replyTime ?? '',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Row(
                                children: [
                                  Text(
                                    '${L10n.of(context)!.proposeNotCompleteCount}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    complainCount ?? '',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              SizedBox(
                                width: MediaQuery.of(context).size.width * 0.9,
                                child: Text(
                                  L10n.of(context)!.noRespondTip,
                                  style: TextStyle(
                                    fontSize: 14,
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
                ),
                const SizedBox(
                  height: 10,
                ),
                LayoutBox(
                  title: L10n.of(context)!.dealDetail,
                  child: DealRecord(
                    order: widget.order,
                    disableDate: true,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                LayoutBox(
                  title: widget.cancelledOrder == null
                      ? '${L10n.of(context)!.propose}${L10n.of(context)!.notComplete} - ${L10n.of(context)!.times(int.parse(complainCount ?? '0'))}'
                      : L10n.of(context)!.cancelReasons,
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (widget.cancelledOrder != null) ...[
                          Row(
                            children: [
                              Text(
                                '${L10n.of(context)!.proposedBy}: ',
                                style: TextStyle(
                                  color: AppColor.primary,
                                  fontSize: 14,
                                ),
                              ),
                              SizedBox(
                                height: 26,
                                child: TextButton(
                                  style: TextButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 5.0),
                                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    minimumSize: const Size(0, 0),
                                  ),
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (context) => PartnerDetailsScreen(partner: widget.partner),
                                      ),
                                    );
                                  },
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(
                                        Icons.person,
                                        color: AppColor.paragraph,
                                        size: 18,
                                      ),
                                      Text(
                                        widget.partner.username,
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        const SizedBox(
                          height: 10,
                        ),
                        Row(
                          children: [
                            Text(
                              '${widget.cancelledOrder != null ? L10n.of(context)!.reason : L10n.of(context)!.proposedReasons}: ',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.primary,
                              ),
                            ),
                            Flexible(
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
                          ],
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text: '${L10n.of(context)!.detailComment}: ',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.primary,
                                ),
                              ),
                              TextSpan(
                                text: widget.replyDetails?['comment'] ??
                                    L10n.of(context)!.haveNo + L10n.of(context)!.detailComment,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.paragraph,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Row(
                          children: [
                            Text(
                              '${L10n.of(context)!.respond}: ',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.primary,
                              ),
                            ),
                            Container(
                              width: MediaQuery.of(context).size.width * 0.18,
                              height: 25,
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
                                style: TextButton.styleFrom(
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  padding: EdgeInsets.zero,
                                ),
                                child: Text(
                                  L10n.of(context)!.agree,
                                  style: TextStyle(
                                    color: agree ? Colors.white : AppColor.primary,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(
                              width: 5,
                            ),
                            Container(
                              width: MediaQuery.of(context).size.width * 0.18,
                              height: 25,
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
                                style: TextButton.styleFrom(
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  padding: EdgeInsets.zero,
                                ),
                                child: Text(
                                  L10n.of(context)!.disagree,
                                  style: TextStyle(
                                    color: !agree ? Colors.white : AppColor.primary,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          ],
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
                            counterStyle: TextStyle(
                              color: AppColor.paragraph,
                            ),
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
                ),
                SizedBox(
                  width: 300,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: FloatingActionButton.extended(
                      heroTag: null,
                      elevation: 0,
                      highlightElevation: 0,
                      backgroundColor: AppColor.primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      onPressed: () async {
                        setState(() {});
                        context.loaderOverlay.show();
                        if (widget.cancelledOrder != null) {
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
                                    : const DoDealRecordsScreen(tabIndex: 4),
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
                                    : const DoDealRecordsScreen(tabIndex: 4),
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
