import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../../../config/definition.dart';
import '../../../enums/payment_method.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/payment.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/toast.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../widgets/deal_record.dart';

import 'partner_details_screen.dart';
import 'waiting_deal_screen.dart';

class AcceptApplicationScreen extends StatefulWidget {
  final Order order;
  final Partner partner;
  const AcceptApplicationScreen({
    super.key,
    required this.order,
    required this.partner,
  });

  @override
  State<AcceptApplicationScreen> createState() => _AcceptApplicationScreenState();
}

class _AcceptApplicationScreenState extends State<AcceptApplicationScreen> {
  bool _aliPay = false;
  bool _wechatPay = false;
  final GlobalKey<FormState> _formKey = GlobalKey();
  final GlobalKey<FormFieldState> _toggleFieldKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  bool validate = true;

  int paymentMethodId() {
    if (_aliPay) {
      return PaymentGateway.aliPay.id;
    } else if (_wechatPay) {
      return PaymentGateway.wechatPay.id;
    }
    return 0;
  }

  @override
  void dispose() {
    _scrollController.dispose();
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
        title: NetworkAssets.logoImagePath != null
            ? Image.network(
                NetworkAssets.logoImagePath!,
                width: 40,
                height: 40,
              )
            : Image.asset(
                'assets/images/icon_100.png',
                width: 40,
                height: 40,
              ),
        centerTitle: true,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Align(
        alignment: Alignment.bottomCenter,
        child: SizedBox(
          width: 300,
          child: Padding(
            padding: const EdgeInsets.only(bottom: 20.0),
            child: FloatingActionButton.extended(
              // Disable scaling animation
              heroTag: null,
              elevation: 0,
              highlightElevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
              backgroundColor: AppColor.primary.withOpacity(0.7),
              onPressed: () async {
                if (!_formKey.currentState!.validate()) {
                  setState(() {
                    validate = false;
                  });
                  // Wait for error msg display for scroll controller to calculate maxScrollExtent
                  await Future.delayed(
                    const Duration(milliseconds: 10),
                  );
                  _scrollController.animateTo(
                    _scrollController.position.maxScrollExtent,
                    curve: Curves.easeOut,
                    duration: const Duration(milliseconds: 300),
                  );
                  return;
                }
                await Order.acceptDeal(
                  context,
                  dealId: widget.order.id,
                  applicantId: widget.partner.id,
                  paymentMethod: paymentMethodId(),
                );
                if (context.mounted) {
                  Payment? payment = await Payment.fetchPaymentDetails(
                    context,
                    id: widget.order.id,
                  );
                  if (context.mounted) {
                    Order? newOrder = await Order.getDealById(context, ids: widget.order.id);
                    if (context.mounted) {
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (context) => WaitingDealScreen(
                            order: newOrder ?? widget.order,
                            partner: widget.partner,
                            isOwner: true,
                            payment: payment,
                            replyDetails: null,
                          ),
                        ),
                      );
                    }
                  }
                }
              },
              label: Text(
                L10n.of(context)!.proceed,
                style: const TextStyle(
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ),
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          controller: _scrollController,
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
                          enableApplicantCount: false,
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
                            padding: const EdgeInsets.all(10),
                            child: Text(
                              L10n.of(context)!.chosenDoer,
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
                      GestureDetector(
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => PartnerDetailsScreen(partner: widget.partner),
                            ),
                          );
                        },
                        child: Container(
                          color: Colors.transparent,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                              children: [
                                SizedBox(
                                  width: MediaQuery.of(context).size.width * 0.28,
                                  child: CircleAvatar(
                                    radius: 50.0,
                                    backgroundImage: NetworkImage(widget.partner.avatar),
                                  ),
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Text('${L10n.of(context)!.username}: '),
                                        Text(
                                          widget.partner.username,
                                          style: TextStyle(color: AppColor.primary),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Text('${L10n.of(context)!.userTitle2}: '),
                                        Text(
                                          widget.partner.title.name.get(AppLocalization.currentLocale!),
                                          style: TextStyle(color: AppColor.primary),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(
                                      height: 10,
                                    ),
                                    Text(
                                      L10n.of(context)!.finishForYou,
                                      style: TextStyle(color: AppColor.primary),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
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
                            padding: const EdgeInsets.all(10),
                            child: Text(
                              L10n.of(context)!.selectPaymentMethod,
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
                        padding: const EdgeInsets.only(top: 15.0),
                        child: Text(
                          'HKD\$${widget.order.finalPrice.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 23,
                            letterSpacing: 0.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Form(
                        key: _formKey,
                        child: FormField(
                          key: _toggleFieldKey,
                          initialValue: false,
                          validator: (value) {
                            if (value == false) {
                              return L10n.of(context)!.selectPaymentMethodException;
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
                                        padding: const EdgeInsets.symmetric(vertical: 10),
                                        child: Center(
                                          child: Text(
                                            field.errorText ?? '',
                                            style: const TextStyle(
                                              color: Colors.red,
                                              fontWeight: FontWeight.w500,
                                              fontSize: 14,
                                            ),
                                          ),
                                        ),
                                      )
                                    : null,
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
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
                                      padding: const EdgeInsets.symmetric(vertical: 10),
                                      splashFactory: NoSplash.splashFactory,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: Container(
                                      height: 100,
                                      width: 115,
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        border: Border.all(
                                          color: !validate
                                              ? Colors.red
                                              : _aliPay
                                                  ? AppColor.primary
                                                  : AppColor.paragraph.withOpacity(0.2),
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
                                      padding: const EdgeInsets.fromLTRB(0, 15, 0, 10),
                                      splashFactory: NoSplash.splashFactory,
                                      foregroundColor: Colors.white,
                                    ),
                                    child: Container(
                                      height: 100,
                                      width: 115,
                                      padding: const EdgeInsets.all(5),
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(5),
                                        border: Border.all(
                                          color: !validate
                                              ? Colors.red
                                              : _wechatPay
                                                  ? AppColor.primary
                                                  : AppColor.paragraph.withOpacity(0.2),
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
                  ),
                ),
                const SizedBox(
                  height: 70,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
