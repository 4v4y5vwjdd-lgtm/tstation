import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import 'package:info_popup/info_popup.dart';
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';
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
import '../../../../utils/misc.dart';
import '../../../../widgets/layout_box.dart';


/// Payment screen
class PaymentMethodScreen extends StatefulWidget {
  const PaymentMethodScreen({
    super.key,
  });

  @override
  State<PaymentMethodScreen> createState() => _PaymentMethodScreen();
}

class _PaymentMethodScreen extends State<PaymentMethodScreen> {
  PaymentMethod? _selectedPaymentMethod;
  final GlobalKey<FormState> _formKey = GlobalKey();
  final GlobalKey<FormFieldState> _formFieldKey = GlobalKey();
  final ScrollController _scrollController = ScrollController();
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
        title: Image.network(
          dotenv.env['APP_ICON']!,
          width: 35,
          height: 35,
          errorBuilder: (context, error, stackTrace) => Image.asset(
            'assets/images/icon_100.png',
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
                  title: L10n.of(context)!.paymentDetails2,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 15, 8, 15),
                    child: Column(
                      children: [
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
                                          dotenv.env['IMG_HOST']!+(method.photoUrl ?? 'invalid url'),
                                          fit: BoxFit.fitWidth,
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                        ),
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
                        const _channel = MethodChannel('UnipayChannel');

                        String data = '{"msgType": "trade.appPreOrder",'
                            '"package": "Sign=ALI",'
                            '"sign": "YaVXheYVYQEiOURrIxNblNYcVtDTfbxUyYECBVlwSlTCxSexWIxmdkNXycMMYAqM",'
                            '"prepayid": "ori=3BP820241123192318",'
                            '"noncestr": "vOheWmDbmLIDEKTpAVSVqIEXlfNbwFHc",'
                            '"timestamp": "20241123192320"}';

                        await _channel.invokeMethod("payAliPayMiniPro", {"data": data});
                        /*await Order.acceptDeal(
                          paymentMethod: _selectedPaymentMethod!.id,
                        ).then((success) async {

                        });*/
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
}
