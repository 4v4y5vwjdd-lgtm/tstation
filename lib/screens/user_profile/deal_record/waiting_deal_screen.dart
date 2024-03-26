import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:flutter_countdown_timer/index.dart';
import 'package:photo_view/photo_view.dart';

import 'package:url_launcher/url_launcher.dart' as broswer;

import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/payment.dart';
import '../../../models/translation.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../widgets/layout_box.dart';
import '../../../widgets/popup_menu.dart';
import '../widgets/deal_record.dart';

import 'do_deal_records_screen.dart';
import 'doer_finish_screen.dart';
import 'post_deal_records_screen.dart';
import 'partner_details_screen.dart';
import 'reply_screen.dart';
import 'review_screen.dart';

class WaitingDealScreen extends StatefulWidget {
  final Order order;
  final Partner partner;
  final bool isOwner;
  final bool enableReminder;
  final Payment? payment;
  final Map<String, dynamic>? notCompleted;
  const WaitingDealScreen({
    super.key,
    required this.order,
    required this.partner,
    required this.isOwner,
    this.enableReminder = false,
    required this.payment,
    this.notCompleted,
  });

  @override
  State<WaitingDealScreen> createState() => _WaitingDealScreenState();
}

class _WaitingDealScreenState extends State<WaitingDealScreen> {
  final TextEditingController controller = TextEditingController();
  int? paymentId;
  String? paymentMethod;
  String? paymentTime;
  bool doerFinish = false;
  String? complainCount;
  int? endTime;
  List<PopupMenuEntry> popupMenuButtons = [];
  bool countdownEnded = false;
  String? partnerName;

