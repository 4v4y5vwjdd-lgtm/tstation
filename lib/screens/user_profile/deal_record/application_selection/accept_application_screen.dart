import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';

import 'package:info_popup/info_popup.dart';
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:photo_view/photo_view.dart';

import '../../../../config/definition.dart';
import '../../../../enums/page_component.dart';
import '../../../../enums/supported_locale.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/order.dart';
import '../../../../models/partner.dart';
import '../../../../models/payment_method.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/common.dart';
import '../../../../utils/dialog.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/payment/PaymentStrategy.dart';
import '../../../../utils/payment/deal_handler.dart';
import '../../../../utils/payment/payment_context.dart';
import '../../../../utils/payment/paypal_strategy.dart';
import '../../../../utils/payment/union_strategy.dart';
import '../../../../utils/payment_handler.dart';
import '../../../../widgets/layout_box.dart';
import '../../widgets/deal_record.dart';
import '../payment_process_detail_screen.dart';
import '../waiting_deal_screen.dart';

import 'application_selection_screen.dart';

/// Payment screen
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
  PaymentMethod? _selectedPaymentMethod;
  final GlobalKey<FormState> _formKey = GlobalKey();
  final GlobalKey<FormFieldState> _formFieldKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
  late final InfoPopupController _controller;
  List<PaymentMethod> methods = [];

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      methods.addAll(await PaymentMethod.fetch());
      if (mounted) context.loaderOverlay.hide();
      setState(() {});
    });
    super.initState();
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
        title: Image.asset(
          dotenv.env['APP_ICON']!,
          width: 35,
          height: 35,
          errorBuilder: (context, error, stackTrace) => Image.asset(
            'assets/images/icon_108x108.png',
            width: 35,
            height: 35,
          ),
        ),
        centerTitle: true,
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
                                          child: appImage(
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
                              backgroundImage: appNetworkImage(widget.partner.avatar),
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
                                    DateFormat('yyyy-MM-dd').format(DateTime.parse(widget.partner.registerDate)).toString(),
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
                  subtitleWidget: GestureDetector(
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => const PaymentProcessDetailScreen(),
                        ),
                      );
                    },
                    child: Container(
                      color: Colors.transparent,
                      padding: const EdgeInsets.fromLTRB(2, 2, 0, 2),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          Text(
                            '*${Global.settings['payment_page'][PageComponent.title]?.get(AppLocalization.currentLocale!) ?? ''}',
                            style: TextStyle(
                              color: AppColor.paragraph,
                              fontSize: 12,
                            ),
                          ),
                          Icon(
                            Symbols.chevron_right,
                            color: AppColor.paragraph,
                            size: 15,
                          ),
                        ],
                      ),
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 15, 8, 15),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              L10n.of(context)!.taskFee,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.title,
                              ),
                            ),
                            Text(
                             formatPrice(widget.order.price),
                              style: TextStyle(
                                fontSize: 16,
                                color: AppColor.paragraph,
                                fontWeight: FontWeight.bold,
                              ),
                              strutStyle: const StrutStyle(
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
         /*               const SizedBox(
                          height: 10,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              L10n.of(context)!.serviceFee,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.title,
                              ),
                            ),
                            Text(
                              '\$${(widget.order.price * int.parse(Global.settings['commission_percentage']) / 100).toStringAsFixed(2)}',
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
                        Divider(
                          color: AppColor.title,
                          height: 25,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              L10n.of(context)!.totalAmount,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.title,
                              ),
                            ),
                            Text(
                              '\$${widget.order.price.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.title,
                              ),
                              strutStyle: const StrutStyle(
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),*/
                        const SizedBox(
                          height: 20,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [Text(
                            L10n.of(context)!.selectPayment,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppColor.paragraph,
                            ),
                          ),],
                        ),
                        const SizedBox(
                          height: 10,
                        ),
                        Form(
                          key: _formKey,
                          child: FormField(
                            key: _formFieldKey,
                            autovalidateMode: AutovalidateMode.onUserInteraction,
                            validator: (value) {
                              if (value == null) {
                                return L10n.of(context)!.selectPaymentMethodException;
                              }
                              return null;
                            },
                            builder: (FormFieldState<int> field) => InputDecorator(
                              decoration: InputDecoration(
                                isCollapsed: true,
                                border: InputBorder.none,
                                errorBorder: InputBorder.none,
                                error: field.hasError
                                    ? Row(
                                        mainAxisAlignment: MainAxisAlignment.center,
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
                              child: Column(
                                spacing: 15,
                                children: [
                                  for (PaymentMethod method in methods)
                                    _buildPaymentMethodItem(
                                      title: method.name.get(AppLocalization.currentLocale ?? SupportedLocale.zhHk),
                                      iconPath: method.photoUrl ?? '',
                                      isSelected: field.value == method.id,
                                      isAvailable: true,
                                      onTap: () {
                                        setState(() {
                                          _selectedPaymentMethod = method;
                                          field.didChange(method.id);
                                        });
                                      },
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        // Form(
                        //   key: _formKey,
                        //   child: FormField(
                        //     key: _toggleFieldKey,
                        //     initialValue: false,
                        //     validator: (value) {
                        //       if (value == false) {
                        //         return L10n.of(context)!.selectPaymentMethodException;
                        //       }
                        //       return null;
                        //     },
                        //     builder: (FormFieldState<bool> field) {
                        //       return InputDecorator(
                        //         decoration: InputDecoration(
                        //           isCollapsed: true,
                        //           border: InputBorder.none,
                        //           errorBorder: InputBorder.none,
                        //           error: !validate
                        //               ? Row(
                        //                   children: [
                        //                     Text(
                        //                       field.errorText ?? '',
                        //                       style: const TextStyle(
                        //                         color: Colors.red,
                        //                         fontWeight: FontWeight.w500,
                        //                         fontSize: 14,
                        //                       ),
                        //                     ),
                        //                   ],
                        //                 )
                        //               : null,
                        //         ),
                        //         child: Row(
                        //           crossAxisAlignment: CrossAxisAlignment.start,
                        //           children: [
                        //             TextButton(
                        //               onPressed: () {
                        //                 setState(() {
                        //                   validate = true;
                        //                   _wechatPay = false;
                        //                   _aliPay = true;
                        //                   field.didChange(true);
                        //                 });
                        //               },
                        //               style: TextButton.styleFrom(
                        //                 tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        //                 padding: EdgeInsets.zero,
                        //                 splashFactory: NoSplash.splashFactory,
                        //                 foregroundColor: Colors.white,
                        //               ),
                        //               child: Container(
                        //                 height: 75,
                        //                 width: 120,
                        //                 padding: const EdgeInsets.all(5),
                        //                 decoration: BoxDecoration(
                        //                   borderRadius: BorderRadius.circular(5),
                        //                   border: Border.all(
                        //                     color: !validate
                        //                         ? Colors.red
                        //                         : _aliPay
                        //                             ? AppColor.primary
                        //                             : AppColor.paragraph.withOpacity(0.2),
                        //                     width: 1,
                        //                   ),
                        //                 ),
                        //                 child: Image.asset(
                        //                   'assets/images/alipay.png',
                        //                   fit: BoxFit.fitWidth,
                        //                 ),
                        //               ),
                        //             ),
                        //             const SizedBox(
                        //               width: 10,
                        //             ),
                        //             TextButton(
                        //               onPressed: () {
                        //                 setState(() {
                        //                   validate = true;
                        //                   _aliPay = false;
                        //                   _wechatPay = true;
                        //                   field.didChange(true);
                        //                 });
                        //               },
                        //               style: TextButton.styleFrom(
                        //                 padding: EdgeInsets.zero,
                        //                 tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        //                 splashFactory: NoSplash.splashFactory,
                        //                 foregroundColor: Colors.white,
                        //               ),
                        //               child: Container(
                        //                 height: 75,
                        //                 width: 120,
                        //                 padding: const EdgeInsets.all(5),
                        //                 decoration: BoxDecoration(
                        //                   borderRadius: BorderRadius.circular(5),
                        //                   border: Border.all(
                        //                     color: !validate
                        //                         ? Colors.red
                        //                         : _wechatPay
                        //                             ? AppColor.primary
                        //                             : AppColor.paragraph.withOpacity(0.2),
                        //                     width: 1,
                        //                   ),
                        //                 ),
                        //                 child: Image.asset(
                        //                   'assets/images/wechatpay.jpg',
                        //                   fit: BoxFit.contain,
                        //                 ),
                        //               ),
                        //             ),
                        //           ],
                        //         ),
                        //       );
                        //     },
                        //   ),
                        // )
                        // GestureDetector(
                        //   onTap: () {
                        //     Navigator.of(context).push(
                        //       MaterialPageRoute(
                        //         builder: (context) => PaymentMethodScreen(
                        //           initialValue: _selectedPaymentMethod?.id,
                        //           onSubmitted: (method) {
                        //             setState(() {
                        //               _selectedPaymentMethod = method;
                        //               _textEditingController.text = method.name.get(AppLocalization.currentLocale!);
                        //               (_formKey.currentState as FormState).validate();
                        //             });
                        //           },
                        //         ),
                        //       ),
                        //     );
                        //   },
                        //   child: Form(
                        //     key: _formKey,
                        //     child: TextFormField(
                        //       autovalidateMode: AutovalidateMode.always,
                        //       key: _formFieldKey,
                        //       validator: (value) {
                        //         if (value == null || value.isEmpty) {
                        //           return L10n.of(context)!.selectPaymentMethodException;
                        //         }
                        //         return null;
                        //       },
                        //       controller: _textEditingController,
                        //       decoration: InputDecoration(
                        //         contentPadding: const EdgeInsets.only(left: 10),
                        //         enabled: false,
                        //         border: OutlineInputBorder(
                        //           borderRadius: BorderRadius.circular(5),
                        //         ),
                        //         errorBorder: OutlineInputBorder(
                        //           borderRadius: BorderRadius.circular(5),
                        //           borderSide: BorderSide(
                        //             color: AppColor.error,
                        //           ),
                        //         ),
                        //         hintText: '${L10n.of(context)!.selectPaymentMethod}...',
                        //         hintStyle: TextStyle(
                        //           color: AppColor.paragraph,
                        //           fontSize: 14,
                        //         ),
                        //         prefixIcon: _selectedPaymentMethod != null
                        //             ? Padding(
                        //                 padding: const EdgeInsets.symmetric(horizontal: 10.0),
                        //                 child: appImage(
                        //                   _selectedPaymentMethod!.photoUrl ?? 'invalid url',
                        //                   width: 45,
                        //                   fit: BoxFit.contain,
                        //                 ),
                        //               )
                        //             : null,
                        //         suffixIcon: Icon(
                        //           Symbols.chevron_right,
                        //           color: AppColor.paragraph,
                        //           size: 20,
                        //         ),
                        //         errorStyle: TextStyle(
                        //           color: AppColor.error,
                        //         ),
                        //       ),
                        //       style: TextStyle(
                        //         color: AppColor.title,
                        //         fontSize: 14,
                        //       ),
                        //     ),
                        //   ),
                        // )
                      ],
                    ),
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8,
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
                        if (!((_formKey.currentState as FormState).validate())) {
                          return;
                        }
                        Order? newOrder = await Order.getDealById(context: context, ids: widget.order.id);
                        if(newOrder?.statusId == 14 && newOrder?.acceptStatusId == 21){
                          if(!context.mounted)return;
                          genericDialog(context: context, title: L10n.of(context)!.failedDeal2, msg: L10n.of(context)!.hadAccept);
                          return;
                        }
                        if(!context.mounted)return;
                        final Map<String, dynamic> registerData = {
                          'price': widget.order.price,
                          'doer_id': widget.partner.id,
                          'deal_id': widget.order.id,
                          'user_id': widget.order.owner!.id
                        };
                        // TODO 接受订单,要先付款
                        if(_selectedPaymentMethod!.id == 3){
                          // paypal
                          final payCxt = PaymentContext(strategy: PayPalStrategy(PaymentBusinessType.mission), handler: DealHandler(order: widget.order, partner: widget.partner, method: _selectedPaymentMethod!));
                          payCxt.pay(context, _selectedPaymentMethod!, registerData);
                          // PaymentHandler.handleDealOrder(context,
                          //     order: widget.order,
                          //     parent: widget.partner,
                          //     payment: _selectedPaymentMethod!,
                          //     onSuccess: ()async{
                          //   await Order.acceptDeal(
                          //     dealId: widget.order.id,
                          //     applicantId: widget.partner.id,
                          //     paymentMethod: _selectedPaymentMethod!.id,
                          //   ).then((success) async {
                          //     Order? newOrder = await Order.getDealById(context: context, ids: widget.order.id);
                          //     if (success) {
                          //       if (context.mounted) {
                          //         // Navigator.of(context).pop();
                          //         Navigator.of(context).pushReplacement(
                          //           MaterialPageRoute(
                          //             builder: (context) => WaitingDealScreen(
                          //               order: newOrder ?? widget.order,
                          //               partner: widget.partner,
                          //               isOwner: true,
                          //               payment: newOrder?.payment ?? widget.order.payment,
                          //             ),
                          //           ),
                          //         );
                          //       }
                          //     } else {
                          //       if (!context.mounted) return;
                          //       Navigator.of(context).pop();
                          //       Navigator.of(context).pushReplacement(
                          //         MaterialPageRoute(
                          //           builder: (context) => ApplicationSelectionScreen(order: newOrder ?? widget.order),
                          //         ),
                          //       );
                          //     }
                          //   });
                          // });
                        }else if(_selectedPaymentMethod!.id == 6){
                          PaymentHandler.handleDealOrder6(context, order: widget.order,
                              parent: widget.partner,
                              payment: _selectedPaymentMethod!,
                              onSuccess: ()async{
                                await Order.acceptDeal(
                                  dealId: widget.order.id,
                                  applicantId: widget.partner.id,
                                  paymentMethod: _selectedPaymentMethod!.id,
                                ).then((success) async {
                                  Order? newOrder = await Order.getDealById(context: context, ids: widget.order.id);
                                  if (success) {
                                    if (context.mounted) {
                                      // Navigator.of(context).pop();
                                      Navigator.of(context).pushReplacement(
                                        MaterialPageRoute(
                                          builder: (context) => WaitingDealScreen(
                                            order: newOrder ?? widget.order,
                                            partner: widget.partner,
                                            isOwner: true,
                                            payment: newOrder?.payment ?? widget.order.payment,
                                          ),
                                        ),
                                      );
                                    }
                                  } else {
                                    if (!context.mounted) return;
                                    Navigator.of(context).pop();
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(
                                        builder: (context) => ApplicationSelectionScreen(order: newOrder ?? widget.order),
                                      ),
                                    );
                                  }
                                });
                              });
                        }else if(_selectedPaymentMethod!.id == 1){
                          PaymentHandler.handleDealOrder1(context, order: widget.order,
                              parent: widget.partner,
                              payment: _selectedPaymentMethod!,
                              onSuccess: ()async{
                                await Order.acceptDeal(
                                  dealId: widget.order.id,
                                  applicantId: widget.partner.id,
                                  paymentMethod: _selectedPaymentMethod!.id,
                                ).then((success) async {
                                  Order? newOrder = await Order.getDealById(context: context, ids: widget.order.id);
                                  if (success) {
                                    if (context.mounted) {
                                      // Navigator.of(context).pop();
                                      Navigator.of(context).pushReplacement(
                                        MaterialPageRoute(
                                          builder: (context) => WaitingDealScreen(
                                            order: newOrder ?? widget.order,
                                            partner: widget.partner,
                                            isOwner: true,
                                            payment: newOrder?.payment ?? widget.order.payment,
                                          ),
                                        ),
                                      );
                                    }
                                  } else {
                                    if (!context.mounted) return;
                                    Navigator.of(context).pop();
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute(
                                        builder: (context) => ApplicationSelectionScreen(order: newOrder ?? widget.order),
                                      ),
                                    );
                                  }
                                });
                              });
                        }else if(_selectedPaymentMethod!.id == 9 || _selectedPaymentMethod!.id == 10){
                          // union
                          final payCxt = PaymentContext(strategy: UnionStrategy(PaymentBusinessType.mission), handler: DealHandler(order: widget.order, partner: widget.partner, method: _selectedPaymentMethod!));
                          payCxt.pay(context, _selectedPaymentMethod!, registerData);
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
              ],
            ),
          ),
        ),
      ),
    );
  }
  Widget _buildPaymentMethodItem({
    required String title,
    required String iconPath,
    bool isSelected = false,
    bool isAvailable = true,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: isAvailable ? const Color(0xFFF0F7FF) : const Color(0xFFF8F8F8),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF0070BA) : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 5)],
              ),
              child: Image.asset(
                'assets/$iconPath',
                width: 20,
                height: 20,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: isAvailable ? Colors.black87 : Colors.black26,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
