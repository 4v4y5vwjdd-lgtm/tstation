import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';

import './widgets/otp_text_form_field.dart';
import './widgets/terms_form_field.dart';
import '../../models/user.dart';
import '../../services/api.dart';
import '../../styles/input_decoration.dart';
import '../../styles/text.dart';
import '../../utils/toast.dart' as toast;

GetIt getIt = GetIt.instance;

enum _LoginMode {
  password('密碼登入'),
  otp('驗證碼登入');

  final String text;
  const _LoginMode(this.text);
}

class LoginScreen extends StatefulWidget {
  final PhoneNumber phoneNumber;

  const LoginScreen({super.key, required this.phoneNumber});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  bool _passwdObscure = false;
  _LoginMode _loginMode = _LoginMode.password;

  late PhoneNumber _phoneNumber;
  late TextEditingController _passwdController;
  late TextEditingController _otpController;

  @override
  void initState() {
    _phoneNumber = widget.phoneNumber;
    _passwdController = TextEditingController();
    _otpController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
    _passwdController.clear();
    _otpController.clear();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            Navigator.popUntil(context, ModalRoute.withName('/'));
          },
        ),
        actions: [
          TextButton(
            onPressed: () => print(''),
            child: const Text('幫助', style: TextStyle(color: Colors.grey)),
          )
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(30.0),
        child: SafeArea(
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '歡迎登入',
                  style: Theme.of(context).textTheme.headlineLarge,
                ),
                Center(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: IntlPhoneField(
                            autofocus: true,
                            initialValue: _phoneNumber.completeNumber,
                            decoration: const DealtInputDecoration(
                              label: Text('電話號碼'),
                            ),
                            onChanged: (phone) => _phoneNumber = phone,
                          ),
                        ),
                        _loginMode == _LoginMode.password
                            ? Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: TextFormField(
                                  autofocus: true,
                                  controller: _passwdController,
                                  obscureText: _passwdObscure,
                                  decoration: DealtInputDecoration(
                                    label: const Text('密碼'),
                                    suffixIcon: IconButton(
                                      icon: _passwdObscure
                                          ? const Icon(Icons.visibility)
                                          : const Icon(Icons.visibility_off),
                                      onPressed: () {
                                        setState(
                                          () =>
                                              _passwdObscure = !_passwdObscure,
                                        );
                                      },
                                    ),
                                  ),
                                  onChanged: (String text) {
                                    setState(() {});
                                  },
                                  validator: (String? value) => null,
                                ),
                              )
                            : Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: OtpTextInputField(
                                  onRequestOtp: (startTimerCb) async {
                                    var res = await Api().post(
                                      path: '/api/auth/otp',
                                      payload: {
                                        'phone': {
                                          'country': _phoneNumber.countryCode
                                              .replaceAll(RegExp(r'\D'), ''),
                                          'number': _phoneNumber.number,
                                        },
                                      },
                                    );

                                    if (!res['success']) {
                                      toast.alert('請檢查電話是否以輸入正確');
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
                Container(
                  alignment: Alignment.center,
                  padding: const EdgeInsets.all(8.0),
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(45),
                    ),
                    onPressed: () async {
                      if (_formKey.currentState!.validate()) {
                        var credential = _loginMode == _LoginMode.password
                            ? {'password': _passwdController.text}
                            : {'otp': _otpController.text};
                        var res = await Api().post(
                          path: '/api/auth/login',
                          payload: {
                            'phone': {
                              'country': _phoneNumber.countryCode
                                  .replaceAll(RegExp(r'\D'), ''),
                              'number': _phoneNumber.number,
                            },
                            ...credential,
                          },
                        );

                        if (!res['success']) {
                          toast.alert(res['message']);
                        } else {
                          getIt.get<User>().login(token: res['data']['token']);
                        }
                      }
                    },
                    child: const WhiteText('登入'),
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => setState(() {
                        _loginMode = _loginMode == _LoginMode.password
                            ? _LoginMode.otp
                            : _LoginMode.password;
                      }),
                      style:
                          TextButton.styleFrom(foregroundColor: Colors.black),
                      child: Text(_loginMode.text),
                    ),
                    TextButton(
                      onPressed: () {},
                      style:
                          TextButton.styleFrom(foregroundColor: Colors.black),
                      child: const Text('遇到問題'),
                    )
                  ],
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