  @override
  void initState() {
    endTime = (widget.order.startTime!.millisecondsSinceEpoch +
        (int.tryParse(Global.settings['finish_time']) ?? 0) * 60 * 1000);
    paymentId = widget.payment?.id;
    paymentMethod = widget.payment?.paymentMethod;
    paymentTime = widget.payment?.paymentTime;
    doerFinish = widget.order.completeTime != null;
    if (widget.notCompleted?.isNotEmpty ?? false) {
      complainCount = widget.notCompleted!['count'].toString();
    }

    Future.delayed(Duration.zero, () {
      partnerName = AppLocalization.currentLocale == SupportedLocale.en
          ? '${widget.partner.title.name.en} ${widget.partner.lastname}'
          : '${widget.partner.lastname} (${widget.partner.title.name.get(AppLocalization.currentLocale!)})';
      popupMenuButtons = widget.enableReminder
          ? [
              PopupMenuItem(
                value: 0,
                onTap: () async {
                  await Order.getDealById(context: context, ids: widget.order.id).then((deal) async {
                    if ((deal as Order).statusId == 14 && deal.acceptStatusId == 22) {
                      await Order.finishDealreminder(id: deal.id).then(
                        (res) => genericDialog(
                          context: context,
                          title: L10n.of(context)!.reminded,
                          msg: res,
                        ),
                      );
                    } else if (deal.acceptStatusId == 32) {
                      Map<String, dynamic>? notCompleted = await Order.fetchNotCompleted(id: deal.id);
                      if (!mounted) return;
                      genericDialog(
                        context: context,
                        title: '無法提醒',
                        msg: '出單者已提出沒有完成',
                        buttonText: '前往回應',
                        onDismissed: () async {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (context) => ReplyScreen(
                                order: deal,
                                partner: deal.owner!,
                                payment: deal.payment,
                                isOwner: false,
                                replyDetails: notCompleted!,
                              ),
                            ),
                          );
                        },
                      );
                    } else if (deal.statusId == 15) {
                      if (!mounted) return;
                      genericDialog(
                        context: context,
                        title: '無法提醒',
                        msg: '出單者已確認完成',
                        buttonText: L10n.of(context)!.goToReview,
                        onDismissed: () async {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (context) => ReviewScreen(
                                order: deal,
                                partner: deal.owner!,
                                payment: deal.payment,
                                isOwner: false,
                              ),
                            ),
                          );
                        },
                      );
                    }
                  });
                },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      L10n.of(context)!.remindConfirm,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ]
          : [
              if (widget.isOwner) ...[
                PopupMenuItem(
                  value: 0,
                  onTap: widget.order.acceptStatusId == 32
                      ? null
                      : () {
                          dealDisputeDialog(
                            context: context,
                            order: widget.order,
                            partner: widget.partner,
                            isOwner: widget.isOwner,
                            notComplete: true,
                          );
                        },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Text(
                        (doerFinish && widget.order.acceptStatusId == 32)
                            ? L10n.of(context)!.waitForRespond(L10n.of(context)!.doer)
                            : L10n.of(context)!.notComplete,
                        style: TextStyle(
                          color: widget.order.acceptStatusId == 32 ? AppColor.paragraph.withOpacity(0.3) : Colors.black,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const PopupMenuDivider(
                  height: 0,
                ),
              ],
              PopupMenuItem(
                value: 1,
                onTap: widget.isOwner
                    ? () async {
                        final GlobalKey formKey = GlobalKey<FormState>();
                        await Order.getDealById(context: context, ids: widget.order.id).then((deal) {
                          if ((deal as Order).acceptStatusId == null) {
                            genericDialog(
                              context: context,
                              title: L10n.of(context)!.cannotFinishDeal,
                              msg: L10n.of(context)!.doerCancelled,
                              onDismissed: () {
                                Navigator.of(context).pop();
                                Navigator.of(context).pushReplacement(
                                  MaterialPageRoute(
                                    builder: (context) => const PostDealRecordsScreen(tabIndex: 4),
                                  ),
                                );
                              },
                            );
                          } else {
                            finishDealDialog(
                              context: context,
                              order: deal,
                              partner: deal.finalApplicant!,
                              formKey: formKey as GlobalKey<FormState>,
                              controller: controller,
                            );
                          }
                        });
                      }
                    : countdownEnded
                        ? () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => DoerFinishScreen(id: widget.order.id),
                              ),
                            );
                          }
                        : null,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      widget.isOwner
                          ? L10n.of(context)!.done
                          : countdownEnded
                              ? L10n.of(context)!.completeDeal
                              : L10n.of(context)!.cantComplete,
                      style: TextStyle(
                        color: widget.isOwner
                            ? Colors.black
                            : countdownEnded
                                ? Colors.black
                                : AppColor.paragraph.withOpacity(0.3),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ];
      setState(() {});
    });
    super.initState();
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      onWillPop: () async {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) {
            return widget.isOwner
                ? const PostDealRecordsScreen(tabIndex: 2)
                : widget.order.acceptStatusId == 21
                    ? const DoDealRecordsScreen(tabIndex: 1)
                    : const DoDealRecordsScreen(tabIndex: 2);
          }),
        );
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primary,
          elevation: 0.0,
          actions: <Widget>[
            PopupMenu(
              items: popupMenuButtons.reversed.toList(),
            ),
          ],
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) {
                  return widget.isOwner
                      ? const PostDealRecordsScreen(tabIndex: 2)
                      : widget.order.acceptStatusId == 21
                          ? const DoDealRecordsScreen(tabIndex: 1)
                          : const DoDealRecordsScreen(tabIndex: 2);
                }),
              );
            },
          ),
          title: Text(
            widget.isOwner ? L10n.of(context)!.postDeal : L10n.of(context)!.doDeal,
            style: const TextStyle(
              fontSize: 18.0,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        resizeToAvoidBottomInset: false,
        body: ScrollConfiguration(
          behavior: DisableScrollGlow(),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Column(
                children: [
                  LayoutBox(
                    title: L10n.of(context)!.inProgress,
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
                                    '${widget.order.id}',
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
                                    '${L10n.of(context)!.startTime}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    localTimezone(widget.order.startTime) ?? '',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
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
                                )
                              ],
                              if (widget.isOwner &&
                                  widget.order.evident == null &&
                                  widget.order.completeTime != null) ...[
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
                                      localTimezone(widget.order.completeTime)!,
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 14,
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                )
                              ],
                              const SizedBox(
                                height: 5,
                              ),
                              if (widget.notCompleted != null && widget.notCompleted?.isNotEmpty == true) ...[
                                if (widget.isOwner) ...[
                                  widget.notCompleted?['agree'] == null
                                      ? Text(
                                          L10n.of(context)!.waitForRespond(L10n.of(context)!.doer),
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColor.secondary,
                                          ),
                                        )
                                      : Text(
                                          L10n.of(context)!.doerFinishTip,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColor.secondary,
                                          ),
                                        ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  SizedBox(
                                    width: MediaQuery.of(context).size.width * 0.9,
                                    child: Text(
                                      L10n.of(context)!.noRespondTip2,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppColor.secondary,
                                      ),
                                      maxLines: 2,
                                    ),
                                  ),
                                ] else ...[
                                  Text(
                                    L10n.of(context)!.waitForDealerConfirm,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColor.secondary,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Text(
                                    L10n.of(context)!.dealerNotConfirmTip,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColor.secondary,
                                    ),
                                  ),
                                ]
                              ] else ...[
                                if (widget.isOwner && !countdownEnded)
                                  Text(
                                    L10n.of(context)!.notCompleteTimeLimit(Global.settings['finish_time']),
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColor.secondary,
                                    ),
                                  ),
                                if (widget.order.acceptStatusId == 21) ...[
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Text(
                                    widget.isOwner ? L10n.of(context)!.doerFinishTip : L10n.of(context)!.doerFinishTip2,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColor.secondary,
                                    ),
                                  )
                                ],
                                if (!widget.isOwner && widget.order.acceptStatusId == 21) ...[
                                  DateTime.now().isBefore(DateTime.fromMillisecondsSinceEpoch(endTime!))
                                      ? Padding(
                                          padding: const EdgeInsets.only(top: 5.0),
                                          child: SizedBox(
                                            width: MediaQuery.of(context).size.width * 0.9,
                                            child: Text(
                                              L10n.of(context)!.finishTimeLimit(Global.settings['finish_time']),
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: AppColor.secondary,
                                              ),
                                              maxLines: 2,
                                            ),
                                          ),
                                        )
                                      : Container()
                                ],
                              ]
                            ],
                          )
                        ],
                      ),
                    ),
                  ),
                  if (widget.notCompleted?.isNotEmpty ?? false) ...[
                    const SizedBox(
                      height: 10,
                    ),
                    LayoutBox(
                      title:
                          '${L10n.of(context)!.propose}${L10n.of(context)!.notComplete} - ${L10n.of(context)!.times(int.parse(complainCount!))}',
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: MediaQuery.of(context).size.width * 0.9,
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Flexible(
                                        child: Wrap(
                                          spacing: 5,
                                          runSpacing: 5,
                                          children: [
                                            Text(
                                              '${L10n.of(context)!.proposedReasons}:',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: AppColor.primary,
                                              ),
                                            ),
                                            for (var reason in widget.notCompleted?['reasons']) ...[
                                              Text(
                                                '#${Translation.fromFieldName('name', reason).get(AppLocalization.currentLocale!)}',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: AppColor.paragraph,
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(
                                  height: 8,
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
                                        text: widget.notCompleted?['comment'] ?? L10n.of(context)!.noDetailComment,
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColor.paragraph,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(
                                  height: 8,
                                ),
                                if (widget.notCompleted?['agree'] != null) ...[
                                  Row(
                                    children: [
                                      Text(
                                        '${L10n.of(context)!.doer}:',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColor.primary,
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 5,
                                      ),
                                      Text(
                                        '#${L10n.of(context)!.disagree}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColor.paragraph,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: '${L10n.of(context)!.detailResponse}: ',
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColor.primary,
                                          ),
                                        ),
                                        TextSpan(
                                          text: widget.notCompleted?['response'] ?? L10n.of(context)!.noDetailResponse,
                                          style: TextStyle(
                                            fontSize: 14,
                                            color: AppColor.paragraph,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ] else ...[
                                  Text(
                                    '${L10n.of(context)!.doer}: ${L10n.of(context)!.waitingReply}',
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
                    ),
                  ],
                  const SizedBox(
                    height: 10,
                  ),
                  if (widget.order.evident != null) ...[
                    LayoutBox(
                      title: L10n.of(context)!.completeDeal,
                      child: Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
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
                                  localTimezone(widget.order.completeTime) ?? '',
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
                            Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: '${L10n.of(context)!.detailComment}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  TextSpan(
                                    text: widget.order.completedRemarks,
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  )
                                ],
                              ),
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            Text(
                              '${L10n.of(context)!.finishImage}: ',
                              style: TextStyle(
                                color: AppColor.title,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            GestureDetector(
                              onTap: () {
                                Navigator.of(context).push(
                                  PageRouteBuilder(
                                    opaque: false,
                                    barrierColor: Colors.black.withOpacity(0.7),
                                    pageBuilder: (context, animation, secondaryAnimation) => Stack(
                                      children: [
                                        PhotoView.customChild(
                                          backgroundDecoration: const BoxDecoration(color: Colors.transparent),
                                          minScale: 0.7,
                                          maxScale: 3.5,
                                          child: Center(
                                            child: Image.network(
                                              widget.order.evident.toString(),
                                            ),
                                          ),
                                        ),
                                        Positioned(
                                          top: 20,
                                          right: 10,
                                          child: TextButton(
                                            onPressed: () {
                                              Navigator.of(context).pop();
                                            },
                                            style: TextButton.styleFrom(
                                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                              minimumSize: const Size(0, 0),
                                            ),
                                            child: const Icon(
                                              Icons.close,
                                              color: Colors.white,
                                            ),
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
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
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(
                      height: 10,
                    ),
                  ],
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
                    title: widget.isOwner ? L10n.of(context)!.doer : L10n.of(context)!.dealer,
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
                                    '${AppLocalization.currentLocale != SupportedLocale.en ? L10n.of(context)!.username.substring(0, 2) : L10n.of(context)!.username}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  SizedBox(
                                    height: 26,
                                    child: TextButton(
                                      onPressed: () {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) => PartnerDetailsScreen(partner: widget.partner),
                                          ),
                                        );
                                      },
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        minimumSize: const Size(0, 0),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(
                                            Icons.person,
                                            color: AppColor.paragraph,
                                            size: 16,
                                          ),
                                          Text(
                                            widget.partner.username,
                                            style: TextStyle(
                                              color: AppColor.paragraph,
                                              fontSize: 14,
                                              fontWeight: FontWeight.w400,
                                            ),
                                          ),
                                        ],
                                      ),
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
                                    '${AppLocalization.currentLocale != SupportedLocale.en ? L10n.of(context)!.name.substring(0, 2) : L10n.of(context)!.name}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '$partnerName',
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
                                    '${AppLocalization.currentLocale != SupportedLocale.en ? L10n.of(context)!.phoneNumber.substring(0, 2) : L10n.of(context)!.phoneNumber}: ',
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    widget.partner.phone!,
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 5,
                                  ),
                                  SizedBox(
                                    height: 26,
                                    width: 70,
                                    child: TextButton(
                                      onPressed: () {
                                        broswer.launchUrl(Uri.parse('tel://${widget.partner.phone}'));
                                      },
                                      style: TextButton.styleFrom(
                                        padding: const EdgeInsets.all(3.0),
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        minimumSize: const Size(0, 0),
                                        backgroundColor: AppColor.primary,
                                      ),
                                      child: Text(
                                        L10n.of(context)!.callNow,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400,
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
                  ),
                  if (widget.isOwner) ...[
                    Column(
                      children: [
                        if (widget.order.acceptStatusId == 22 || widget.order.acceptStatusId == 32) ...[
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CountdownTimer(
                                  endTime: endTime,
                                  onEnd: () {
                                    countdownEnded = true;
                                  },
                                  widgetBuilder: (context, time) => SizedBox(
                                    width: 155,
                                    child: FloatingActionButton.extended(
                                      // Disable scaling animation
                                      heroTag: null,
                                      elevation: 0,
                                      highlightElevation: 0,
                                      backgroundColor: time == null
                                          ? widget.order.acceptStatusId == 32
                                              ? AppColor.paragraph.withOpacity(0.2)
                                              : AppColor.paragraph
                                          : AppColor.paragraph.withOpacity(0.2),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                      label: Text(
                                        time == null
                                            ? (doerFinish && widget.order.acceptStatusId == 32)
                                                ? L10n.of(context)!
                                                    .waitForRespond(L10n.of(context)!.doer)
                                                    .replaceAll(RegExp(r"Doer's "), '')
                                                : L10n.of(context)!.notComplete
                                            : '${time.min == null ? '00' : time.min.toString().padLeft(2, '0')} : ${time.sec.toString().padLeft(2, '0')}',
                                        style: TextStyle(
                                          color: time == null
                                              ? widget.order.acceptStatusId == 32
                                                  ? AppColor.paragraph.withOpacity(0.5)
                                                  : Colors.white
                                              : AppColor.paragraph.withOpacity(0.5),
                                        ),
                                      ),
                                      onPressed: widget.order.acceptStatusId == 32
                                          ? null
                                          : () {
                                              if (time == null) {
                                                dealDisputeDialog(
                                                  context: context,
                                                  order: widget.order,
                                                  partner: widget.partner,
                                                  isOwner: widget.isOwner,
                                                  notComplete: true,
                                                );
                                              }
                                            },
                                    ),
                                  ),
                                ),
                                const SizedBox(
                                  width: 15,
                                ),
                                SizedBox(
                                  width: 155,
                                  child: FloatingActionButton.extended(
                                    // Disable scaling animation
                                    heroTag: null,
                                    elevation: 0,
                                    highlightElevation: 0,
                                    backgroundColor: AppColor.primary,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                    label: Text(
                                      L10n.of(context)!.done,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                    onPressed: () async {
                                      final GlobalKey formKey = GlobalKey<FormState>();
                                      await Order.getDealById(context: context, ids: widget.order.id).then((deal) {
                                        if ((deal as Order).acceptStatusId == null) {
                                          // Order cancelled -> accept status set to null
                                          genericDialog(
                                            context: context,
                                            title: L10n.of(context)!.cannotFinishDeal,
                                            msg: L10n.of(context)!.doerCancelled,
                                            onDismissed: () {
                                              Navigator.of(context).pop();
                                              Navigator.of(context).pushReplacement(
                                                MaterialPageRoute(
                                                  builder: (context) => const PostDealRecordsScreen(tabIndex: 4),
                                                ),
                                              );
                                            },
                                          );
                                        } else {
                                          finishDealDialog(
                                            context: context,
                                            order: deal,
                                            partner: deal.finalApplicant!,
                                            formKey: formKey as GlobalKey<FormState>,
                                            controller: controller,
                                          );
                                        }
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 20.0),
                                child: SizedBox(
                                  width: 325,
                                  child: FloatingActionButton.extended(
                                    // Disable scaling animation
                                    heroTag: null,
                                    elevation: 0,
                                    highlightElevation: 0,
                                    backgroundColor: AppColor.primary,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                    label: Text(
                                      L10n.of(context)!.done,
                                      style: const TextStyle(
                                        color: Colors.white,
                                      ),
                                    ),
                                    onPressed: () async {
                                      final GlobalKey formKey = GlobalKey<FormState>();
                                      await Order.getDealById(context: context, ids: widget.order.id).then((deal) {
                                        if ((deal as Order).acceptStatusId == null) {
                                          // Order cancelled -> accept status set to null
                                          genericDialog(
                                            context: context,
                                            title: L10n.of(context)!.cannotFinishDeal,
                                            msg: L10n.of(context)!.doerCancelled,
                                            onDismissed: () {
                                              Navigator.of(context).pop();
                                              Navigator.of(context).pushReplacement(
                                                MaterialPageRoute(
                                                  builder: (context) => const PostDealRecordsScreen(tabIndex: 4),
                                                ),
                                              );
                                            },
                                          );
                                        } else {
                                          finishDealDialog(
                                            context: context,
                                            order: deal,
                                            partner: deal.finalApplicant!,
                                            formKey: formKey as GlobalKey<FormState>,
                                            controller: controller,
                                          );
                                        }
                                      });
                                    },
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 155,
                                child: FloatingActionButton.extended(
                                  // Disable scaling animation
                                  heroTag: null,
                                  elevation: 0,
                                  highlightElevation: 0,
                                  backgroundColor: AppColor.paragraph,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                  label: Text(
                                    L10n.of(context)!.cancelDeal,
                                    style: const TextStyle(
                                      color: Colors.white,
                                    ),
                                  ),
                                  onPressed: () {
                                    dealDisputeDialog(
                                      context: context,
                                      order: widget.order,
                                      partner: widget.partner,
                                      isOwner: widget.isOwner,
                                      notComplete: false,
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(
                                width: 15,
                              ),
                              CountdownTimer(
                                endTime: endTime,
                                onEnd: () {
                                  countdownEnded = true;
                                },
                                widgetBuilder: (context, time) => SizedBox(
                                  width: 155,
                                  child: FloatingActionButton.extended(
                                    // Disable scaling animation
                                    heroTag: null,
                                    elevation: 0,
                                    highlightElevation: 0,
                                    backgroundColor: time == null
                                        ? widget.order.acceptStatusId == 32
                                            ? AppColor.paragraph.withOpacity(0.2)
                                            : AppColor.paragraph
                                        : AppColor.paragraph.withOpacity(0.2),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                    label: Text(
                                      time == null
                                          ? (doerFinish && widget.order.acceptStatusId == 32)
                                              ? L10n.of(context)!
                                                  .waitForRespond(L10n.of(context)!.doer)
                                                  .replaceAll(RegExp(r"Doer's "), '')
                                              : L10n.of(context)!.notComplete
                                          : '${time.min == null ? '00' : time.min.toString().padLeft(2, '0')} : ${time.sec.toString().padLeft(2, '0')}',
                                      style: TextStyle(
                                        color: time == null
                                            ? widget.order.acceptStatusId == 32
                                                ? AppColor.paragraph.withOpacity(0.5)
                                                : Colors.white
                                            : AppColor.paragraph.withOpacity(0.5),
                                      ),
                                    ),
                                    onPressed: widget.order.acceptStatusId == 32
                                        ? null
                                        : () {
                                            if (time == null) {
                                              dealDisputeDialog(
                                                context: context,
                                                order: widget.order,
                                                partner: widget.partner,
                                                isOwner: widget.isOwner,
                                                notComplete: true,
                                              );
                                            }
                                          },
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(
                            height: 20,
                          ),
                        ],
                      ],
                    )
                  ] else ...[
                    if (widget.enableReminder) ...[
                      SizedBox(
                        width: 325,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(0, 20, 0, 20),
                          child: FloatingActionButton.extended(
                            // Disable scaling animation
                            heroTag: null,
                            elevation: 0,
                            highlightElevation: 0,
                            backgroundColor: AppColor.primary.withOpacity(0.9),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                            label: Text(
                              L10n.of(context)!.remindConfirm,
                              style: const TextStyle(color: Colors.white),
                            ),
                            onPressed: () async {
                              await Order.getDealById(context: context, ids: widget.order.id).then((deal) async {
                                if ((deal as Order).statusId == 14 && deal.acceptStatusId == 22) {
                                  await Order.finishDealreminder(id: deal.id).then(
                                    (res) => genericDialog(
                                      context: context,
                                      title: L10n.of(context)!.reminded,
                                      msg: res,
                                    ),
                                  );
                                } else if (deal.acceptStatusId == 32) {
                                  Map<String, dynamic>? notCompleted = await Order.fetchNotCompleted(id: deal.id);
                                  if (!context.mounted) return;
                                  genericDialog(
                                    context: context,
                                    title: '無法提醒',
                                    msg: '出單者已提出沒有完成',
                                    buttonText: '前往回應',
                                    onDismissed: () async {
                                      Navigator.of(context).pushReplacement(
                                        MaterialPageRoute(
                                          builder: (context) => ReplyScreen(
                                            order: deal,
                                            partner: deal.owner!,
                                            payment: deal.payment,
                                            isOwner: false,
                                            replyDetails: notCompleted!,
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                } else if (deal.statusId == 15) {
                                  if (!context.mounted) return;
                                  genericDialog(
                                    context: context,
                                    title: '無法提醒',
                                    msg: '出單者已確認完成',
                                    buttonText: L10n.of(context)!.goToReview,
                                    onDismissed: () async {
                                      Navigator.of(context).pushReplacement(
                                        MaterialPageRoute(
                                          builder: (context) => ReviewScreen(
                                            order: deal,
                                            partner: deal.owner!,
                                            payment: deal.payment,
                                            isOwner: false,
                                          ),
                                        ),
                                      );
                                    },
                                  );
                                }
                              });
                            },
                          ),
                        ),
                      ),
                    ] else ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 155,
                            child: FloatingActionButton.extended(
                              // Disable scaling animation
                              heroTag: null,
                              elevation: 0,
                              highlightElevation: 0,
                              backgroundColor: AppColor.paragraph,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                              label: Text(
                                L10n.of(context)!.cancelDeal,
                                style: const TextStyle(
                                  color: Colors.white,
                                ),
                              ),
                              onPressed: () {
                                dealDisputeDialog(
                                  context: context,
                                  order: widget.order,
                                  partner: widget.partner,
                                  isOwner: widget.isOwner,
                                  notComplete: false,
                                );
                              },
                            ),
                          ),
                          const SizedBox(
                            width: 15,
                          ),
                          CountdownTimer(
                            endTime: endTime,
                            onEnd: () {
                              countdownEnded = true;
                            },
                            widgetBuilder: (context, time) => SizedBox(
                              width: 155,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(10, 20, 0, 15),
                                child: FloatingActionButton.extended(
                                  // Disable scaling animation
                                  heroTag: null,
                                  elevation: 0,
                                  highlightElevation: 0,
                                  backgroundColor:
                                      time == null ? AppColor.primary : AppColor.paragraph.withOpacity(0.2),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                  label: Text(
                                    time == null
                                        ? L10n.of(context)!.completeDeal
                                        : '${time.min == null ? '00' : time.min.toString().padLeft(2, '0')} : ${time.sec.toString().padLeft(2, '0')}',
                                    style: TextStyle(
                                      color: time == null ? Colors.white : AppColor.paragraph.withOpacity(0.5),
                                    ),
                                  ),
                                  onPressed: () async {
                                    if (time == null) {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (context) => DoerFinishScreen(id: widget.order.id),
                                        ),
                                      );
                                    }
                                  },
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
