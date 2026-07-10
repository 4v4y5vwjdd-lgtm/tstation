import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../models/payment_method.dart';
import '../../models/plan.dart';
import '../../models/user.dart';
import '../../screens/authentication/register_pwd_screen.dart';
import '../../screens/idle_goods_screen/auth/idle_goods_register_pwd_screen.dart';
import '../../services/api.dart';
import '../../services/unipay_api.dart';
import '../../styles/color.dart';
import '../../styles/input_decorations.dart';
import '../../utils/dialog.dart';
import '../../utils/misc.dart';
import '../../utils/payment/PaymentStrategy.dart';
import '../../utils/payment/alipay_hk_app_strategy.dart';
import '../../utils/payment/alipay_hk_strategy.dart';
import '../../utils/payment/credit_card_strategy.dart';
import '../../utils/payment/payment_context.dart';
import '../../utils/payment/paypal_strategy.dart';
import '../../utils/payment/union_strategy.dart';
import '../../utils/payment/user_register_handler.dart';
import '../../utils/payment/wechat_app_strategy.dart';
import '../../utils/payment/wechat_fpay_strategy.dart';
import '../../utils/payment_manager.dart';
import '../../utils/price_hike_timer.dart';
import '../../utils/time_manager.dart';
import '../../utils/toast.dart';
import '../navigation.dart';
import '../payment_selection_sheet.dart';
import 'otp_input_screen.dart';
import 'payment_me_screen.dart';

final _logger = GetIt.instance.get<Logger>();

class PlanSelectionPage extends StatefulWidget {
  final PhoneNumber phone;
  final String? referralCode;
  final String? referralNumber;
  final bool isRegister;

  const PlanSelectionPage(
      {super.key, required this.phone, this.referralCode, this.referralNumber, this.isRegister = true});

  @override
  State<PlanSelectionPage> createState() => _PlanSelectionPageState();
}

class _PlanSelectionPageState extends State<PlanSelectionPage> {
  late Plan _selectPlan;
  late Plan vipPlan;

  late List<Plan> _plans;
  bool _isLoaded = false;

// 3 Paypal
  final TextEditingController _referrerController = TextEditingController();
  PhoneNumber _phoneNumber = PhoneNumber(
    countryISOCode: AppLocalization.defaultCountry.code,
    countryCode: '+${AppLocalization.defaultCountry.dialCode}',
    number: '',
  );
  Map<String, dynamic>? errorMsg = {};
  DateTime? startTime;

