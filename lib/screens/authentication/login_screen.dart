import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../enums/user_member_status.dart';
import '../../l10n/l10n.dart';
import '../../models/user.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../../styles/input_decorations.dart';
import '../../styles/text.dart';
import '../../utils/common.dart';
import '../../utils/dialog.dart';
import '../../utils/launch_utils.dart';
import '../../utils/misc.dart';
import '../../widgets/navigation.dart';
import '../../widgets/screen/otp_input_screen.dart';
import '../../widgets/screen/plan_select_page.dart';
import '../idle_goods_screen/idle_goods_main_screen.dart';
import '../user_profile/user_inactive_screen.dart';

GetIt _getIt = GetIt.instance;

enum _LoginMode {
  password(),
  otp();

  const _LoginMode();

  _LoginMode nextMode() {
    return this == _LoginMode.password ? _LoginMode.otp : _LoginMode.password;
  }

  String toLocalizedString(BuildContext context) {
    if (this == _LoginMode.password) {
      return L10n.of(context)!.pwdLogin;
    } else if (this == _LoginMode.otp) {
      return L10n.of(context)!.otpLogin;
    } else {
      return '';
    }
  }
}

class LoginScreen extends StatefulWidget {
  final PhoneNumber phoneNumber;
  const LoginScreen({super.key, required this.phoneNumber});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _pwdObscure = true;
  final _LoginMode _loginMode = _LoginMode.password;

  late PhoneNumber _phoneNumber;
  final TextEditingController _pwdController = TextEditingController();

  Map<String, dynamic>? errorMsg;
  bool isRequesting = false;

  @override
  void initState() {
    _phoneNumber = widget.phoneNumber;
    super.initState();
  }

