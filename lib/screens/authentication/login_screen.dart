import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';

import '../../models/user.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../../styles/input_decorations.dart';
import '../../styles/text.dart';
import '../../utils/misc.dart';
import '../../utils/toast.dart';
import '../../widgets/navigation.dart';

import 'widgets/otp_text_form_field.dart';
import 'widgets/terms_form_field.dart';

GetIt _getIt = GetIt.instance;

enum _LoginMode {
  password('密碼登入'),
  otp('驗證碼登入');

  final String text;
  const _LoginMode(this.text);

  _LoginMode nextMode() {
    return this == _LoginMode.password ? _LoginMode.otp : _LoginMode.password;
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
  bool _passwdObscure = true;
  _LoginMode _loginMode = _LoginMode.password;

  late PhoneNumber _phoneNumber;
  final TextEditingController _passwdController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();

  Map<String, dynamic>? errorMsg;
  bool isRequesting = false;

  @override
  void initState() {
    _phoneNumber = widget.phoneNumber;
    super.initState();
  }

  @override
  void dispose() {
    _passwdController.dispose();
    _otpController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        actions: [
          TextButton(
            onPressed: () {},
            child: const Text('幫助', style: TextStyle(color: Colors.grey)),
          )
        ],
      ),
      body: SingleChildScrollView(
        scrollDirection: Axis.vertical,
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '歡迎登入',
                style: TextStyle(fontSize: 24),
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
                          decoration: const UlDealInputDecoration(
                            label: Text('電話號碼'),
                            contentPadding: EdgeInsets.only(bottom: 16.0),
                          ),
                          onChanged: (phone) => _phoneNumber = phone,
                          // countries: AppLocalization.supportedCountries,
                        ),
                      ),
                      // Password / OTP
                      _loginMode == _LoginMode.password
                          ? Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: TextFormField(
                                controller: _passwdController,
                                obscureText: _passwdObscure,
                                onChanged: (value) {
                                  setState(() {
                                    errorMsg?['password'] = null;
                                  });
                                },
                                decoration: InputDecoration(
                                  floatingLabelBehavior: FloatingLabelBehavior.always,
                                  labelStyle: TextStyle(
                                    color: AppColor.theme,
                                  ),
                                  errorText: errorMsg?['password'],
                                  label: const Text('密碼'),
                                  suffixIcon: IconButton(
                                    icon: _passwdObscure
                                        ? const Icon(Icons.visibility)
                                        : const Icon(Icons.visibility_off),
                                    onPressed: () {
                                      setState(
                                        () => _passwdObscure = !_passwdObscure,
                                      );
                                    },
                                  ),
                                ),
                                validator: (String? value) => null,
                              ),
                            )
                          : Padding(
                              padding: const EdgeInsets.all(8.0),
                              child: OtpTextInputField(
                                enable: true,
                                errorMsg: errorMsg?['otp'],
                                onChange: () {
                                  setState(() {
                                    errorMsg?['otp'] = null;
                                  });
                                },
                                isRequesting: isRequesting,
                                onRequestOtp: (startTimerCb) async {
                                  closeKeyboard();
                                  setState(() {
                                    isRequesting = true;
                                  });

                                  var res = await Api().post(
                                    path: '/api/auth/otp',
                                    payload: {
                                      'phone': {
                                        'country': _phoneNumber.countryCode.replaceAll(RegExp(r'\D'), ''),
                                        'number': _phoneNumber.number,
                                      },
                                    },
                                  );

                                  if (!(res?.success ?? false)) {
                                    AppToast.alert('請檢查電話是否已輸入正確');
                                    setState(() {
                                      isRequesting = false;
                                    });
                                  } else {
                                    startTimerCb();
                                  }
                                },
                                controller: _otpController,
                              ),
                            ),
                      const TermsCheckboxFormField(),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 5),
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
                          backgroundColor: AppColor.primary.withOpacity(0.7),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                          onPressed: () async {
                            if (!_formKey.currentState!.validate()) return;
                            closeKeyboard();

                            var credential = _loginMode == _LoginMode.password
                                ? {'password': _passwdController.text}
                                : {'otp': _otpController.text};
                            var res = await Api().post(
                              path: '/api/auth/login',
                              payload: {
                                'phone': {
                                  'country': _phoneNumber.countryCode.replaceAll(RegExp(r'\D'), ''),
                                  'number': _phoneNumber.number,
                                },
                                ...credential,
                              },
                            );

                            if (!(res?.success ?? false)) {
                              setState(() {
                                errorMsg = formatErrorMap(res?.validationErrors());
                              });
                            } else {
                              _getIt.get<User>().login(token: res!.data!['token']);
                              _getIt.get<User>().fetchUserData().then((_) {
                                if (context.mounted) {
                                  Navigator.of(context).pushAndRemoveUntil(
                                    MaterialPageRoute(
                                      builder: (context) => DealAppLayout(index: 4),
                                    ),
                                    (route) => false,
                                  );
                                }
                              });
                            }
                          },
                          label: const WhiteText('登入'),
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
                    onPressed: () => setState(() {
                      _loginMode = _loginMode.nextMode();
                    }),
                    style: TextButton.styleFrom(foregroundColor: AppColor.paragraph),
                    child: Text(_loginMode.nextMode().text),
                  ),
                  TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(foregroundColor: AppColor.paragraph),
                    child: const Text('遇到問題'),
                  )
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
