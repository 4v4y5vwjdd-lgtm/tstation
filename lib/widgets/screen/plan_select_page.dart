import 'dart:async';
import 'dart:convert';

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
import '../../services/api.dart';
import '../../services/unipay_api.dart';
import '../../styles/color.dart';
import '../../styles/input_decorations.dart';
import '../../utils/misc.dart';
import '../../utils/payment/alipay_hk_strategy.dart';
import '../../utils/payment/payment_context.dart';
import '../../utils/payment/user_register_handler.dart';
import '../../utils/payment_manager.dart';
import '../../utils/toast.dart';
import '../payment_selection_sheet.dart';
import 'FPayOfficialWebView.dart';
import 'otp_input_screen.dart';
import 'payment_me_screen.dart';
import 'paypal_payment_screen.dart';

final _logger = GetIt.instance.get<Logger>();

class PlanSelectionPage extends StatefulWidget {
  final PhoneNumber phone;

  const PlanSelectionPage({super.key, required this.phone});

  @override
  State<PlanSelectionPage> createState() => _PlanSelectionPageState();
}

class _PlanSelectionPageState extends State<PlanSelectionPage> {
  late Plan _selectPlan;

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
                    L10n.of(context)!.registerUser,
                    style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 40),
                  // 计划卡片容器
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(20),
                      // 如果需要外层橙色边框可以取消下面注释
                      // border: Border.all(color: Colors.orange.withOpacity(0.5), width: 2),
                    ),
                    child:_isLoaded
                        ? Row(
                      children: _plans.asMap().entries.map((entry) {
                        int idx = entry.key;
                        Plan plan = entry.value;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(left: idx == 0 ? 0 : 15),
                            child: _buildCard(
                                title: plan.type.get(AppLocalization.getCurrentLocale(context)),
                                price: formatPrice(plan.price),
                                index: idx,
                                isLimited: plan.isLimit),
                          ),
                        );
                      }).toList()) : const Center(child: CircularProgressIndicator()),), // 加载中显示圆圈,
                  const SizedBox(height: 20),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        L10n.of(context)!.introducerPhone,
                        style: TextStyle(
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
                        invalidNumberMessage:
                            L10n.of(context)!.invalidPhoneNumber,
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
                  // const Spacer(),
                ],
              ),
            )),
            SizedBox(
              height: 50,
            ),
            // 提交按钮
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: () {
                  String selectedPlan = _selectPlan.type.get(AppLocalization.currentLocale!);
                  String price = _selectPlan.price.toString();

                  _showPaymentSelection(context, selectedPlan, price);
                },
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

  Widget _buildCard({
    required String title,
    required String price,
    required int index,
    bool isLimited = false,
  }) {
    bool isSelected = _selectPlan.id == _plans[index].id;
    const Color primaryRed = Color(0xFFE94C6E);

    return GestureDetector(
      onTap: () => setState(() => _selectPlan = _plans[index]),
      child: SizedBox(
        width: 160,
        height: 110,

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
                      Text(
                        price,
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 18,
                        ),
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
        _selectPlan = data.firstWhere((item)=>item.isDefault, orElse: ()=>data.first);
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
            if (payment.id == 3) {
              if (context.mounted) {
                _handlePayment(otpContext, payment);
              }
            } else if (payment.id == 1) {
              // 执行 AliPay 逻辑
              _handleAliPay(context, payment);
            } else if (payment.id == 6) {
              _handlePayMe(otpContext, payment);
            }else if(payment.id == 7){
              _handleFPayAlipay(otpContext, payment);
            }
          },
        ),
      ),
    );
  }

  Map<String, dynamic> buildRegisterData() {
    String countryCode = _phoneNumber.countryCode;
    String number = _phoneNumber.number;
    return {
      'phone': widget.phone.number,
      'countryCode': widget.phone.countryCode,
      'type': _selectPlan.type.get(AppLocalization.currentLocale!),
      'price': _selectPlan.price,
      'referral_country': countryCode,
      'referral_number': number,
      'member_type': _selectPlan.id
    };
  }
  /*Future<void> _handleFPayAlipay(BuildContext context, PaymentMethod payment) async {

    // 1. 获取用户选择的计划数据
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
      // 请求后端 PayPalController@createPayment
      final response =
      await Api().post(path: '${payment.path}', payload: registerData);

      if (response?.success ?? false) {
        final data = response!.data!;
        final String? html = data['html'];
        _logger.d(html);

        if (html != null) {
          if (!context.mounted) {
            _logger.e('context is NULL ');
            return;

          }
          if (context.mounted) context.loaderOverlay.hide();
          final res = await Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) =>
                  FPayOfficialWebView(htmlContent: html,),
            ),
          );
          // 支付成功, 去后端查询是否成功,防止网络问题.
          if (res == 'success') {
            // _verifyPaymentStatus("orderId!");
            _logger.i('success');
          } else if (res == 'cancel') {
            if (context.mounted)
              AppToast.alert(L10n.of(context)!.paymentCancel);
          }
        }
      } else {
        _logger.e('后端创建订单失败: ${response?.message}');
        if (context.mounted) _showSnackBar(L10n.of(context)!.createOrderError);
      }
    } catch (e) {
      _logger.e(e.toString());
    } finally {
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
    }
  }*/
  Future<void> _handleFPayAlipay(BuildContext context, PaymentMethod payment) async {
    final registerData = buildRegisterData();

    // 灵活组合：支付宝支付 + 注册业务流程
    final payCtx = PaymentContext(
      strategy: AliPayHKStrategy(),
      handler: UserRegisterHandler(),
    );

    await payCtx.pay(context, payment, registerData);
  }
  // 处理支付逻辑
  Future<void> _handlePayment(BuildContext context, PaymentMethod payment) async {

    // 1. 获取用户选择的计划数据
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
      // 请求后端 PayPalController@createPayment
      final response =
          await Api().post(path: '${payment.path}', payload: registerData);

      if (response?.success ?? false) {
        final data = response!.data!;
        final String? approvalUrl = data['approval_url'];
        final String? orderId = data['order_id'];
        _logger.d('url: $approvalUrl');

        if (approvalUrl != null) {
          if (!context.mounted) {
            _logger.e('context is NULL ');
            return;
          }
          if (context.mounted) context.loaderOverlay.hide();
          final res = await Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) =>
                  PayPalPaymentScreen(approvalUrl: approvalUrl),
            ),
          );
          // 支付成功, 去后端查询是否成功,防止网络问题.
          if (res == 'success') {
            _verifyPaymentStatus(orderId!);
          } else if (res == 'cancel') {
            if (context.mounted)
              AppToast.alert(L10n.of(context)!.paymentCancel);
          }
        }
      } else {
        _logger.e('后端创建订单失败: ${response?.message}');
        if (context.mounted) _showSnackBar(L10n.of(context)!.createOrderError);
      }
    } catch (e) {
      _logger.e(e.toString());
    } finally {
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
    }
  }

  Future<void> _handlePayMe(BuildContext context, PaymentMethod payment) async {
    final  registerData = buildRegisterData();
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
          // Uri uri = Uri.parse(approvalUrl);
          // _logger.i(uri);
          /*if (await canLaunchUrl(uri)) {
            await launchUrl(uri, mode: LaunchMode.externalApplication);

            // 5. 重要：因为跳出了 App，我们无法像 WebView 那样监听返回
            // 所以这里直接进入轮询状态，检查后端订单是否变为“已支付”
            _verifyPaymentStatus(orderId!);
          } else {
            AppToast.alert("Could not launch PayMe. Please ensure the App is installed.");
          }*/

          // if (context.mounted) context.loaderOverlay.hide();
          if (kIsWeb) {
           /* if (!context.mounted) return;
            _logger.d('后端创建订单失败: ${response?.message}');
            final res = await Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (context) => PayMeQrPage(approvalUrl: approvalUrl, orderId: orderId!,),
              ),
            );*/

            launchUrl(
              Uri.parse(approvalUrl),
              webOnlyWindowName: '_self',
            );
          }else{
            if (context.mounted) context.loaderOverlay.hide();
            final res = await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) =>PaymentMeScreen (approvalUrl: appLink!, orderId: orderId!, webLink: approvalUrl,),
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

  Future<void> _handleAliPay(BuildContext context, PaymentMethod payment) async {
    final Map<String, dynamic> registerData = buildRegisterData();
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

      Map<String, dynamic>? res = await UnipayApi.createPayData(
        paymentURL: payment.path.toString(),
        payload: registerData
      );
      /*String? data = '{"miniuser":"2019010762862511","msgType":"trade.appPreOrder","package":"Sign=ALI",'
                        '"minipath":"pages\/appPay\/index\/index",'
    '"sign":"YhlnKvfuveDwdmQfEVeCYEabZlvbTTGDINMGcfUSVdhWmggCxcNWUWPINXYpbWUS","prepayid":"ori=3BP820241126145052",'
                            '"noncestr":"qbVMfsQylObZGbTDwjUzmxjrSEzcOSci","timestamp":"20241126145054"}';*/

      String? data = res?['payData'];
      if(data != null) {
        // 2. 拿到响应后，第一时间关闭转圈（要在跳转之前关闭）
        if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
        print(data);
        final result = await _startAliPay(data);
        if(result == 'success'){
          String orderId = res!['order_id'];
          _verifyPaymentStatus(orderId);
        }else if(result == 'cancel'){
          if(context.mounted)AppToast.alert(L10n.of(context)!.paymentCancel);
        }
      }

    } catch (e) {
      if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
      _logger.e(e.toString());
    }
  }
  Future<String> _startAliPay(String orderString) async {
    final completer = Completer<String>();

    late StreamSubscription sub;
    // 监听支付宝支付返回
    sub = PaymentManager.instance.stream.listen((data) {
      Uri deepLink = data['uri'];
      if(deepLink.scheme == 'jbjalipaymini' && deepLink.host == 'backfromalipay'){
        Map<String, String> queryParams = deepLink.queryParameters;

        List<int> codeArray = [1000, 1001, 1002, 1003, 2001, 2002, 2003];
        int errCode = int.parse(queryParams['errCode']!);
        if (codeArray.contains(errCode)) {
          _logger.d('errCode: $errCode');
          String? errStr = queryParams['errStr'];
          if(errCode == 1000) {
            completer.complete('cancel');
          } else {
            completer.complete('error');
          }
        }else{
          completer.complete('success');
        }
      }
      sub.cancel();
    });

    // 调用支付宝 SDK
    const _channel = MethodChannel('UnipayChannel');
    await _channel.invokeMethod("payAliPayMiniPro", {"data": orderString});

    return completer.future;
  }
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
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                  builder: (context) => const RegisterPwdScreen()),
              (route) => false,
            );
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

// 辅助方法：显示提示
  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }
}
