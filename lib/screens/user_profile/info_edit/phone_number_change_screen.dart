import 'package:flutter/material.dart';

import 'package:intl_phone_field/intl_phone_field.dart';

import '../../../config/definition.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart' as toast;
import '../../authentication/widgets/otp_text_form_field.dart';

class PhoneNumberChangeScreen extends StatefulWidget {
  const PhoneNumberChangeScreen({super.key});

  @override
  State<PhoneNumberChangeScreen> createState() => _PhoneNumberChangeScreenState();
}

class _PhoneNumberChangeScreenState extends State<PhoneNumberChangeScreen> {
  final GlobalKey _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  String countryCode = '';
  bool isValid = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: const Text(
          '更改電話號碼',
          style: TextStyle(fontSize: 18.0, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '電話號碼',
                  style: TextStyle(
                    color: AppColor.theme,
                    fontSize: 12,
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: IntlPhoneField(
                    invalidNumberMessage: '電話號碼錯誤',
                    initialCountryCode: 'HK',
                    controller: _phoneNumberController,
                    onChanged: (phone) async {
                      setState(() {
                        countryCode = phone.countryCode.substring(1);
                        isValid = false;
                      });
                      try {
                        phone.isValidNumber();
                        var res = await Api().post(
                          path: '/api/user/phone',
                          payload: {
                            'phone': {
                              'country': countryCode,
                              'number': _phoneNumberController.text,
                            },
                          },
                        );
                        if (res.success) {
                          setState(() {
                            isValid = true;
                          });
                        } else {
                          if (res.message == 'Duplicate phone number') {
                            toast.alert('該電話號碼已被使用');
                          }
                        }
                      } catch (_) {}
                    },
                    countries: AppLocalization.supportedCountries,
                  ),
                ),
                const SizedBox(
                  height: 12,
                ),
                GestureDetector(
                  onTap: isValid
                      ? null
                      : () {
                          toast.warn('請輸入正確的電話號碼');
                        },
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width,
                    child: OtpTextInputField(
                      controller: _otpController,
                      enabled: isValid,
                      onRequestOtp: (startTimerCb) async {
                        closeKeyboard();
                        var res = await Api().post(
                          path: '/api/auth/otp',
                          payload: {
                            'phone': {
                              'country': countryCode,
                              'number': _phoneNumberController.text,
                            },
                          },
                        );

                        if (!res.success) {
                          toast.alert('請檢查電話是否已輸入正確');
                        } else {
                          startTimerCb();
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(
                  height: 40,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: FloatingActionButton.extended(
                    heroTag: null,
                    elevation: 0,
                    backgroundColor: AppColor.primary.withOpacity(0.7),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                    onPressed: () async {
                      closeKeyboard();
                      if (!(_formKey.currentState as FormState).validate()) {
                        toast.warn('請輸入資料');
                        return;
                      }
                      var res = await Api().put(
                        path: '/api/user',
                        payload: {
                          'phone': {
                            'country': countryCode,
                            'number': _phoneNumberController.text,
                          },
                          'otp': _otpController.text,
                        },
                        headers: Api().defaultHeaders,
                      );
                      if (!res.success) {
                        toast.alert(res.message);
                      } else {
                        toast.success('已更新電話號碼');
                        if (context.mounted) {
                          Navigator.of(context).popUntil(
                            (route) => route.isFirst,
                          );
                        }
                      }
                    },
                    label: const Text(
                      '保存更改',
                      style: TextStyle(
                        color: Colors.white,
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
