import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:info_popup/info_popup.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../../config/definition.dart';
import '../../../../enums/applicant_type.dart';
import '../../../../enums/mystery_order_status.dart';
import '../../../../enums/page_component.dart';
import '../../../../enums/service_type.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/mystery_order.dart';
import '../../../../models/partner.dart';
import '../../../../models/payment_method.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/dialog.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/package.dart';
import '../../../../utils/payment_handler.dart';
import '../../../../widgets/layout_box.dart';
import '../../../order/apis/mystery_order_api.dart';
import '../do_mystery_screen.dart';
import '../payment_process_detail_screen.dart';

/// 盲盒结算页面
class MysteryAcceptScreen extends StatefulWidget {
  final MysteryOrder order;
  final Partner partner;
  const MysteryAcceptScreen({
    super.key,
    required this.order,
    required this.partner,
  });

  @override
  State<MysteryAcceptScreen> createState() => _MysteryAcceptScreenState();
}

class _MysteryAcceptScreenState extends State<MysteryAcceptScreen> {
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
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        )
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 1. 顶部：盲盒标题 + 状态标签
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColor.primary.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text("盲盒", style: TextStyle(fontSize: 10, color: AppColor.primary)),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                widget.order.mysteryTitle??'', // 盲盒标题
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                              ),
                            ),
                            // 状态文字 (可选)
                            Text(
                              _getStatusText(widget.order.orderStatus!),
                              style: TextStyle(fontSize: 12, color: _getStatusColor(widget.order.orderStatus!)),
                            ),
                          ],
                        ),
                        const Padding(padding: EdgeInsets.symmetric(vertical: 10), child: Divider(height: 1)),

                        // 2. 中间：申请人信息 + 服务详情
                        _buildApplicantCard(context, widget.order),
                      ],
                    ),
                  ),
                ),
                const SizedBox(
                  height: 10,
                ),
                // LayoutBox(
                //   title: L10n.of(context)!.chosenDoer,
                //   child: Padding(
                //     padding: const EdgeInsets.symmetric(vertical: 12.0),
                //     child: Row(
                //       mainAxisAlignment: MainAxisAlignment.center,
                //       children: [
                //         SizedBox(
                //           width: MediaQuery.of(context).size.width * 0.28,
                //           child: GestureDetector(
                //             onTap: () {
                //               Navigator.of(context).push(
                //                 PageRouteBuilder(
                //                   opaque: false,
                //                   barrierColor: Colors.black.withOpacity(0.7),
                //                   pageBuilder: (context, animation, secondaryAnimation) => Stack(
                //                     children: [
                //                       PhotoView.customChild(
                //                         backgroundDecoration: const BoxDecoration(color: Colors.transparent),
                //                         minScale: 0.7,
                //                         maxScale: 3.5,
                //                         child: Center(
                //                           child: Image.network(
                //                             widget.partner.avatar,
                //                           ),
                //                         ),
                //                       ),
                //                       Positioned(
                //                         top: 20,
                //                         right: 10,
                //                         child: TextButton(
                //                           onPressed: () {
                //                             Navigator.of(context).pop();
                //                           },
                //                           style: TextButton.styleFrom(
                //                             tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                //                             minimumSize: const Size(0, 0),
                //                           ),
                //                           child: const Icon(
                //                             Icons.close,
                //                             color: Colors.white,
                //                           ),
                //                         ),
                //                       )
                //                     ],
                //                   ),
                //                 ),
                //               );
                //             },
                //             child: CircleAvatar(
                //               radius: 42.0,
                //               backgroundImage: NetworkImage(widget.partner.avatar),
                //               backgroundColor: Colors.transparent,
                //             ),
                //           ),
                //         ),
                //         // Container(
                //         //   padding: const EdgeInsets.only(left: 20),
                //         //   width: MediaQuery.of(context).size.width * 0.64,
                //         //   child: Column(
                //         //     crossAxisAlignment: CrossAxisAlignment.start,
                //         //     children: [
                //         //       Row(
                //         //         children: [
                //         //           Text(
                //         //             widget.partner.username,
                //         //             style: TextStyle(
                //         //               height: 1.3,
                //         //               fontSize: 18,
                //         //               color: AppColor.primary,
                //         //             ),
                //         //           ),
                //         //           if (widget.partner.showTitle)
                //         //             widget.partner.title.id == 1
                //         //                 ? const Icon(
                //         //               Icons.male,
                //         //               color: Color(0xff00affa),
                //         //               size: 20,
                //         //             )
                //         //                 : Icon(
                //         //               Icons.female,
                //         //               color: Colors.pinkAccent.shade400,
                //         //               size: 20,
                //         //             ),
                //         //         ],
                //         //       ),
                //         //       if (widget.partner.showAge && widget.partner.dob != null)
                //         //         Row(
                //         //           children: [
                //         //             Text(
                //         //               L10n.of(context)!.ageTitle,
                //         //               style: TextStyle(
                //         //                 color: AppColor.paragraph,
                //         //                 fontSize: 11,
                //         //               ),
                //         //               strutStyle: AppLocalization.currentLocale == SupportedLocale.en
                //         //                   ? const StrutStyle(
                //         //                 height: 1.4,
                //         //               )
                //         //                   : null,
                //         //             ),
                //         //             const SizedBox(
                //         //               width: 3,
                //         //             ),
                //         //             Text(
                //         //               '${calculateAge(DateTime.parse(widget.partner.dob!))}${L10n.of(context)!.age}',
                //         //               style: const TextStyle(
                //         //                 fontSize: 14,
                //         //               ),
                //         //               strutStyle: const StrutStyle(
                //         //                 height: 1.4,
                //         //               ),
                //         //             ),
                //         //           ],
                //         //         ),
                //         //       Row(
                //         //         children: [
                //         //           Text(
                //         //             L10n.of(context)!.register,
                //         //             style: TextStyle(
                //         //               color: AppColor.paragraph,
                //         //               fontSize: 11,
                //         //             ),
                //         //             strutStyle: AppLocalization.currentLocale == SupportedLocale.en
                //         //                 ? const StrutStyle(
                //         //               height: 1.4,
                //         //             )
                //         //                 : null,
                //         //           ),
                //         //           const SizedBox(
                //         //             width: 3,
                //         //           ),
                //         //           Text(
                //         //             DateFormat('yyyy-MM-dd').format(DateTime.parse(widget.partner.registerDate)).toString(),
                //         //             style: const TextStyle(
                //         //               fontSize: 14,
                //         //             ),
                //         //             strutStyle: const StrutStyle(
                //         //               height: 1.4,
                //         //             ),
                //         //           ),
                //         //         ],
                //         //       ),
                //         //       widget.partner.description == null || (widget.partner.description?.isEmpty ?? true)
                //         //           ? Container()
                //         //           : InfoPopupWidget(
                //         //         onControllerCreated: (controller) {
                //         //           setState(() {
                //         //             _controller = controller;
                //         //           });
                //         //         },
                //         //         contentOffset: Offset(
                //         //           -MediaQuery.of(context).size.width * 0.1,
                //         //           3,
                //         //         ),
                //         //         indicatorOffset: Offset(
                //         //           -MediaQuery.of(context).size.width * 0.165,
                //         //           3,
                //         //         ),
                //         //         dismissTriggerBehavior: PopupDismissTriggerBehavior.manuel,
                //         //         customContent: () => Container(
                //         //           width: MediaQuery.of(context).size.width * 0.9,
                //         //           decoration: BoxDecoration(
                //         //             color: Colors.white,
                //         //             borderRadius: BorderRadius.circular(8),
                //         //             border: Border.all(
                //         //               color: Colors.grey,
                //         //             ),
                //         //           ),
                //         //           padding: const EdgeInsets.all(8),
                //         //           child: Text(
                //         //             widget.partner.description!,
                //         //             style: const TextStyle(
                //         //               fontSize: 14,
                //         //             ),
                //         //           ),
                //         //         ),
                //         //         arrowTheme: InfoPopupArrowTheme(
                //         //           color: AppColor.primary,
                //         //         ),
                //         //         child: GestureDetector(
                //         //           onTap: () {
                //         //             _controller.isShowing ? _controller.dismissInfoPopup() : _controller.show();
                //         //           },
                //         //           child: Row(
                //         //             children: [
                //         //               Expanded(
                //         //                 child: Text(
                //         //                   widget.partner.description!,
                //         //                   style: const TextStyle(
                //         //                     fontSize: 14,
                //         //                   ),
                //         //                   maxLines: 1,
                //         //                   overflow: TextOverflow.fade,
                //         //                   softWrap: false,
                //         //                 ),
                //         //               ),
                //         //               Icon(
                //         //                 Icons.arrow_drop_down,
                //         //                 color: AppColor.primary,
                //         //               ),
                //         //             ],
                //         //           ),
                //         //         ),
                //         //       ),
                //         //     ],
                //         //   ),
                //         // ),
                //       ],
                //     ),
                //   ),
                // ),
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
                              priceFormat(price: widget.order.price * 0.1, locale: AppLocalization.currentLocale!, context: context),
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
                              '\$${(widget.order.price * 1.1).toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.title,
                              ),
                              strutStyle: const StrutStyle(
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(
                          height: 20,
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
                              child: Wrap(
                                alignment: WrapAlignment.center,
                                spacing: 15,
                                runSpacing: 10,
                                children: [
                                  for (PaymentMethod method in methods)
                                    TextButton(
                                      onPressed: () {
                                        setState(() {
                                          _selectedPaymentMethod = method;
                                          field.didChange(method.id);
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
                                            color: field.hasError
                                                ? Colors.red
                                                : field.value == method.id
                                                ? AppColor.primary
                                                : AppColor.paragraph.withOpacity(0.2),
                                            width: 1,
                                          ),
                                        ),
                                        child: Image.network(
                                          /*dotenv.env['IMG_HOST']!+(method.photoUrl ?? 'invalid url')*/'',
                                          fit: BoxFit.fitWidth,
                                          errorBuilder: (context, error, stackTrace) {
                                            return Image.asset(
                                              'assets/images/alipay.png',
                                              fit: BoxFit.fitWidth,
                                            );
                                          },
                                        ),
                                      ),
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
                        //                 child: Image.network(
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

                        // TODO: 确认付款
                        try{
                          showPaymentVerifyDialog(
                              context: context,
                              title: L10n.of(context)!.completeMystery,
                              onVerified: (password) async {
                                PaymentHandler.handleMysteryOrder(context,
                                    order: widget.order, onSuccess: () async {
                                  await MysteryOrderApi.settled(
                                          orderId: widget.order.id)
                                      .then((order) {
                                    if (context.mounted) {
                                      Navigator.of(context).pushReplacement(
                                          MaterialPageRoute(
                                              builder: (context) =>
                                                  DoMysteryScreen(
                                                    tabIndex: 3,
                                                  )));
                                    }
                                  });
                                });
                              });
                        }finally{
                          if(context.mounted)context.loaderOverlay.hide();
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
  Widget _buildApplicantCard(BuildContext context, MysteryOrder item) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. 头部：头像、姓名、时间
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: NetworkImage(item.owner!.avatar),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.owner!.username,
                      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '申请于 ${timeAgoDisplay(item.updatedAt!)}',
                      style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                    ),
                  ],
                ),
              ),
              // 类型标签
              _buildTag(ApplicantType.fromId(item.applicantType).getLocalizedLabel(context), Colors.blue.shade50, Colors.blue),
            ],
          ),

          const Divider(height: 24),

          // 2. 详细信息 Grid
          Row(
            children: [
              Expanded(child: _buildInfoItem("服务人数", "${item.applicantCount}人")),
              Expanded(child: _buildInfoItem("服务时长", item.applicantTime.toString())),
              Expanded(child: _buildInfoItem("服务形式", ServiceType.fromId(item.serviceType).getLocalizedLabel(context))),
            ],
          ),

          const SizedBox(height: 12),

          // 3. 特殊要求 (如果有)
          if (item.applicantRequire != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: Colors.orange.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange.shade100)
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("特殊要求:", style: TextStyle(fontSize: 11, color: Colors.orange, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    item.applicantRequire!,
                    style: TextStyle(fontSize: 12, color: Colors.grey[800]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],
          if (item.disputeContent != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                  color: AppColor.paragraph,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColor.paragraph)
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("争议:", style: TextStyle(fontSize: 11, color:Colors.red, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Text(
                    item.disputeContent!,
                    style: TextStyle(fontSize: 12, color: Colors.red),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // 4. 底部：金额与操作按钮
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 金额
              RichText(
                text: TextSpan(
                  children: [
                    const TextSpan(text: "申请报价: ", style: TextStyle(color: Colors.grey, fontSize: 12)),
                    TextSpan(
                        text: priceFormat(
                            price: widget.order.price,
                            locale: AppLocalization.currentLocale!,
                            context: context),
                        style: const TextStyle(color: Colors.red, fontSize: 18, fontWeight: FontWeight.bold)
                    ),
                  ],
                ),
              ),
            ],
          )
        ],
      ),
    );
  }

  // 辅助小组件
  Widget _buildTag(String text, Color bg, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(text, style: TextStyle(color: color, fontSize: 10)),
    );
  }

  Widget _buildInfoItem(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(value, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
      ],
    );
  }

  String _getStatusText(int status) {
    return MysteryOrderStatus.fromId(status).label;
  }

  Color _getStatusColor(int status) {
    if (MysteryOrderStatus.fromId(status) == MysteryOrderStatus.cancel) {
      return Colors.red;
    } else {
      return Colors.black;
    }
  }
}
