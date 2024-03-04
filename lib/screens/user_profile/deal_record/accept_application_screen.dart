import 'package:flutter/material.dart';
import 'package:info_popup/info_popup.dart';
import 'package:intl/intl.dart';
import 'package:photo_view/photo_view.dart';

import '../../../config/definition.dart';
import '../../../enums/payment_method.dart';
import '../../../enums/supported_locale.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/payment.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/misc.dart';
import '../../../widgets/layout_box.dart';
import '../widgets/deal_record.dart';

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
  late final InfoPopupController _controller;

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
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Global.logoImagePath != null
            ? Image.network(
                Global.logoImagePath!,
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
              backgroundColor: AppColor.primary,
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
                  dealId: widget.order.id,
                  applicantId: widget.partner.id,
                  paymentMethod: paymentMethodId(),
                );
                if (context.mounted) {
                  Payment? payment = await Payment.fetchPaymentDetails(
                    id: widget.order.id,
                  );
                  if (context.mounted) {
                    Order? newOrder = await Order.getDealById(context: context, ids: widget.order.id);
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
                L10n.of(context)!.confirmPayment,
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
                LayoutBox(
                  title: L10n.of(context)!.dealDetail,
                  child: DealRecord(
                    order: widget.order,
                    disableDate: true,
                    enableApplicantCount: false,
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                LayoutBox(
                  title: L10n.of(context)!.chosenDoer,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12.0),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.28,
                          child: GestureDetector(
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
                                            widget.partner.avatar,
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
                            child: CircleAvatar(
                              radius: 42.0,
                              backgroundImage: NetworkImage(widget.partner.avatar),
                              backgroundColor: Colors.transparent,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.only(left: 20),
                          width: MediaQuery.of(context).size.width * 0.64,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Text(
                                    widget.partner.username,
                                    style: TextStyle(
                                      height: 1.3,
                                      fontSize: 18,
                                      color: AppColor.primary,
                                    ),
                                  ),
                                  if (widget.partner.showTitle)
                                    widget.partner.title.id == 1
                                        ? const Icon(
                                            Icons.male,
                                            color: Color(0xff00affa),
                                            size: 20,
                                          )
                                        : Icon(
                                            Icons.female,
                                            color: Colors.pinkAccent.shade400,
                                            size: 20,
                                          ),
                                ],
                              ),
                              if (widget.partner.showAge && widget.partner.dob != null)
                                Row(
                                  children: [
                                    Text(
                                      L10n.of(context)!.ageTitle,
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 11,
                                      ),
                                      strutStyle: AppLocalization.currentLocale == SupportedLocale.en
                                          ? const StrutStyle(
                                              height: 1.4,
                                            )
                                          : null,
                                    ),
                                    const SizedBox(
                                      width: 3,
                                    ),
                                    Text(
                                      '${calculateAge(DateTime.parse(widget.partner.dob!))}${L10n.of(context)!.age}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                      ),
                                      strutStyle: const StrutStyle(
                                        height: 1.4,
                                      ),
                                    ),
                                  ],
                                ),
                              Row(
                                children: [
                                  Text(
                                    L10n.of(context)!.register,
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 11,
                                    ),
                                    strutStyle: AppLocalization.currentLocale == SupportedLocale.en
                                        ? const StrutStyle(
                                            height: 1.4,
                                          )
                                        : null,
                                  ),
                                  const SizedBox(
                                    width: 3,
                                  ),
                                  Text(
                                    DateFormat('yyyy-MM-dd')
                                        .format(DateTime.parse(widget.partner.registerDate))
                                        .toString(),
                                    style: const TextStyle(
                                      fontSize: 14,
                                    ),
                                    strutStyle: const StrutStyle(
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                              widget.partner.description == null || (widget.partner.description?.isEmpty ?? true)
                                  ? Container()
                                  : InfoPopupWidget(
                                      onControllerCreated: (controller) {
                                        setState(() {
                                          _controller = controller;
                                        });
                                      },
                                      contentOffset: Offset(
                                        -MediaQuery.of(context).size.width * 0.1,
                                        3,
                                      ),
                                      indicatorOffset: Offset(
                                        -MediaQuery.of(context).size.width * 0.165,
                                        3,
                                      ),
                                      dismissTriggerBehavior: PopupDismissTriggerBehavior.manuel,
                                      customContent: () => Container(
                                        width: MediaQuery.of(context).size.width * 0.9,
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: Colors.grey,
                                          ),
                                        ),
                                        padding: const EdgeInsets.all(8),
                                        child: Text(
                                          widget.partner.description!,
                                          style: const TextStyle(
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                      arrowTheme: InfoPopupArrowTheme(
                                        color: AppColor.primary,
                                      ),
                                      child: GestureDetector(
                                        onTap: () {
                                          _controller.isShowing ? _controller.dismissInfoPopup() : _controller.show();
                                        },
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: Text(
                                                widget.partner.description!,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.fade,
                                                softWrap: false,
                                              ),
                                            ),
                                            Icon(
                                              Icons.arrow_drop_down,
                                              color: AppColor.primary,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                LayoutBox(
                  title: L10n.of(context)!.paymentDetails2,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 5, 8, 15),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Text(
                              '${L10n.of(context)!.taskFee}: ',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.title,
                              ),
                            ),
                            Text(
                              '\$${(widget.order.price).toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.paragraph,
                              ),
                              strutStyle: const StrutStyle(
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
                              '平台費: ',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.title,
                              ),
                            ),
                            Text(
                              '\$${(widget.order.finalPrice - widget.order.price).toStringAsFixed(2)} (${Global.commissionPercentage}%)',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.paragraph,
                              ),
                              strutStyle: const StrutStyle(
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
                              '總共金額: ',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.title,
                              ),
                            ),
                            Text(
                              '\$${widget.order.finalPrice.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.paragraph,
                              ),
                              strutStyle: const StrutStyle(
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
                              '${L10n.of(context)!.selectPaymentMethod}: ',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.title,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 5,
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
                                      ? Row(
                                          children: [
                                            Text(
                                              field.errorText ?? '',
                                              style: const TextStyle(
                                                color: Colors.red,
                                                fontWeight: FontWeight.w500,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        )
                                      : null,
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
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
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        padding: EdgeInsets.zero,
                                        splashFactory: NoSplash.splashFactory,
                                        foregroundColor: Colors.white,
                                      ),
                                      child: Container(
                                        height: 75,
                                        width: 120,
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
                                          fit: BoxFit.fitWidth,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 10,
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
                                        padding: EdgeInsets.zero,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        splashFactory: NoSplash.splashFactory,
                                        foregroundColor: Colors.white,
                                      ),
                                      child: Container(
                                        height: 75,
                                        width: 120,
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
