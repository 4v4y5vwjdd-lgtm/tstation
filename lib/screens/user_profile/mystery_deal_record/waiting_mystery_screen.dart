import 'package:flutter/material.dart';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:flutter_countdown_timer/index.dart';
import 'package:get_it/get_it.dart';
import 'package:material_symbols_icons/material_symbols_icons.dart';
import 'package:photo_view/photo_view.dart';
import 'package:url_launcher/url_launcher.dart' as broswer;

import '../../../config/definition.dart';
import '../../../enums/mystery_order_status.dart';
import '../../../enums/service_type.dart';
import '../../../enums/supported_locale.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/mystery_order.dart';
import '../../../models/mystery_payment.dart';
import '../../../models/not_completed.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/payment.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../../../widgets/layout_box.dart';
import '../../../widgets/navigation.dart';
import '../../../widgets/popup_menu.dart';
import '../../../widgets/screen/view_mystery_screen.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../../order/apis/mystery_api.dart';
import '../../order/apis/mystery_debate_api.dart';
import '../../order/apis/mystery_order_api.dart';
import '../deal_record/do_mystery_screen.dart';
import '../deal_record/doer_finish_screen.dart';
import '../deal_record/partner_details_screen.dart';
import '../deal_record/post_mystery_screen.dart';
import '../widgets/deal_record.dart';
import '../widgets/mystery_deal_record.dart';
import '../widgets/mystery_order_detail_card.dart';
import 'mystery_finish_screen.dart';
import 'mystery_not_complete_screen.dart';
import 'mystery_reply_screen.dart';
import 'mystery_review_screen.dart';

class WaitingMysteryScreen extends StatefulWidget {
  final MysteryOrder order;
  final Partner partner;
  final bool isApplicant;
  final bool enableReminder;
  final MysteryPayment? payment;
  const WaitingMysteryScreen({
    super.key,
    required this.order,
    required this.partner,
    required this.isApplicant,
    this.enableReminder = false,
    required this.payment,
  });

  @override
  State<WaitingMysteryScreen> createState() => _WaitingMysteryScreenState();
}

class _WaitingMysteryScreenState extends State<WaitingMysteryScreen> {
  final TextEditingController controller = TextEditingController();
  String? paymentId;
  String? paymentMethod;
  String? paymentTime;
  bool doerFinish = false;
  bool covered = false;
  String? complainCount;
  int? endTime;
  List<PopupMenuEntry> popupMenuButtons = [];
  bool countdownEnded = false;
  String? partnerName;

  final bodyKey = GlobalKey();
  final floatingButtonKey = GlobalKey();
  final User user = GetIt.instance.get<User>();

  List<PopupMenuEntry<dynamic>> _buildPopupButtons() {
    return [];/*widget.enableReminder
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
              NotCompleted? notCompleted = await Order.fetchNotCompleted(id: deal.id);
              if (!mounted) return;
              genericDialog(
                context: context,
                title: L10n.of(context)!.cannotRemind,
                msg: L10n.of(context)!.dealerNotComplete,
                buttonText: L10n.of(context)!.goToReply,
                onDismissed: () async {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => ReplyScreen(
                        order: deal,
                        partner: deal.owner!,
                        payment: deal.payment,
                        isOwner: false,
                        notCompleted: notCompleted!,
                      ),
                    ),
                  );
                },
              );
            } else if (deal.statusId == 15) {
              if (!mounted) return;
              genericDialog(
                context: context,
                title: L10n.of(context)!.cannotRemind,
                msg: L10n.of(context)!.dealerConfirmed,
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
        if (widget.order.acceptStatusId == 22) ...[
          PopupMenuItem(
            value: 0,
            onTap: () {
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
                  L10n.of(context)!.notComplete,
                  style: const TextStyle(
                    color: Colors.black,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const PopupMenuDivider(
            height: 0,
          ),
        ] else ...[
          PopupMenuItem(
            value: 1,
            onTap: () {
              dealDisputeDialog(
                context: context,
                order: widget.order,
                partner: widget.partner,
                isOwner: widget.isOwner,
                notComplete: false,
              );
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                Text(
                  L10n.of(context)!.proposeCancelDeal,
                  style: const TextStyle(
                    color: Colors.black,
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
      ],
      PopupMenuItem(
        value: 2,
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
                  Navigator.of(context)
                      .push(
                    MaterialPageRoute(
                      builder: (context) => PartnerPostDealScreen(
                        tabIndex: 1,
                        partnerId: user.id!,
                      ),
                    ),
                  )
                      .then((value) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) => const DealAppLayout(index: 4),
                      ),
                          (route) => false,
                    );
                  });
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
    ];*/
  }