  @override
  void dispose() {
    _pwdController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Colors.black,
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        actions: [
          TextButton(
            onPressed: () {LaunchUtils.openWhatsApp();},
            child: Text(
              L10n.of(context)!.help,
              style: const TextStyle(color: Colors.grey),
            ),
          )
        ],
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                L10n.of(context)!.welcome,
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(height: 48),
              Center(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // 電話號碼
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: IntlPhoneField(
                          readOnly: true,
                          enabled: false,
                          initialValue: _phoneNumber.completeNumber,
                          decoration: UlDealInputDecoration(
                            label: Text(L10n.of(context)!.phoneNumber),
                            contentPadding: const EdgeInsets.only(bottom: 16.0),
                          ),
                          onChanged: (phone) => _phoneNumber = phone,
                          // countries: AppLocalization.supportedCountries,
                        ),
                      ),
                      // Password / OTP
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: TextFormField(
                          cursorColor: AppColor.primary,
                          controller: _pwdController,
                          obscureText: _pwdObscure,
                          onChanged: (value) {
                            setState(() {
                              errorMsg?['password'] = null;
                            });
                          },
                          decoration: InputDecoration(
                            floatingLabelBehavior: FloatingLabelBehavior.always,
                            labelStyle: TextStyle(
                              color: AppColor.primary,
                            ),
                            focusedBorder: UnderlineInputBorder(
                              borderSide: BorderSide(
                                color: AppColor.primary,
                              ),
                            ),
                            errorText: errorMsg?['password'],
                            label: Text(L10n.of(context)!.pwd),
                            suffixIconColor: WidgetStateColor.resolveWith(
                                  (states) => states.contains(WidgetState.focused) ? AppColor.primary : AppColor.paragraph,
                            ),
                            suffixIcon: IconButton(
                              icon: _pwdObscure
                                  ? const Icon(Icons.visibility)
                                  : const Icon(
                                Icons.visibility_off,
                              ),
                              onPressed: () {
                                setState(
                                      () => _pwdObscure = !_pwdObscure,
                                );
                              },
                            ),
                          ),
                          validator: (String? value) => null,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 35),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: SizedBox(
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 15.0),
                        child: FloatingActionButton.extended(
                          heroTag: null,
                          elevation: 0,
                          highlightElevation: 0,
                          backgroundColor: AppColor.primary,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                          onPressed: () async {
                            if (!_formKey.currentState!.validate()) return;
                            closeKeyboard();
                            context.loaderOverlay.show();

                            var res = await Api().post(
                              path: '/api/auth/login',
                              payload: {
                                'phone': {
                                  'country': _phoneNumber.countryCode.replaceAll(RegExp(r'\D'), ''),
                                  'number': _phoneNumber.number,
                                },
                                'password': _pwdController.text,
                              },
                            );

                            if (!(res?.success ?? false)) {
                              if (context.mounted) context.loaderOverlay.hide();
                              setState(() {
                                errorMsg = formatErrorMap(res?.validationErrors());
                              });
                              final data = res?.data;
                              if (data != null && data['ban'] == 1) {
                                if (!context.mounted) return;
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => UserInactiveScreen(
                                      details: data['declined'],
                                      fallbackMessage: res?.message,
                                      cantLogin: true,
                                    ),
                                  ),
                                );
                                return;
                              }
                              if (data != null && data['status'] == 0) {
                                if (!context.mounted) return;
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => PlanSelectionPage(phone: _phoneNumber),
                                  ),
                                );
                              }
                            } else {
                              User user = _getIt.get<User>();
                              user.login(token: res!.data!['token']);
                              if (context.mounted) {
                                await user.fetchUserData(context).then((_) {
                                  if(!context.mounted)return;
                                  if(user.hasMembership){
                                    Navigator.of(context).pushAndRemoveUntil(
                                      MaterialPageRoute(
                                        builder: (context) => const DealAppLayout(index: 4),
                                      ),
                                          (route) => false,
                                    );
                                  }else{
                                    Navigator.of(context).pushAndRemoveUntil(
                                      MaterialPageRoute(
                                        builder: (context) => IdleGoodsMainScreen(initTab: MainTab.profile,),
                                      ),
                                          (route) => false,
                                    );
                                  }
                                });
                                if (context.mounted) context.loaderOverlay.hide();
                              }
                            }
                          },
                          label: WhiteText(L10n.of(context)!.login),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: () async {
                      captchaDialog(
                        context: context,
                        onConfirm: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => OtpInputScreen(
                                countryCode: _phoneNumber.countryCode,
                                number: _phoneNumber.number,
                                title: L10n.of(context)!.otpLogin,
                                onCompleted: (pin) async {
                                  var res = await Api().post(
                                    path: '/api/auth/login',
                                    payload: {
                                      'phone': {
                                        'country': _phoneNumber.countryCode.replaceAll(RegExp(r'\D'), ''),
                                        'number': _phoneNumber.number,
                                      },
                                      'otp': pin,
                                    },
                                  );
                                  return res;
                                },
                                onSuccess: (res) {
                                  User user = _getIt.get<User>();
                                  if(!user.active){
                                    Navigator.of(context).push(MaterialPageRoute(builder: (context)=>
                                        PlanSelectionPage(phone: _phoneNumber,)));
                                  }
                                  user.login(token: res.data!['token']);
                                  if (context.mounted) {
                                    user.fetchUserData(context).then((_) {
                                      Navigator.of(context).pushAndRemoveUntil(
                                        MaterialPageRoute(
                                          builder: (context) => const DealAppLayout(index: 4),
                                        ),
                                            (route) => false,
                                      );
                                    });
                                  }
                                },
                              ),
                            ),
                          );
                        },
                      );
                    },
                    style: TextButton.styleFrom(foregroundColor: AppColor.paragraph),
                    child: Text(_loginMode.nextMode().toLocalizedString(context)),
                  ),
                  /*TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(foregroundColor: AppColor.paragraph),
                    child: Text(L10n.of(context)!.encounteredProblem),
                  )*/
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