  @override
  void initState() {
    _initData();
    super.initState();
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
                            widget.isRegister ? L10n.of(context)!.registerUser : L10n.of(context)!.activateTimeTradingAccount,
                            style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 1.2,
                            ),
                          ),
                          const SizedBox(height: 40),
                          TextButton(
                            style: TextButton.styleFrom(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 8),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              foregroundColor: AppColor.error,
                            ),
                            onPressed: () => _openUserPlanDetails(context),
                            child: IntrinsicWidth(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    L10n.of(context)!.viewUserPlanDetails,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColor.error,
                                      height: 1.25,
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Container(
                                    height: 1,
                                    color: AppColor.error,
                                  ),
                                ],
                              ),
                            ),
                          ),

                          // 计划卡片容器
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(20),
                              // 如果需要外层橙色边框可以取消下面注释
                              // border: Border.all(color: Colors.orange.withOpacity(0.5), width: 2),
                            ),
                            child: _isLoaded
                                ? Row(
                              children: [
                                for (var i = 0; i < _plans.length; i++) ...[
                                  if (i > 0) const SizedBox(width: 15),
                                  Expanded(
                                    child: _buildCard(
                                      title: _plans[i].type.get(
                                          AppLocalization.getCurrentLocale(
                                              context)),
                                      price: formatPrice(_plans[i].price),
                                      index: i,
                                      isLimited: _plans[i].isLimit,
                                      futurePrice: _plans[i].futurePrice != null
                                          ? formatPrice(_plans[i].futurePrice!)
                                          : null,
                                      hikeTime: _plans[i].startTime,
                                    ),
                                  ),
                                ],
                              ],
                            )
                                : const Center(child: CircularProgressIndicator()),
                          ),
                          // 加载中显示圆圈,
                          if (_isLoaded) ...[
                            const SizedBox(height: 10),
                            if(widget.isRegister)...[
                              TextButton(
                                style: TextButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 8, vertical: 8),
                                  minimumSize: Size.zero,
                                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                  foregroundColor: AppColor.error,
                                ),
                                onPressed: () => _proceedFreeIdleGoodsFlow(),
                                child: IntrinsicWidth(
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        L10n.of(context)!.freePlanLimitPostIdleItems,
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize:  14,
                                          fontWeight: FontWeight.w600,
                                          color: AppColor.paragraph,
                                          height: 1.25,
                                        ),
                                      ),
                                      const SizedBox(height: 1),
                                      Container(
                                        height: 1,
                                        color:  AppColor.paragraph,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                            if (startTime != null && startTime!.isAfter(TimeManager.now)) ...[
                              const SizedBox(
                                height: 10,
                              ),
                              PriceHikeTimer(
                                planName: vipPlan.type
                                    .get(AppLocalization.getCurrentLocale(context)),
                                futurePrice: formatPrice2(price: vipPlan.futurePrice!),
                                scale: 1.5,
                                targetDate: startTime!,
                                onFinished: ()  {
                                  setState(() {
                                    _plans = _plans.map((plan) {
                                      if (plan.futurePrice != null) {
                                        return plan.copyWith(
                                          price: plan.futurePrice,
                                        );
                                      }
                                      return plan;
                                    }).toList();
                                    startTime = null;
                                    _selectPlan = _plans.firstWhere(
                                            (p) => p.id == _selectPlan.id,
                                        orElse: () => _plans.first
                                    );
                                  });
                                  Future.delayed(const Duration(seconds: 1), () {
                                    _initData();
                                  });
                                },
                              ),
                            ]
                          ],
                          const SizedBox(height: 24),
                        ],
                      ),
                    )),
                if (!hasReferral) ...[
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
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
                        invalidNumberMessage: L10n.of(context)!.invalidPhoneNumber,
                        initialCountryCode: AppLocalization.defaultCountry.code,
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
                          contentPadding: const EdgeInsets.only(bottom: 16.0),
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
                    ],
                  ),
                  const SizedBox(height: 30),
                ],
                // 提交按钮
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    onPressed: onSubmit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: Text(
                      L10n.of(context)!.tabled,
                      style: TextStyle(color: Colors.white, fontSize: 18),
                    ),
                  ),
                ),
                const SizedBox(
                  height: 50,
                )
              ],
            ),
          )),
    );
  }

  void _openUserPlanDetails(BuildContext context) {
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const DealAppLayout(
          index: 1,
          initialAppIntroTab: 'plan',
        ),
      ),
          (route) => false,
    );
  }

  Widget _buildCard(
      {required String title,
        required String price,
        required int index,
        bool isLimited = false,
        String? futurePrice,
        DateTime? hikeTime}) {
    bool isSelected = _selectPlan.id == _plans[index].id;
    const Color primaryRed = Color(0xFFE94C6E);

    return GestureDetector(
      onTap: () => setState(() => _selectPlan = _plans[index]),
      child: SizedBox(
        width: double.infinity,
        height: 135,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Stack(
            children: [
              // 1. 底层卡片主体
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isSelected ? primaryRed : Colors.grey.shade300,
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text.rich(
                        TextSpan(
                          style: TextStyle(
                            color: Colors.grey.shade600,
                            height: 1.05,
                          ),
                          children: [
                            TextSpan(
                              text: price,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            TextSpan(
                              text: L10n.of(context)!.planPricePerYearSuffix,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),

              // 2. 右上角斜角标签
              if (isLimited)
                Positioned(
                  top: 0,
                  right: 0,
                  child: SizedBox(
                    width: 70,
                    height: 70,
                    child: Stack(
                      children: [
                        Positioned(
                          top: 10,
                          right: -25,
                          child: Transform.rotate(
                            angle: 0.785,
                            child: Container(
                              color: primaryRed,
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              width: 100,
                              child: Text(
                                L10n.of(context)!.limitTime,
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  // 弹出支付选择器的方法
  void _showPaymentSelection(
      BuildContext context, String planTitle, String price) {
    PaymentSelectionSheet.show(
        context: context,
        title: planTitle,
        price: price,
        onConfirm: (payment) async {
          setState(() {});
          handleRegister(payment);
        });
  }

  Future<void> _initData() async {
    try {
      // 1. 调用接口
      List<Plan> data = await Plan.fetchActivePlan();
      setState(() {
        _plans = data;
        _isLoaded = true;
        _selectPlan =
            data.firstWhere((item) => item.isDefault, orElse: () => data.first);
        vipPlan = _selectPlan;
        TimeManager.sync(serverTime: _selectPlan.serviceTime);
        startTime = _selectPlan.startTime;
      });
    } catch (e) {
      // 处理错误
      _logger.e(e.toString(), error: e);
    }
  }

  // 处理注册支付
  void handleRegister(PaymentMethod payment) {
    String countryCode = widget.phone.countryCode.replaceAll(RegExp(r'\D'), '');
    String number = widget.phone.number;
    if(widget.isRegister){
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (otpContext) => OtpInputScreen(
            countryCode: widget.phone.countryCode,
            number: widget.phone.number,
            title: L10n.of(otpContext)!.newAccReg,
            onCompleted: (pin) async {
              var res_ = await Api().post(
                path: '/api/auth/check-otp',
                payload: {
                  'phone': {
                    'country': countryCode,
                    'number': number,
                  },
                  'otp': pin,
                },
              );
              return res_;
            },
            onSuccess: (completedRes) async {
              _proceedToPayment(otpContext, payment);
            },
          ),
        ),
      );
    }else{
      _proceedToPayment(context, payment);
    }
  }

  Future<void> onSubmit() async {
    String selectedPlan = _selectPlan.type.get(AppLocalization.currentLocale!);
    String price = _selectPlan.price.toString();
    if (_phoneNumber.number.isNotEmpty) {
      final res = await Api().post(path: 'api/user/valid/refer', payload: {
        'isd_code': _phoneNumber.countryCode,
        'phone': _phoneNumber.number
      });
      if (!mounted) return;
      if (res?.success ?? false) {
        if (res!.data!['valid']) {
          _showPaymentSelection(context, selectedPlan, price);
        } else {
          twoBtnDialog(
              context: context,
              title: L10n.of(context)!.invalidRefer,
              msg: L10n.of(context)!.invalidReferTip,
              onSubmit: () {
                Navigator.of(context).pop();
                _phoneNumber.number = '';
                setState(() {
                  _referrerController.text = '';
                });
                _showPaymentSelection(context, selectedPlan, price);
              });
        }
      } else {
        _logger.e(res?.message);
        AppToast.alert(L10n.of(context)!.unknownError);
      }
    } else {
      _showPaymentSelection(context, selectedPlan, price);
    }
  }

  /// 注册支付会话数据；服务端根据 [referral_country] / [referral_number] 匹配介绍人并写入 `users.referral_id`。
  /// 若将来需要客户端直传介绍人主键，可额外加入 `referral_id`（与后端约定一致即可）。
  Map<String, dynamic> buildRegisterData() {
    String countryCode = _phoneNumber.countryCode;
    String number = _phoneNumber.number;
    return {
      'phone': widget.phone.number,
      'countryCode': widget.phone.countryCode,
      'type': _selectPlan.type.get(AppLocalization.currentLocale!),
      'price': _selectPlan.price,
      'referral_country': hasReferral ? widget.referralCode : countryCode,
      'referral_number': hasReferral ? widget.referralNumber : number,
      'member_type': _selectPlan.id
    };
  }

  Future<void> _handleUnionPay(
      BuildContext context, PaymentMethod payment) async {
    final registerData = buildRegisterData();

    final payCtx = PaymentContext(
      strategy: UnionStrategy(PaymentBusinessType.register),
      handler: UserRegisterHandler(isRegister: widget.isRegister),
    );
    await payCtx.pay(context, payment, registerData);
  }

  Future<void> _handleFPayCNP(
      BuildContext context, PaymentMethod payment) async {
    final registerData = buildRegisterData();

    final payCtx = PaymentContext(
      strategy: CreditCardStrategy(PaymentBusinessType.register),
      handler: UserRegisterHandler(isRegister: widget.isRegister),
    );

    await payCtx.pay(context, payment, registerData);
  }

  Future<void> _handleFPayAlipay(
      BuildContext context, PaymentMethod payment) async {
    final registerData = buildRegisterData();

    final payCtx = PaymentContext(
      strategy: AliPayHKStrategy(PaymentBusinessType.register),
      handler: UserRegisterHandler(isRegister: widget.isRegister),
    );

    await payCtx.pay(context, payment, registerData);
  }
  // Future<void> _handleUnionAlipay(
  //     BuildContext context, PaymentMethod payment) async {
  //   final registerData = buildRegisterData();

  //   final payCtx = PaymentContext(
  //     strategy: AliPayHKAppStrategy(PaymentBusinessType.register),
  //     handler: UserRegisterHandler(isRegister: widget.isRegister),
  //   );

  //   await payCtx.pay(context, payment, registerData);
  // }
  Future<void> _handleUnionWeChat(
      BuildContext context, PaymentMethod payment) async {
    final registerData = buildRegisterData();

    final payCtx = PaymentContext(
      strategy: WechatAppStrategy(PaymentBusinessType.register),
      handler: UserRegisterHandler(isRegister: widget.isRegister),
    );

    await payCtx.pay(context, payment, registerData);
  }
  Future<void> _handleFpayWeChat(
      BuildContext context, PaymentMethod payment) async {
    final registerData = buildRegisterData();

    final payCtx = PaymentContext(
      strategy: WechatFPayStrategy(PaymentBusinessType.register),
      handler: UserRegisterHandler(isRegister: widget.isRegister),
    );

    await payCtx.pay(context, payment, registerData);
  }

  Future<void> _handlePayment(
      BuildContext context, PaymentMethod payment) async {
    final registerData = buildRegisterData();

    final payCtx = PaymentContext(
      strategy: PayPalStrategy(PaymentBusinessType.register),
      handler: UserRegisterHandler(isRegister: widget.isRegister),
    );

    await payCtx.pay(context, payment, registerData);
  }

  Future<void> _handlePayMe(BuildContext context, PaymentMethod payment) async {
    final registerData = buildRegisterData();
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
      // context.loaderOverlay.show();
      final response =
      await Api().post(path: '/api/${payment.path}', payload: registerData);
// 2. 拿到响应后，第一时间关闭转圈（要在跳转之前关闭）
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
      if (response?.success ?? false) {
        final data = response!.data!;
        final String? approvalUrl = data['webLink'];
        final String? orderId = data['order_id'];
        final String? appLink = data['appLink'];
        _logger.d('url: $approvalUrl');
        if (approvalUrl != null) {
          if (!context.mounted) {
            _logger.e('context is NULL ');
            return;
          }

          if (kIsWeb) {
            launchUrl(
              Uri.parse(approvalUrl),
              webOnlyWindowName: '_self',
            );
          } else {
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
            // 支付成功, 去后端查询是否成功,防止网络问题.
            if (res == 'success') {
              _verifyPaymentStatus(orderId!);
            } else if (res == 'failed') {
              if (context.mounted) {
                AppToast.alert(L10n.of(context)!.paymentFailed);
              }
            }
          }
        }
      } else {
        _logger.e('后端创建订单失败: ${response?.message}');
        if (context.mounted) _showSnackBar(L10n.of(context)!.createOrderError);
      }
    } catch (e) {
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
      _logger.e(e.toString());
    }
  }

  // Future<void> _handleAliPay(
  //     BuildContext context, PaymentMethod payment) async {
  //   final Map<String, dynamic> registerData = buildRegisterData();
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

  //     Map<String, dynamic>? res = await UnipayApi.createPayData(
  //         paymentURL: payment.path.toString(), payload: registerData);
  //     /*String? data = '{"miniuser":"2019010762862511","msgType":"trade.appPreOrder","package":"Sign=ALI",'
  //                       '"minipath":"pages\/appPay\/index\/index",'
  //   '"sign":"YhlnKvfuveDwdmQfEVeCYEabZlvbTTGDINMGcfUSVdhWmggCxcNWUWPINXYpbWUS","prepayid":"ori=3BP820241126145052",'
  //                           '"noncestr":"qbVMfsQylObZGbTDwjUzmxjrSEzcOSci","timestamp":"20241126145054"}';*/

  //     String? data = res?['payData'];
  //     if (data != null) {
  //       // 2. 拿到响应后，第一时间关闭转圈（要在跳转之前关闭）
  //       if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
  //       print(data);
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
  //     _logger.e(e.toString());
  //   }
  // }

  // Future<String> _startAliPay(String orderString) async {
  //   final completer = Completer<String>();

  //   late StreamSubscription sub;
  //   // 监听支付宝支付返回
  //   sub = PaymentManager.instance.stream.listen((data) {
  //     Uri deepLink = data['uri'];
  //     if (deepLink.scheme == 'jbjalipaymini' &&
  //         deepLink.host == 'backfromalipay') {
  //       Map<String, String> queryParams = deepLink.queryParameters;

  //       List<int> codeArray = [1000, 1001, 1002, 1003, 2001, 2002, 2003];
  //       int errCode = int.parse(queryParams['errCode']!);
  //       if (codeArray.contains(errCode)) {
  //         _logger.d('errCode: $errCode');
  //         String? errStr = queryParams['errStr'];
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

  //   // 调用支付宝 SDK
  //   const _channel = MethodChannel('UnipayChannel');
  //   await _channel.invokeMethod("payAliPayMiniPro", {"data": orderString});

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

      // 如果轮询超过 1 分钟 (20次)，停止
      if (timerCount > 20) {
        timer.cancel();
        if (mounted) {
          context.loaderOverlay.hide();
          AppToast.alert(L10n.of(context)!.paymentFailed);
        }
        return;
      }

      try {
        // 请求后端 check-status 接口
        var checkRes = await Api().post(
          path: '/api/user_payment/check-status',
          payload: {'order_id': orderId},
        );

        if (checkRes?.success ?? false) {
          timer.cancel();

          if (mounted) context.loaderOverlay.hide();

          // 保存 Token 自动登录
          String token = checkRes!.data!['token'];
          //存储 token
          GetIt.instance.get<User>().login(token: token);
          if (mounted) AppToast.success(L10n.of(context)!.paymentSuccessTip);

          // 跳转到设置密码
          if (mounted) {
            if(widget.isRegister){
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) => const RegisterPwdScreen()),
                    (route) => false,
              );
            }else{
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (context) =>  const DealAppLayout(index: 4)),
                    (route) => false,
              );
            }
          }
        } else {
          // if (mounted) AppToast.alert(L10n.of(context)!.paymentFailed);
          _logger.e(checkRes?.message);
        }
      } catch (e) {
        _logger.e('轮询出错: $e');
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

// 辅助方法：显示提示
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _proceedToPayment(BuildContext otpContext, PaymentMethod payment)async{
    if (payment.id == 3) {
      if (context.mounted) {
        _handlePayment(otpContext, payment);
      }
      // } else if (payment.id == 12) {
      // 执行 AliPay 逻辑
      // _handleUnionAlipay(context, payment);
    } else if (payment.id == 6) {
      _handlePayMe(otpContext, payment);
    } else if (payment.id == 7) {
      _handleFPayAlipay(otpContext, payment);
    } else if (payment.id == 8) {
      _handleFPayCNP(otpContext, payment);
    } else if ([10, 11, 17, 18].contains(payment.id)) {
      _handleUnionPay(context, payment);
    }else if(payment.id == 9){
      _handleFpayWeChat(otpContext, payment);
    }else if(payment.id ==16){
      _handleUnionWeChat(otpContext, payment);
    }
  }

  void _proceedFreeIdleGoodsFlow() {
    String countryCode = widget.phone.countryCode.replaceAll(RegExp(r'\D'), '');
    String number = widget.phone.number;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => OtpInputScreen(
          countryCode: countryCode,
          number: number,
          onCompleted: (pin) async {

            var res_ = await Api().post(
              path: '/api/auth/check-otp',
              payload: {
                'phone': {
                  'country': countryCode,
                  'number': number,
                },
                'otp': pin,
              },
            );
            return res_;
          },
          onSuccess: (completeRes) {

            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) => IdleGoodsRegisterPwdScreen(phone: widget.phone),
              ),
            );
          },
        ),
      ),
    );
  }
}
