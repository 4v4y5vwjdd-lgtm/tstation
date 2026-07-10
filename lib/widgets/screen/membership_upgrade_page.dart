import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../models/payment_method.dart';
import '../../models/plan.dart';
import '../../models/user.dart';
import '../../services/api.dart';
import '../../services/unipay_api.dart';
import '../../styles/color.dart';
import '../../styles/input_decorations.dart';
import '../../utils/dialog.dart';
import '../../utils/misc.dart';
import '../../utils/payment/PaymentStrategy.dart';
import '../../utils/payment/alipay_hk_strategy.dart';
import '../../utils/payment/balance_strategy.dart';
import '../../utils/payment/credit_card_strategy.dart';
import '../../utils/payment/payment_context.dart';
import '../../utils/payment/paypal_strategy.dart';
import '../../utils/payment/union_strategy.dart';
import '../../utils/payment/member_upgrade_handler.dart';
import '../../utils/payment/payment_handler.dart';
import '../../utils/payment/user_register_handler.dart';
import '../../utils/payment/wechat_app_strategy.dart';
import '../../utils/payment/wechat_fpay_strategy.dart';
import '../../utils/payment_manager.dart';
import '../../utils/toast.dart';
import '../navigation.dart';
import 'payment_me_screen.dart';

final _upgradeLogger = GetIt.instance.get<Logger>();

class MembershipUpgradePage extends StatefulWidget {
  final PhoneNumber phone;
  final String? referralCode;
  final String? referralNumber;

  const MembershipUpgradePage({
    super.key,
    required this.phone,
    this.referralCode,
    this.referralNumber,
  });

  @override
  State<MembershipUpgradePage> createState() => _MembershipUpgradePageState();
}

class _MembershipUpgradePageState extends State<MembershipUpgradePage> {
  late Plan _selectPlan;

  bool _isLoaded = false;

  List<PaymentMethod> _paymentMethods = [];
  PaymentMethod? _selectedPayment;

  final TextEditingController _referrerController = TextEditingController();
  PhoneNumber _phoneNumber = PhoneNumber(
    countryISOCode: AppLocalization.defaultCountry.code,
    countryCode: '+${AppLocalization.defaultCountry.dialCode}',
    number: '',
  );
  Map<String, dynamic>? errorMsg = {};

