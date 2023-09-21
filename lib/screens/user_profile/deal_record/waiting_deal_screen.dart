import 'package:intl/intl.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:material_dialogs/shared/types.dart';

import '../../../config/definition.dart';
import '../../../enums/payment_method.dart';
import '../../../enums/supported_locale.dart';
import '../../../models/partner.dart';
import '../../../models/order.dart';
import '../../../utils/misc.dart';
import '../../order/view_order_screen.dart';
import 'partner_details_screen.dart';
import 'cancel_deal_screen.dart';
import 'created_deal_screen.dart';
import 'review_screen.dart';
import '../widgets/deal_record.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../styles/text.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart' as broswer;
import '../../../utils/toast.dart' as toast;

class WaitingDealScreen extends StatefulWidget {
  final Order order;
  final Partner partner;
  const WaitingDealScreen({
    super.key,
    required this.order,
    required this.partner,
  });

  @override
  State<WaitingDealScreen> createState() => _WaitingDealScreenState();
}

class _WaitingDealScreenState extends State<WaitingDealScreen> {
  final TextEditingController controller = TextEditingController();
  Map<String, dynamic> paymentDetails = {};
  int? id;
  String? createdTime;
  int? paymentId;
  String? paymentMethod;
  String? paymentTime;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      paymentDetails = await Order.getDealPaymentDetails(id: widget.order.id);
      id = widget.order.id;
      createdTime =
          DateFormat('yyyy-MM-dd hh:mm:ss').format(widget.order.createTime);
      paymentId = paymentDetails['id'];
      paymentMethod =
          PaymentMethod.fieldNamefromId(paymentDetails['payment_method']);
      paymentTime = DateFormat('yyyy-MM-dd hh:mm:ss')
          .format(DateTime.parse(paymentDetails['created_at']));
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
      resizeToAvoidBottomInset: false,
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Align(
        alignment: Alignment.bottomCenter,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: [
            SizedBox(
              width: 150,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 0, 0, 40),
                child: FloatingActionButton.extended(
                  // Disable scaling animation
                  heroTag: null,
                  elevation: 0,
                  backgroundColor: AppColor.error.withOpacity(0.9),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5)),
                  label: const Text(
                    '取消合作',
                    style: TextStyle(color: Colors.white),
                  ),
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) =>
                            CancelDealScreen(order: widget.order),
                      ),
                    );
                  },
                ),
              ),
            ),
            SizedBox(
              width: 150,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 0, 0, 40),
                child: FloatingActionButton.extended(
                  // Disable scaling animation
                  heroTag: null,
                  elevation: 0,
                  backgroundColor: AppColor.primary.withOpacity(0.7),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5)),
                  label: const Text(
                    '確定完成',
                    style: TextStyle(color: Colors.white),
                  ),
                  onPressed: () {
                    final GlobalKey formKey = GlobalKey<FormState>();
                    Dialogs.materialDialog(
                      onClose: (value) {
                        Future.delayed(
                          const Duration(
                            milliseconds: 100,
                          ),
                        ).then(
                          (value) => controller.clear(),
                        );
                      },
                      context: context,
                      title: '任務完成',
                      titleStyle: const TextStyle(
                        color: AppColor.primary,
                        fontSize: 17,
                      ),
                      customViewPosition: CustomViewPosition.BEFORE_ACTION,
                      customView: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20.0),
                        child: Form(
                          key: formKey,
                          child: TextFormField(
                            controller: controller,
                            autovalidateMode:
                                AutovalidateMode.onUserInteraction,
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return '密碼不得爲空';
                              }
                              return null;
                            },
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(5),
                              ),
                              contentPadding: const EdgeInsets.only(
                                left: 12,
                              ),
                              floatingLabelBehavior:
                                  FloatingLabelBehavior.always,
                              labelText: '請輸入密碼',
                              labelStyle: const TextStyle(
                                fontSize: 16,
                                color: AppColor.primary,
                              ),
                              errorStyle: const TextStyle(
                                fontSize: 12,
                              ),
                            ),
                            obscureText: true,
                            style: const TextStyle(
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                      actions: [
                        OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            minimumSize: Size(
                                MediaQuery.of(context).size.width * 0.35, 35),
                            backgroundColor: Colors.transparent,
                            foregroundColor: AppColor.paragraph,
                          ),
                          onPressed: () {
                            Navigator.of(context).pop();
                          },
                          child: Text(
                            '關閉',
                            style: TextStyle(
                              color: AppColor.paragraph,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            elevation: 0,
                            minimumSize: Size(
                                MediaQuery.of(context).size.width * 0.35, 35),
                            backgroundColor: AppColor.secondary,
                          ),
                          onPressed: () async {
                            closeKeyboard();
                            if (!((formKey.currentState as FormState)
                                .validate())) {
                              return;
                            }
                            await Order.finishDeal(
                              id: widget.order.id,
                              password: controller.text,
                            ).then((value) {
                              Navigator.of(context).pop();
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => ReviewScreen(
                                    order: widget.order,
                                    partner: widget.partner,
                                  ),
                                ),
                              );
                            }).catchError((error) {
                              toast.alert(error
                                  .toString()
                                  .replaceFirst('Exception: ', ''));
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
                      ],
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
      body: WillPopScope(
        onWillPop: () async {
          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => const CreatedDealScreen(tabindex: 2),
            ),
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
                                    '交易編號: ${id ?? ''}',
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
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  const Text(
                                    '如做DEAL者完成任務請按<確定完成>',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColor.primary,
                                    ),
                                  ),
                                ],
                              )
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
                        const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Padding(
                              padding: EdgeInsets.all(8.0),
                              child: Text(
                                '做DEAL者',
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
                                  Row(
                                    children: [
                                      Text(
                                        '用戶名稱: ',
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                        ),
                                      ),
                                      TextButton(
                                        onPressed: () {
                                          Navigator.of(context).push(
                                            MaterialPageRoute(
                                              builder: (context) =>
                                                  PartnerDetailsScreen(
                                                      partner: widget.partner),
                                            ),
                                          );
                                        },
                                        style: TextButton.styleFrom(
                                          padding: EdgeInsets.zero,
                                          minimumSize: const Size(0, 0),
                                          tapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                        ),
                                        child: Text(
                                          widget.partner.username,
                                          style: const TextStyle(
                                            color: AppColor.primary,
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    children: [
                                      Text(
                                        '手機號碼: ',
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                        ),
                                      ),
                                      UnderlineText(
                                        text: widget.partner.phone,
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
                                        child: ElevatedButton(
                                          onPressed: () {
                                            broswer.launchUrl(Uri.parse(
                                                'tel://${widget.partner.phone}'));
                                          },
                                          style: ElevatedButton.styleFrom(
                                            elevation: 0,
                                            padding: EdgeInsets.zero,
                                            alignment: Alignment.center,
                                          ),
                                          child: const Text(
                                            '立即致電',
                                            style: TextStyle(
                                                color: Colors.white,
                                                fontSize: 12),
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
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