  @override
  void initState() {
    endTime = (widget.order.createdAt!.millisecondsSinceEpoch + (int.tryParse(Global.settings['finish_time']) ?? 0) * 60 * 1000);
    paymentId = widget.payment?.paymentId;
    paymentMethod = widget.payment?.paymentMethod;
    paymentTime = widget.payment?.paymentTime;
    doerFinish = widget.order.completedAt!= null;
    Future.delayed(Duration.zero, () {
      covered = checkWidgetOverlap(bodyKey, floatingButtonKey);
      partnerName = AppLocalization.currentLocale == SupportedLocale.en
          ? '${widget.partner.title.name.en} ${widget.partner.lastname}'
          : '${widget.partner.lastname} (${widget.partner.title.name.get(AppLocalization.currentLocale!)})';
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
            return widget.isApplicant
                ? const DoMysteryScreen(tabIndex: 2)
                : widget.order.orderStatus == MysteryOrderStatus.executing.id
                ? const PostMysteryScreen(tabIndex: 2)
                : const PostMysteryScreen(tabIndex: 2);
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
              items: _buildPopupButtons().reversed.toList(),
            ),
          ],
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) {
                  return widget.isApplicant
                      ? const DoMysteryScreen(tabIndex: 2)
                      : widget.order.orderStatus == MysteryOrderStatus.executing.id
                      ? const PostMysteryScreen(tabIndex: 2)
                      : const PostMysteryScreen(tabIndex: 2);
                }),
              );
            },
          ),
          title: Text(
            L10n.of(context)!.orderInfo,
            style: const TextStyle(
              fontSize: 18.0,
              color: Colors.white,
            ),
          ),
          centerTitle: true,
        ),
        resizeToAvoidBottomInset: false,
        body: Stack(
          alignment: Alignment.center,
          children: [
            SizedBox(
              height: MediaQuery.of(context).size.height,
              child: ScrollConfiguration(
                behavior: DisableScrollGlow(),
                child: SingleChildScrollView(
                  child: Padding(
                    key: bodyKey,
                    padding: EdgeInsets.fromLTRB(8, 8, 8, covered ? 85 : 8),
                    child: Column(
                      children: [
                        LayoutBox(
                          title: MysteryOrderStatus.fromId(widget.order.orderStatus!).getLocalizedLabel(context)/*widget.isApplicant ? 'widget.order.statusName' : 'widget.order.acceptStatusName'*/,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(8, 5, 8, 8),
                            child: Row(
                              children: [
                                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Row(
                                    children: [
                                      Text(
                                        '${L10n.of(context)!.orderNumber}: ',
                                        style: TextStyle(
                                          color: AppColor.title,
                                          fontSize: 14,
                                        ),
                                      ),
                                      Text(
                                        '${widget.payment?.orderId}',
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (widget.isApplicant) ...[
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
                                          paymentId ?? '',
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
                                          localTimezone(widget.payment?.paidAt) ?? paymentTime ?? '',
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
                                        localTimezone(widget.order.createdAt) ?? '',
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ),
                                  if (widget.isApplicant &&
                                      widget.order.evident == null &&
                                      widget.order.completedRemark == null &&
                                      widget.order.completedAt != null) ...[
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
                                          localTimezone(widget.order.completedAt)!,
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 14,
                                            height: 1.4,
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                  if (widget.order.orderStatus == MysteryOrderStatus.executing.id) ...[
                                    const SizedBox(
                                      height: 5,
                                    ),
                                    Text(
                                      widget.isApplicant ? L10n.of(context)!.doerFinishTip : L10n.of(context)!.doerFinishTip2,
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: AppColor.secondary,
                                      ),
                                    )
                                  ],
                                  if (!widget.isApplicant && widget.order.orderStatus == MysteryOrderStatus.executing.id) ...[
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
                                ])
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        // TODO 完成留言
                        if (widget.order.evident != null || widget.order.completedRemark != null) ...[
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
                                        localTimezone(widget.order.completedAt) ?? '',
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
                                          text: widget.order.completedRemark,
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 14,
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                  if (widget.order.evident != null) ...[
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
                                      height: 8,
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
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                        ],
                        LayoutBox(
                          title: widget.order.isMystery ? L10n.of(context)!.mysteryDetail : L10n.of(context)!.serviceDetail,
                          child: MysteryOrderDetailCard(
                             order: widget.order,
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        LayoutBox(
                          title: widget.isApplicant ? L10n.of(context)!.doer : L10n.of(context)!.dealer,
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
                                        TextButton(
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
                                          width: 8,
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            broswer.launchUrl(Uri.parse('tel://${widget.partner.phone}'));
                                          },
                                          style: TextButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                            minimumSize: const Size(0, 0),
                                            backgroundColor: AppColor.primary,
                                          ),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 8),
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
                                    if (widget.order.orderStatus != MysteryOrderStatus.confirm.id) ...[
                                      const SizedBox(
                                        height: 5,
                                      ),
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            L10n.of(context)!.cancelDealTip,
                                            style: TextStyle(
                                              color: AppColor.paragraph,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(
                                            width: 5,
                                          ),
                                          OutlinedButton(
                                            style: ButtonStyle(
                                              padding: WidgetStateProperty.all(
                                                EdgeInsets.zero,
                                              ),
                                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                              minimumSize: WidgetStateProperty.all(Size.zero),
                                              side: WidgetStateProperty.all(
                                                BorderSide(
                                                  color: AppColor.paragraph,
                                                ),
                                              ),
                                              shape: WidgetStateProperty.all(
                                                RoundedRectangleBorder(
                                                  borderRadius: BorderRadius.circular(5),
                                                ),
                                              ),
                                            ),
                                            child: Padding(
                                              padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 8),
                                              child: Text(
                                                L10n.of(context)!.proposeCancelDeal,
                                                style: TextStyle(
                                                  color: AppColor.paragraph,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ),
                                            onPressed: () {
                                              // TODO 提出取消
                                              mysteryDisputeDialog(
                                                context: context,
                                                order: widget.order,
                                                partner: widget.partner,
                                                isOwner: widget.order.owner?.id == user.id,
                                                notComplete: false,
                                              );
                                            },
                                          ),
                                        ],
                                      ),
                                    ],
                                    if (widget.isApplicant && widget.order.orderStatus == MysteryOrderStatus.confirm.id) ...[
                                      const SizedBox(
                                        height: 5,
                                      ),
                                      Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                          L10n.of(context)!.notCompleteTip,
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: AppColor.paragraph,
                                            ),
                                          ),
                                          const SizedBox(
                                            width: 5,
                                          ),
                                          CountdownTimer(
                                            endTime: endTime,
                                            onEnd: () {
                                              countdownEnded = true;
                                            },
                                            widgetBuilder: (context, time) => OutlinedButton(
                                              style: ButtonStyle(
                                                padding: WidgetStateProperty.all(
                                                  EdgeInsets.zero,
                                                ),
                                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                                minimumSize: WidgetStateProperty.all(Size.zero),
                                                side: WidgetStateProperty.all(
                                                  BorderSide(
                                                    color: time == null ? AppColor.paragraph : AppColor.paragraph.withOpacity(0.2),
                                                  ),
                                                ),
                                                shape: WidgetStateProperty.all(
                                                  RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(5),
                                                  ),
                                                ),
                                              ),
                                              onPressed: () async {
                                                if (time == null) {
                                                  // TODO 提出未完成
                                                  MysteryDeal deal = await MysteryApi.getDealById(id: widget.order.mysteryId);
                                                  if(context.mounted ) {
                                                    Navigator.of(context).push(
                                                        MaterialPageRoute(
                                                            builder: (context) =>MysteryNotCompleteScreen(order: widget.order, deal: deal,)
                                                        )
                                                    );
                                                  }
                                                  /*dealDisputeDialog(
                                                    context: context,
                                                    order: widget.order,
                                                    partner: widget.partner,
                                                    isOwner: widget.isOwner,
                                                    notComplete: true,
                                                  );*/
                                                }
                                              },
                                              child: Padding(
                                                padding: const EdgeInsets.symmetric(vertical: 3.0, horizontal: 8),
                                                child: Text(
                                                  time == null
                                                      ? (widget.order.orderStatus == MysteryOrderStatus.debatable.id)
                                                      ? L10n.of(context)!
                                                      .waitForRespond(L10n.of(context)!.doer)
                                                      .replaceAll(RegExp(r"Doer's "), '')
                                                      : L10n.of(context)!.notComplete
                                                      : '${time.min == null ? '00' : time.min.toString().padLeft(2, '0')} : ${time.sec.toString().padLeft(2, '0')}',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: time != null ? AppColor.paragraph.withOpacity(0.5) : AppColor.paragraph,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      )
                                    ],
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              key: floatingButtonKey,
              bottom: 20,
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.8,
                child: widget.enableReminder
                    ? widget.isApplicant
                    ? null
                    : FloatingActionButton.extended(
                  // Disable scaling animation
                  heroTag: null,
                  elevation: 0,
                  highlightElevation: 0,
                  backgroundColor: AppColor.primary.withOpacity(0.7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                  label: Text(
                    L10n.of(context)!.remindConfirm,
                    style: const TextStyle(color: Colors.white),
                  ),
                  onPressed: () async {
                    // TODO 提醒确认
                    final newOrder = await MysteryOrderApi.getOrderById(orderId: widget.order.id);
                    final orderStatus = newOrder.orderStatus != null ?
                    MysteryOrderStatus.fromId(newOrder.orderStatus!) : null;
                    if(orderStatus == MysteryOrderStatus.executing || orderStatus == MysteryOrderStatus.confirm){
                      final res = await MysteryOrderApi.doReminder(orderId: newOrder.id);
                      if(!context.mounted)return;
                      genericDialog(
                        context: context,
                        title: L10n.of(context)!.reminded,
                        msg: res,
                      );
                    }else if(orderStatus == MysteryOrderStatus.complete){
                      if(!context.mounted)return;
                      genericDialog(
                        context: context,
                        title: L10n.of(context)!.cannotRemind,
                        msg: L10n.of(context)!.dealerConfirmed,
                        buttonText: L10n.of(context)!.goToReview,
                        onDismissed: () async {
                          final payment = await MysteryPayment.fetchPaymentDetails(orderId: newOrder.id);
                          if(!context.mounted)return;
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (context) => MysteryReviewScreen(
                                order: newOrder,
                                partner: newOrder.applicant!,
                                payment: payment,
                                isOwner: true,
                              ),
                            ),
                          );
                        },
                      );
                    }else if(orderStatus == MysteryOrderStatus.debatable){
                      final notCompleteFuture =  MysteryDebateApi.getDebate(orderId: newOrder.id);
                      final dealFuture =  MysteryApi.getDealById(id: newOrder.mysteryId);
                      final notComplete = await notCompleteFuture;
                      final deal = await dealFuture;
                      if (!context.mounted) return;
                      genericDialog(
                        context: context,
                        title: L10n.of(context)!.cannotRemind,
                        msg: L10n.of(context)!.dealerNotComplete,
                        buttonText: L10n.of(context)!.goToReply,
                        onDismissed: () async {
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (context) => MysteryReplyScreen(
                                order: newOrder,
                                partner: newOrder.applicant!,
                                notCompleted: notComplete,
                                isOwner: true,
                                deal: deal,

                              ),
                            ),
                          );
                        },
                      );
                    }
                   /* await Order.getDealById(context: context, ids: widget.order.id).then((deal) async {
                      if ((deal as Order).statusId == 14 && deal.acceptStatusId == 22) {
                        await Order.finishDealreminder(id: deal.id).then(
                              (res) => genericDialog(
                            context: context,
                            title: L10n.of(context)!.reminded,
                            msg: res,
                          ),
                        );
                      } else if (deal.acceptStatusId == 32) {
                        NotCompleted? notCompleted = await Order.fetchNotCompleted(id: deal.id);
                        if (!context.mounted) return;
                        genericDialog(
                          context: context,
                          title: L10n.of(context)!.cannotRemind,
                          msg: L10n.of(context)!.dealerNotComplete,
                          buttonText: L10n.of(context)!.goToReply,
                          onDismissed: () async {
                            Navigator.of(context).pushReplacement(
                              MaterialPageRoute(
                                builder: (context) => ReplyScreen(
                                  order: deal,
                                  partner: deal.owner!,
                                  payment: deal.payment,
                                  isOwner: false,
                                  notCompleted: notCompleted!,
                                ),
                              ),
                            );
                          },
                        );
                      } else if (deal.statusId == 15) {
                        if (!context.mounted) return;
                        genericDialog(
                          context: context,
                          title: L10n.of(context)!.cannotRemind,
                          msg: L10n.of(context)!.dealerConfirmed,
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
                    });*/
                  },
                )
                    : widget.isApplicant
                    ? FloatingActionButton.extended(
                  // Disable scaling animation
                  heroTag: null,
                  elevation: 0,
                  highlightElevation: 0,
                  backgroundColor: AppColor.primary.withOpacity(0.7),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                  label: Text(
                    L10n.of(context)!.done,
                    style: const TextStyle(
                      color: Colors.white,
                    ),
                  ),
                  onPressed: () async {
                    final GlobalKey formKey = GlobalKey<FormState>();
                    // 完成弹窗
                    showPaymentVerifyDialog(
                        context: context,
                        title: L10n.of(context)!.completeOrder,
                        onVerified: (password) async {
                          await MysteryOrderApi.settled(orderId: widget.order.id).then((order) {
                            if (context.mounted) {
                              Navigator.of(context).push(MaterialPageRoute(
                                  builder: (context) => DoMysteryScreen(
                                    tabIndex: 3,
                                  )));
                            }
                          });
                        });
                    /*finishDealDialog(
                      context: context,
                      order: widget.order,
                      partner: widget.order.finalApplicant!,
                      formKey: formKey as GlobalKey<FormState>,
                      controller: controller,
                    );*/
                  },
                )
                    : CountdownTimer(
                  endTime: endTime,
                  onEnd: () {
                    countdownEnded = true;
                  },
                  widgetBuilder: (context, time) => FloatingActionButton.extended(
                    // Disable scaling animation
                    heroTag: null,
                    elevation: 0,
                    highlightElevation: 0,
                    backgroundColor: time == null ? AppColor.primary : AppColor.paragraph.withOpacity(0.2),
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
                        //  盲盒发布者完成页面
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => MysteryFinishScreen(id: widget.order.id),
                          ),
                        );
                      }
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