  @override
  void initState() {
    super.initState();
    _initData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: const BackButton(color: Colors.black),
        title: Text(dotenv.env['APP_NAME']!),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      const SizedBox(height: 20),
                      Text(
                        L10n.of(context)!.memberUpgradePageTitle,
                        style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      const SizedBox(height: 40),
                      if (!hasReferral) ...[
                        Text(
                          L10n.of(context)!.introducerPhone,
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.black87,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 10),
                        IntlPhoneField(
                          dropdownIcon: Icon(
                            Icons.arrow_drop_down,
                            color: AppColor.primary,
                          ),
                          autofocus: false,
                          controller: _referrerController,
                          invalidNumberMessage:
                          L10n.of(context)!.invalidPhoneNumber,
                          initialCountryCode:
                          AppLocalization.defaultCountry.code,
                          countries: AppLocalization.supportedCountries,
                          pickerDialogStyle: PickerDialogStyle(
                            searchFieldInputDecoration: InputDecoration(
                              hintText: L10n.of(context)!.searchCountry,
                            ),
                          ),
                          languageCode: AppLocalization.currentLanguageCode,
                          decoration: UlDealInputDecoration(
                            counterText: '',
                            label: Text(L10n.of(context)!.phoneNumber),
                            errorText: errorMsg?['phone'],
                            contentPadding:
                            const EdgeInsets.only(bottom: 16.0),
                          ),
                          onChanged: (phone) {
                            setState(() {
                              _phoneNumber = phone;
                              errorMsg?['phone'] = null;
                            });
                          },
                          onCountryChanged: (country) {
                            _phoneNumber = PhoneNumber(
                              countryISOCode: country.code,
                              countryCode: country.dialCode,
                              number: _phoneNumber.number,
                            );
                          },
                        ),
                        const SizedBox(height: 24),
                      ],
                      if (!_isLoaded)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 32),
                          child: Center(child: CircularProgressIndicator()),
                        )
                      else ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                _selectPlan.type.get(
                                  AppLocalization.getCurrentLocale(context),
                                ),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Text(
                              formatPrice(_selectPlan.price),
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 25),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            L10n.of(context)!.selectPayment,
                            style: const TextStyle(
                              fontSize: 16,
                              color: Colors.black54,
                            ),
                          ),
                        ),
                        const SizedBox(height: 15),
                        if (_paymentMethods.isEmpty)
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 24),
                            child: Center(
                              child: Text(
                                L10n.of(context)!.loadPaymentError,
                              ),
                            ),
                          )
                        else
                          ..._paymentMethods.map(
                                (method) => Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: _buildInlinePaymentItem(method),
                            ),
                          ),
                      ],
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 55,
                child: ElevatedButton(
                  onPressed: (!_isLoaded ||
                      _selectedPayment == null ||
                      _paymentMethods.isEmpty)
                      ? null
                      : onConfirmPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.black,
                    disabledBackgroundColor: Colors.grey.shade400,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    L10n.of(context)!.confirmPayment,
                    style: const TextStyle(color: Colors.white, fontSize: 18),
                  ),
                ),
              ),
              const SizedBox(height: 50),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInlinePaymentItem(PaymentMethod method) {
    final title = method.name.get(AppLocalization.currentLocale!);
    final iconPath = method.photoUrl ?? '';
    final isSelected = _selectedPayment?.id == method.id;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPayment = method;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF0F7FF),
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
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.05),
                    blurRadius: 5,
                  ),
                ],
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
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _dispatchUpgradePayment(PaymentMethod payment) async {
    final reg = buildUpgradePayload();
    final biz = _paymentBiz;
    final handler = _paymentHandler;
    if (payment.id == 3) {
      if (context.mounted) {
        await PaymentContext(
          strategy: PayPalStrategy(biz),
          handler: handler,
        ).pay(context, payment, reg);
      }
    } else if (payment.id == 1) {
      final registerData = buildUpgradePayload();
      final payCtx = PaymentContext(
        strategy: BalanceStrategy(biz),
        handler: handler,
      );
      await payCtx.pay(context, payment, registerData);

    } else if (payment.id == 6) {
      if (context.mounted) {
        await _handlePayMe(context, payment);
      }
    } else if (payment.id == 7) {
      if (context.mounted) {
        await _handleFPayAlipay(context, payment);
      }
    } else if (payment.id == 8) {
      if (context.mounted) {
        await _handleFPayCNP(context, payment);
      }
    } else if ([10, 11, 17, 18].contains(payment.id)) {
      if (context.mounted) {
        await _handleUnionPay(context, payment);
      }
    } else if (payment.id == 9) {
      if (context.mounted) {
        await _handleFpayWeChat(context, payment);
      }
    }else if(payment.id == 16){
      if (context.mounted) {
        await _handleUnionWeChat(context, payment);
      }
    }
  }

  Future<void> _initData() async {
    try {
      final plansFuture = Plan.fetchActivePlan();
      final methodsFuture = PaymentMethod.fetch();
      List<Plan> data = await plansFuture;
      final methods = await methodsFuture;

      final vip = data.where((p) => p.id == 2).toList();
      data = vip.isNotEmpty ? vip : data.where((p) => p.price > 0).toList();

      if (!mounted) return;
      setState(() {
        _paymentMethods = methods;
        _selectedPayment = methods.isNotEmpty ? methods.first : null;
        _isLoaded = true;
        _selectPlan =
            data.firstWhere((item) => item.isDefault, orElse: () => data.first);
      });
    } catch (e) {
      _upgradeLogger.e(e.toString(), error: e);
    }
  }

  Map<String, dynamic> buildUpgradePayload() {
    String countryCode = _phoneNumber.countryCode;
    String number = _phoneNumber.number;
    final payload = <String, dynamic>{
      'phone': widget.phone.number,
      'countryCode': widget.phone.countryCode,
      'type': _selectPlan.type.get(AppLocalization.currentLocale!),
      'price': _selectPlan.price,
      'referral_country': hasReferral ? widget.referralCode : countryCode,
      'referral_number': hasReferral ? widget.referralNumber : number,
      'member_type': _selectPlan.id,
    };
    if (_useAuthenticatedUpgrade) {
      payload['upgrade'] = true;
    }
    return payload;
  }

  bool get _useAuthenticatedUpgrade =>
      GetIt.instance.get<User>().isLoggedIn;

  PaymentBusinessType get _paymentBiz => _useAuthenticatedUpgrade
      ? PaymentBusinessType.membershipUpgrade
      : PaymentBusinessType.register;

  PaymentHandler get _paymentHandler => _useAuthenticatedUpgrade
      ? MemberUpgradeHandler()
      : UserRegisterHandler(isRegister: false);

  Future<void> onConfirmPayment() async {
    final payment = _selectedPayment;
    if (payment == null || !_isLoaded) return;

    Future<void> proceed() =>
        _dispatchUpgradePayment(payment);

    if (_phoneNumber.number.isNotEmpty) {
      final res = await Api().post(path: 'api/user/valid/refer', payload: {
        'isd_code': _phoneNumber.countryCode,
        'phone': _phoneNumber.number
      });
      if (!mounted) return;
      if (res?.success ?? false) {
        if (res!.data!['valid']) {
          await proceed();
        } else {
          twoBtnDialog(
            context: context,
            title: L10n.of(context)!.invalidRefer,
            msg: L10n.of(context)!.invalidReferTip,
            onSubmit: () async {
              Navigator.of(context).pop();
              _phoneNumber.number = '';
              setState(() {
                _referrerController.text = '';
              });
              await proceed();
            },
          );
        }
      } else {
        _upgradeLogger.e(res?.message);
        AppToast.alert(L10n.of(context)!.unknownError);
      }
    } else {
      await proceed();
    }
  }

  Future<void> _handleUnionPay(
      BuildContext context, PaymentMethod payment) async {
    final registerData = buildUpgradePayload();
    final payCtx = PaymentContext(
      strategy: UnionStrategy(_paymentBiz),
      handler: _paymentHandler,
    );
    await payCtx.pay(context, payment, registerData);
  }

  Future<void> _handleFPayCNP(
      BuildContext context, PaymentMethod payment) async {
    final registerData = buildUpgradePayload();
    final payCtx = PaymentContext(
      strategy: CreditCardStrategy(_paymentBiz),
      handler: _paymentHandler,
    );
    await payCtx.pay(context, payment, registerData);
  }

  Future<void> _handleFPayAlipay(
      BuildContext context, PaymentMethod payment) async {
    final registerData = buildUpgradePayload();
    final payCtx = PaymentContext(
      strategy: AliPayHKStrategy(_paymentBiz),
      handler: _paymentHandler,
    );
    await payCtx.pay(context, payment, registerData);
  }

  Future<void> _handleFpayWeChat(
      BuildContext context, PaymentMethod payment) async {
    final registerData = buildUpgradePayload();
    final payCtx = PaymentContext(
      strategy: WechatFPayStrategy(_paymentBiz),
      handler: _paymentHandler,
    );
    await payCtx.pay(context, payment, registerData);
  }

  Future<void> _handleUnionWeChat(
      BuildContext context, PaymentMethod payment) async {
    final registerData = buildUpgradePayload();

    final payCtx = PaymentContext(
      strategy: WechatAppStrategy(_paymentBiz),
      handler: _paymentHandler,
    );

    await payCtx.pay(context, payment, registerData);
  }

  Future<void> _handlePayMe(BuildContext context, PaymentMethod payment) async {
    final registerData = buildUpgradePayload();
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => PopScope(
          canPop: false,
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: Colors.white),
                  const SizedBox(height: 15),
                  Text(
                    L10n.of(context)!.jumpPaymentPage,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      final payPath = '/api/${payment.path}';
      final response = await Api().post(
          path: payPath,
          payload: registerData);
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
      if (response?.success ?? false) {
        final data = response!.data!;
        final String? approvalUrl = data['webLink'];
        final String? orderId = data['order_id'];
        final String? appLink = data['appLink'];
        _upgradeLogger.d('url: $approvalUrl');
        if (approvalUrl != null) {
          if (!context.mounted) {
            _upgradeLogger.e('context is NULL ');
            return;
          }

          // Web 上也 push PaymentMeScreen（与 mystery 订单 PayMe 一致），避免仅用 launchUrl + _self 占满当前标签页
          if (context.mounted) context.loaderOverlay.hide();
          final res = await Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => PaymentMeScreen(
                approvalUrl: appLink!,
                orderId: orderId!,
                webLink: approvalUrl,
              ),
            ),
          );
          if (res == 'success') {
            _verifyPaymentStatus(orderId!);
          } else if (res == 'failed') {
            if (context.mounted) {
              AppToast.alert(L10n.of(context)!.paymentFailed);
            }
          }
        }
      } else {
        _upgradeLogger.e('后端创建订单失败: ${response?.message}');
        if (context.mounted) _showSnackBar(L10n.of(context)!.createOrderError);
      }
    } catch (e) {
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
      _upgradeLogger.e(e.toString());
    }
  }

  // Future<void> _handleAliPay(
  //     BuildContext context, PaymentMethod payment) async {
  //   final Map<String, dynamic> registerData = buildUpgradePayload();
  //   try {
  //     showDialog(
  //       context: context,
  //       barrierDismissible: false,
  //       builder: (_) => PopScope(
  //         canPop: false,
  //         child: Center(
  //           child: Material(
  //             color: Colors.transparent,
  //             child: Column(
  //               mainAxisSize: MainAxisSize.min,
  //               children: [
  //                 const CircularProgressIndicator(color: Colors.white),
  //                 const SizedBox(height: 15),
  //                 Text(
  //                   L10n.of(context)!.jumpPaymentPage,
  //                   style: const TextStyle(
  //                     color: Colors.white,
  //                     fontSize: 16,
  //                     fontWeight: FontWeight.bold,
  //                     decoration: TextDecoration.none,
  //                   ),
  //                 ),
  //               ],
  //             ),
  //           ),
  //         ),
  //       ),
  //     );

  //     final rawPath = payment.path.toString();
  //     final payUrl =
  //     rawPath.startsWith('/') ? rawPath : '/api/$rawPath';
  //     Map<String, dynamic>? res = await UnipayApi.createPayData(
  //         paymentURL: payUrl, payload: registerData);
  //     String? data = res?['payData'];
  //     if (data != null) {
  //       if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
  //       final result = await _startAliPay(data);
  //       if (result == 'success') {
  //         String orderId = res!['order_id'];
  //         _verifyPaymentStatus(orderId);
  //       } else if (result == 'cancel') {
  //         if (context.mounted) AppToast.alert(L10n.of(context)!.paymentCancel);
  //       }
  //     }
  //   } catch (e) {
  //     if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
  //     _upgradeLogger.e(e.toString());
  //   }
  // }

  // Future<String> _startAliPay(String orderString) async {
  //   final completer = Completer<String>();

  //   late StreamSubscription sub;
  //   sub = PaymentManager.instance.stream.listen((data) {
  //     Uri deepLink = data['uri'];
  //     if (deepLink.scheme == 'jbjalipaymini' &&
  //         deepLink.host == 'backfromalipay') {
  //       Map<String, String> queryParams = deepLink.queryParameters;

  //       List<int> codeArray = [1000, 1001, 1002, 1003, 2001, 2002, 2003];
  //       int errCode = int.parse(queryParams['errCode']!);
  //       if (codeArray.contains(errCode)) {
  //         _upgradeLogger.d('errCode: $errCode');
  //         if (errCode == 1000) {
  //           completer.complete('cancel');
  //         } else {
  //           completer.complete('error');
  //         }
  //       } else {
  //         completer.complete('success');
  //       }
  //     }
  //     sub.cancel();
  //   });

  //   const unipayChannel = MethodChannel('UnipayChannel');
  //   await unipayChannel.invokeMethod('payAliPayMiniPro', {'data': orderString});

  //   return completer.future;
  // }

  void _verifyPaymentStatus(String orderId) {
    context.loaderOverlay.show(
      widgetBuilder: (progress) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 15),
            Text(L10n.of(context)!.syncingPayment,
                style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );

    int timerCount = 0;
    Timer.periodic(const Duration(seconds: 3), (timer) async {
      timerCount++;

      if (timerCount > 20) {
        timer.cancel();
        if (mounted) {
          context.loaderOverlay.hide();
          AppToast.alert(L10n.of(context)!.paymentFailed);
        }
        return;
      }

      try {
        var checkRes = await Api().post(
          path: '/api/user_payment/check-status',
          payload: {'order_id': orderId},
        );

        if (checkRes?.success ?? false) {
          timer.cancel();

          if (mounted) context.loaderOverlay.hide();

          String token = checkRes!.data!['token'];
          GetIt.instance.get<User>().login(token: token);
          if (mounted) AppToast.success(L10n.of(context)!.paymentSuccessTip);

          if (mounted) {
            await GetIt.instance.get<User>().fetchUserData(context);
            if (mounted) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute<void>(
                  builder: (context) => const DealAppLayout(index: 4),
                ),
                    (route) => false,
              );
            }
          }
        } else {
          _upgradeLogger.e(checkRes?.message);
        }
      } catch (e) {
        _upgradeLogger.e('轮询出错: $e');
      }
    });
  }

  bool get hasReferral {
    final code = widget.referralCode?.trim();
    final number = widget.referralNumber?.trim();
    return code != null &&
        code.isNotEmpty &&
        number != null &&
        number.isNotEmpty;
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
