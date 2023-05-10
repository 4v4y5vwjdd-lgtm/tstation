import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';

import '../../config/definition.dart';
import '../../models/user.dart';
import '../../services/api.dart';
import '../../styles/input_decoration.dart';
import '../../styles/text.dart';
import '../../utils/toast.dart' as toast;
import './widgets/otp_text_form_field.dart';
import './widgets/terms_form_field.dart';

GetIt getIt = GetIt.instance;

class RegisterScreen extends StatefulWidget {
  final PhoneNumber phoneNumber;

  const RegisterScreen({super.key, required this.phoneNumber});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  late PhoneNumber _phoneNumber;
  late TextEditingController _otpController;

  @override
  void initState() {
    _phoneNumber = widget.phoneNumber;
    _otpController = TextEditingController();
    super.initState();
  }

  @override
  void dispose() {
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
      body: SafeArea(
        child: SingleChildScrollView(
          scrollDirection: Axis.vertical,
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '新用戶註冊',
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
                            countries: AppLocalization.supportCtryCodes,
                          ),
                        ),
                        Padding(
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

                                if (!res.success) {
                                  toast.alert('請檢查電話是否以輸入正確');
                                } else {
                                  startTimerCb();
                                }
                              },
                              controller: _otpController,
                            )),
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
                        if (!_formKey.currentState!.validate()) return;

                        var res = await Api().post(
                          path: '/api/auth/register',
                          payload: {
                            'phone': {
                              'country': _phoneNumber.countryCode
                                  .replaceAll(RegExp(r'\D'), ''),
                              'number': _phoneNumber.number
                            },
                            'otp': _otpController.text,
                          },
                        );

                        if (!res.success) {
                          toast.alert(res.message);
                        } else {
                          getIt.get<User>().login(token: res.data!['token']);
                        }
                      },
                      child: const WhiteText('註冊')),
                ),
                const SizedBox(height: 5),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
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
