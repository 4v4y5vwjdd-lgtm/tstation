import 'package:flutter/material.dart';

import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';

import '../../config/definition.dart';
import '../../styles/input_decorations.dart';
import '../../styles/text.dart';
import '../../utils/toast.dart' as toast;

import '../../widgets/navigation.dart';
import 'login_screen.dart';
import 'register_screen.dart';

class AuthenticationScreen extends StatefulWidget {
  const AuthenticationScreen({super.key});

  @override
  State<AuthenticationScreen> createState() => _AuthenticationScreenState();
}

class _AuthenticationScreenState extends State<AuthenticationScreen> {
  PhoneNumber _phoneNumber = PhoneNumber(
    countryISOCode: AppLocalization.defaultCountry.code,
    countryCode: '+${AppLocalization.defaultCountry.dialCode}',
    number: '',
  );

  final _formKey = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) {
                  return DealAppLayout(index: 0);
                },
              ),
              (route) => false,
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => '',
            child: const Text('幫助', style: TextStyle(color: Colors.grey)),
          )
        ],
      ),
      body: Container(
        padding: const EdgeInsets.all(30.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            scrollDirection: Axis.vertical,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  '歡迎登入',
                  style: TextStyle(fontSize: 24),
                ),
                const SizedBox(height: 48),
                Center(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: IntlPhoneField(
                          autofocus: true,
                          initialCountryCode:
                              AppLocalization.defaultCountry.code,
                          decoration: const UlDealInputDecoration(
                            label: Text('電話號碼'),
                            contentPadding: EdgeInsets.only(bottom: 16.0),
                          ),
                          onChanged: (phone) => _phoneNumber = phone,
                          onCountryChanged: (country) {
                            _phoneNumber = PhoneNumber(
                                countryISOCode: country.code,
                                countryCode: country.dialCode,
                                number: _phoneNumber.number);
                          },
                          countries: AppLocalization.supportedCountries,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(8.0),
                              child: ElevatedButton(
                                onPressed: () {
                                  if (_phoneNumber.number.isEmpty) {
                                    toast.warn('請先輸入電話號碼');
                                    return;
                                  } else if (!_formKey.currentState!
                                      .validate()) {
                                    return;
                                  }

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (BuildContext context) =>
                                          LoginScreen(
                                              phoneNumber: _phoneNumber),
                                    ),
                                  );
                                },
                                child: const WhiteText('登入'),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(8.0),
                              child: ElevatedButton(
                                onPressed: () {
                                  if (_phoneNumber.number.isEmpty) {
                                    toast.warn('請先輸入電話號碼');
                                    return;
                                  } else if (!_formKey.currentState!
                                      .validate()) {
                                    return;
                                  }

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute<void>(
                                      builder: (BuildContext context) =>
                                          RegisterScreen(
                                              phoneNumber: _phoneNumber),
                                    ),
                                  );
                                },
                                child: const WhiteText('注冊'),
                              ),
                            ),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
                const SizedBox(
                  height: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
