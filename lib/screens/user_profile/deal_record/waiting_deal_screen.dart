import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_countdown_timer/flutter_countdown_timer.dart';
import 'package:loader_overlay/loader_overlay.dart';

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
import '../../../styles/text.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../../../widgets/popup_menu.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../widgets/deal_record.dart';

import 'do_deal_records_screen.dart';
import 'post_deal_records_screen.dart';
import 'partner_details_screen.dart';
import 'review_screen.dart';

class WaitingDealScreen extends StatefulWidget {
  final Order order;
  final Partner partner;
  final bool isOwner;
  final bool enableReminder;
  final Payment? payment;
  final Map<String, dynamic>? replyDetails;
  const WaitingDealScreen({
    super.key,
    required this.order,
    required this.partner,
    required this.isOwner,
    this.enableReminder = false,
    required this.payment,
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
  List<PopupMenuItem> popupMenuButtons = [];
  bool canFinish = false;
  String? partnerName;

  @override
  void initState() {
    endTime = (DateTime.tryParse(widget.payment!.paymentTime!)!.millisecondsSinceEpoch + 1800000);
    createdTime = localTimezone(widget.order.createTime);
    paymentId = widget.payment?.id;
    paymentMethod = widget.payment?.paymentMethod;
    receiveMethod = widget.payment?.receiveMethod;
    paymentTime = widget.payment?.paymentTime;
    doerFinish = widget.payment?.finishTime != null;
    if (widget.replyDetails?.isNotEmpty ?? false) {
      complainCount = widget.replyDetails!['count'].toString();
    }

    Future.delayed(Duration.zero, () {
      partnerName = AppLocalization.currentLocale == SupportedLocale.en
          ? '${widget.partner.title.name.en} ${widget.partner.lastname}'
          : '${widget.partner.lastname} ${widget.partner.title.name.get(AppLocalization.currentLocale!)}';
      popupMenuButtons = widget.enableReminder
          ? [
              PopupMenuItem(
                value: 0,
                onTap: () async {
                  await Order.finishDealreminder(
                    id: widget.order.id,
                  ).then((value) {
                    remindedDialog(
                      context: context,
                    );
                  });
                },
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '提醒確認',
                      style: TextStyle(
                        color: Colors.black,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
            ]
          : [
              PopupMenuItem(
                value: 0,
                onTap: widget.order.acceptStatusId == 32
                    ? null
                    : widget.replyDetails?['count'] != 2
                        ? () {
                            notCompleteDialog(
                              order: widget.order,
                              partner: widget.partner,
                              isOwner: widget.isOwner,
                              doerFinish: doerFinish,
                              context: context,
                            );
                          }
                        : () {
                            maxNotCompleteCountDialog(
                              context: context,
                            );
                          },
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      doerFinish != null
                          ? (doerFinish! && widget.isOwner)
                              ? widget.order.acceptStatusId == 32
                                  ? '等待做Deal者回應'
                                  : L10n.of(context)!.notComplete
                              : L10n.of(context)!.cancelDeal
                          : '',
                      style: TextStyle(
                        color: widget.order.acceptStatusId == 32 ? AppColor.paragraph : Colors.black,
                        fontSize: 15,
                      ),
                    ),
                  ],
                ),
              ),
              PopupMenuItem(
                value: 1,
                onTap: widget.isOwner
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
                              Payment? updatedPayment;
                              context.loaderOverlay.show();
                              await Order.finishDeal(
                                id: widget.order.id,
                                password: controller.text,
                              ).then((value) async {
                                updatedPayment = (await Payment.fetchPaymentDetails(id: widget.order.id));
                                setState(() {});
                              }).then((value) {
                                Navigator.of(context).pop();
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => ReviewScreen(
                                      order: widget.order,
                                      partner: widget.partner,
                                      payment: updatedPayment,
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
                              L10n.of(context)!.done,
                              style: TextStyle(
                                color: AppColor.paragraph,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        );
                      }
                    : canFinish
                        ? () {
                            showDoerFinishDealDialog(
                              context: context,
                              id: widget.order.id,
                            );
                          }
                        : null,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      widget.isOwner
                          ? L10n.of(context)!.done
                          : canFinish
                              ? '任務完成'
                              : '尚未能完成',
                      style: TextStyle(
                        color: widget.isOwner
                            ? Colors.black
                            : canFinish
                                ? Colors.black
                                : AppColor.paragraph.withOpacity(0.5),
                        fontSize: 15,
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
    return Scaffold(
      appBar: AppBar(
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
                        ? const DoDealRecordsScreen(tabindex: 1)
                        : const DoDealRecordsScreen(tabindex: 2);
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
                        Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                L10n.of(context)!.inProgress,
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
                                    '${L10n.of(context)!.transactionNumber}: ${widget.order.id}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${L10n.of(context)!.createdAt}: ${createdTime ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '${widget.isOwner ? L10n.of(context)!.paymentNumber : '收款'}: ${paymentId ?? ''}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  widget.isOwner
                                      ? Text(
                                          '${L10n.of(context)!.paymentMethod}: ${paymentMethod ?? ''}',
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
                                          '${L10n.of(context)!.paymentTime}: ${paymentTime ?? ''}',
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
                                            widget.isOwner ? L10n.of(context)!.doerFinishTip : '如完成任務請按<任務完成>',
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
                                                    '需至少等待30分鐘才可按下<任務完成>，如在30分鐘内完成請聯絡發DEAL者確認完成',
                                                    style: TextStyle(
                                                      fontSize: 12,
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
                            children: [
                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  '${L10n.of(context)!.propose}${L10n.of(context)!.notComplete} - ${L10n.of(context)!.times(int.parse(complainCount!))}',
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
                                      '${L10n.of(context)!.proposedReasons}: ',
                                      style: const TextStyle(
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
                                      '${L10n.of(context)!.detailComment}: ',
                                      style: const TextStyle(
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
                                      Text(
                                        '${L10n.of(context)!.doer}:',
                                        style: const TextStyle(
                                          fontSize: 14,
                                          color: AppColor.primary,
                                        ),
                                      ),
                                      Text(
                                        '#${L10n.of(context)!.disagree}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColor.paragraph,
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 5,
                                      ),
                                      Text(
                                        '${L10n.of(context)!.detailResponse}: ',
                                        style: const TextStyle(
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
                                      Text(
                                        '${L10n.of(context)!.doer}: 待回應...',
                                        style: const TextStyle(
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
                              Row(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Text(
                                      L10n.of(context)!.finishImage,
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
                        Row(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: Text(
                                L10n.of(context)!.dealDetail,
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
                                AppToast.alert('未連接網絡');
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
                                widget.isOwner ? L10n.of(context)!.doer : '發DEAL者',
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
                                  Row(
                                    children: [
                                      Text(
                                        '${L10n.of(context)!.username}: ',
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
                                    '${L10n.of(context)!.name}: $partnerName',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        '${L10n.of(context)!.phoneNumber}: ',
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
                                          child: Text(
                                            L10n.of(context)!.callNow,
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
                                  highlightElevation: 0,
                                  backgroundColor: widget.order.acceptStatusId == 32
                                      ? AppColor.paragraph.withOpacity(0.3)
                                      : AppColor.error.withOpacity(0.9),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                  label: Text(
                                    doerFinish != null
                                        ? (doerFinish! && widget.isOwner)
                                            ? widget.order.acceptStatusId == 32
                                                ? '等待做Deal者回應'
                                                : L10n.of(context)!.notComplete
                                            : L10n.of(context)!.cancelDeal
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
                                              notCompleteDialog(
                                                order: widget.order,
                                                partner: widget.partner,
                                                isOwner: widget.isOwner,
                                                doerFinish: doerFinish,
                                                context: context,
                                              );
                                            }
                                          : () {
                                              maxNotCompleteCountDialog(
                                                context: context,
                                              );
                                            },
                                ),
                              ),
                            ),
                            CountdownTimer(
                              endTime: endTime,
                              onEnd: () {
                                canFinish = true;
                              },
                              widgetBuilder: (context, time) {
                                return SizedBox(
                                  width: 150,
                                  child: Padding(
                                    padding: const EdgeInsets.fromLTRB(0, 20, 0, 20),
                                    child: FloatingActionButton.extended(
                                      // Disable scaling animation
                                      heroTag: null,
                                      elevation: 0,
                                      highlightElevation: 0,
                                      backgroundColor: widget.isOwner
                                          ? AppColor.primary.withOpacity(0.7)
                                          : time == null
                                              ? AppColor.primary.withOpacity(0.7)
                                              : AppColor.paragraph.withOpacity(0.3),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                      label: Text(
                                        widget.isOwner
                                            ? L10n.of(context)!.done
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
                                                    Payment? updatedPayment;
                                                    context.loaderOverlay.show();
                                                    await Order.finishDeal(
                                                      id: widget.order.id,
                                                      password: controller.text,
                                                    ).then((value) async {
                                                      updatedPayment =
                                                          (await Payment.fetchPaymentDetails(id: widget.order.id));
                                                      setState(() {});
                                                    }).then((value) {
                                                      Navigator.of(context).pop();
                                                      Navigator.of(context).push(
                                                        MaterialPageRoute(
                                                          builder: (context) => ReviewScreen(
                                                            order: widget.order,
                                                            partner: widget.partner,
                                                            payment: updatedPayment,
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
                              highlightElevation: 0,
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
                                  remindedDialog(
                                    context: context,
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
