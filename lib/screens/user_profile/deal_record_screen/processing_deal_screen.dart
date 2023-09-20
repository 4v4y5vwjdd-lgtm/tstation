import 'package:flutter/material.dart';

import 'package:intl/intl.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:material_dialogs/shared/types.dart';
import 'package:url_launcher/url_launcher.dart' as broswer;

import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../styles/text.dart';
import '../../../utils/misc.dart';
import '../../../utils/permission.dart';
import '../../order/view_order_screen.dart';
import '../widgets/deal_record.dart';

import 'accepted_deal_screen.dart';
import 'cancel_deal_screen.dart';
import 'created_deal_screen.dart';
import 'partner_details_screen.dart';
import 'review_screen.dart';

class ProcessingDealScreen extends StatefulWidget {
  final Order order;
  final Partner partner;
  const ProcessingDealScreen({
    super.key,
    required this.order,
    required this.partner,
  });

  @override
  State<ProcessingDealScreen> createState() => _ProcessingDealScreen();
}

class _ProcessingDealScreen extends State<ProcessingDealScreen> {
  bool _aliPay = false;
  bool _wechatPay = false;
  final GlobalKey<FormState> _formKey = GlobalKey();
  final GlobalKey<FormFieldState> _toggleFieldKey = GlobalKey();
  bool validate = true;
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
          '做Deal内容',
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
                    Dialogs.materialDialog(
                      context: context,
                      customViewPosition: CustomViewPosition.BEFORE_ACTION,
                      customView: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: Column(
                            children: [
                              Text(
                                '提出取消合作',
                                style: TextStyle(
                                  color: AppColor.primary,
                                  fontSize: 17,
                                ),
                              ),
                              // 调整标题和线之间的间距
                              Divider(
                                color: AppColor.secondary,
                                thickness: 2,
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Text(
                                '確定要取消合作?',
                                style: TextStyle(color: AppColor.paragraph),
                              ),
                              Text(
                                '取消合作會記錄在你的個人評級檔案',
                                style: TextStyle(color: AppColor.paragraph),
                              ),
                            ],
                          )),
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
                            '否',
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
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) =>
                                    CancelDealScreen(order: widget.order),
                              ),
                            );
                          },
                          child: Text(
                            '是',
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
                      context: context,
                      customViewPosition: CustomViewPosition.BEFORE_ACTION,
                      customView: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 20.0),
                          child: Column(
                            children: [
                              Text(
                                '任務完成',
                                style: TextStyle(
                                  color: AppColor.primary,
                                  fontSize: 17,
                                ),
                              ),
                              // 调整标题和线之间的间距
                              Divider(
                                color: AppColor.secondary,
                                thickness: 2,
                              ),
                              Text(
                                '可添加相片',
                                style: TextStyle(color: AppColor.primary),
                              ),
                              Container(
                                width: 70,
                                height: 70,
                                decoration: BoxDecoration(
                                  shape: BoxShape.rectangle,
                                  border: Border.all(
                                    color: Colors.grey,
                                    width: 1.0,
                                  ),
                                  borderRadius: const BorderRadius.all(
                                      Radius.circular(8.0)),
                                ),
                                child: IconButton(
                                  iconSize: 40,
                                  icon: const Icon(Icons.image),
                                  onPressed: () async {
                                    final perms = {
                                      'storage': await requestStoragePerm(
                                          openSetting: false),
                                      'camera': await requestCameraPerm(
                                          openSetting: false)
                                    };
                                  },
                                ),
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Text(
                                '請選擇收款方式',
                                style: TextStyle(color: AppColor.primary),
                              ),
                              Form(
                                key: _formKey,
                                child: FormField(
                                  key: _toggleFieldKey,
                                  initialValue: false,
                                  validator: (value) {
                                    if (value == false) {
                                      return '請選擇付款方式';
                                    }
                                    return null;
                                  },
                                  builder: (FormFieldState<bool> field) {
                                    return InputDecorator(
                                      decoration: InputDecoration(
                                        isCollapsed: true,
                                        border: InputBorder.none,
                                        errorBorder: InputBorder.none,
                                        error: !validate
                                            ? Padding(
                                                padding:
                                                    const EdgeInsets.symmetric(
                                                        vertical: 10),
                                                child: Center(
                                                  child: Text(
                                                    field.errorText ?? '',
                                                    style: const TextStyle(
                                                      color: Colors.red,
                                                      fontWeight:
                                                          FontWeight.w500,
                                                      fontSize: 14,
                                                    ),
                                                  ),
                                                ),
                                              )
                                            : null,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceEvenly,
                                        children: [
                                          TextButton(
                                            onPressed: () {
                                              setState(() {
                                                validate = true;
                                                _wechatPay = false;
                                                _aliPay = true;
                                                field.didChange(true);
                                              });
                                            },
                                            style: TextButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                      vertical: 10),
                                              splashFactory:
                                                  NoSplash.splashFactory,
                                              foregroundColor: Colors.white,
                                            ),
                                            child: Container(
                                              height: 100,
                                              width: 115,
                                              padding: const EdgeInsets.all(5),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(5),
                                                border: Border.all(
                                                  color: !validate
                                                      ? Colors.red
                                                      : _aliPay
                                                          ? AppColor.primary
                                                          : AppColor.paragraph
                                                              .withOpacity(0.2),
                                                  width: 1,
                                                ),
                                              ),
                                              child: Image.asset(
                                                'assets/images/alipay.png',
                                                fit: BoxFit.contain,
                                              ),
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              setState(() {
                                                validate = true;
                                                _aliPay = false;
                                                _wechatPay = true;
                                                field.didChange(true);
                                              });
                                            },
                                            style: TextButton.styleFrom(
                                              padding:
                                                  const EdgeInsets.fromLTRB(
                                                      0, 15, 0, 10),
                                              splashFactory:
                                                  NoSplash.splashFactory,
                                              foregroundColor: Colors.white,
                                            ),
                                            child: Container(
                                              height: 100,
                                              width: 115,
                                              padding: const EdgeInsets.all(5),
                                              decoration: BoxDecoration(
                                                borderRadius:
                                                    BorderRadius.circular(5),
                                                border: Border.all(
                                                  color: !validate
                                                      ? Colors.red
                                                      : _wechatPay
                                                          ? AppColor.primary
                                                          : AppColor.paragraph
                                                              .withOpacity(0.2),
                                                  width: 1,
                                                ),
                                              ),
                                              child: Image.asset(
                                                'assets/images/wechatpay.jpg',
                                                fit: BoxFit.contain,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              )
                            ],
                          )),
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
                            await Order.doerFinishDeal(id: widget.order.id)
                                .then((value) {
                              Navigator.of(context).pop();
                              Navigator.of(context).pop();
                              Navigator.of(context).pop();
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
              builder: (context) => const AcceptedDealScreen(tabindex: 2),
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
                                    '交易編號: 3',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '創建時間: ${DateFormat('yyyy-MM-dd hh:mm:ss').format(widget.order.createTime)}',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '付款編號: 2',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '付款方式: 支付寶',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  Text(
                                    '付款時間: 2023-08-31 13:15:34',
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 8,
                                  ),
                                  const Text(
                                    '如完成任務請按<任務完成>键或聯絡發DEAL者確認完成!',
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
                                '發DEAL者',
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
