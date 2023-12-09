import 'package:flutter/material.dart';

import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../../styles/input_decorations.dart';
import '../../styles/text.dart';
import '../../utils/toast.dart';
import '../../widgets/navigation.dart';

import 'login_screen.dart';
import 'register_screen.dart';

class AuthenticationScreen extends StatefulWidget {
  const AuthenticationScreen({
    super.key,
  });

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
  Map<String, dynamic>? errorMsg = {};

  Future<void> _proceed(PhoneNumber phoneNumber) async {
    Api().post(
      context: context,
      path: '/api/auth/check-registration',
      payload: {'country': phoneNumber.countryCode.replaceAll(RegExp(r'\D'), ''), 'number': phoneNumber.number},
    )?.then((res) {
      if (!mounted) {
        return;
      } else if (!res.success) {
        AppToast.warn(res.message);
        return;
      }

      if (res.data!['is_registered']) {
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (BuildContext context) => LoginScreen(
              phoneNumber: phoneNumber,
            ),
          ),
        );
      } else {
        Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (BuildContext context) => RegisterScreen(
              phoneNumber: _phoneNumber,
            ),
          ),
        );
      }
    }).onError((error, stackTrace) {
      AppToast.alert(L10n.of(context)!.networkError);
    });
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
            child: Text(
              L10n.of(context)!.help,
              style: const TextStyle(color: Colors.grey),
            ),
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
                Text(
                  L10n.of(context)!.welcome,
                  style: const TextStyle(fontSize: 24),
                ),
                const SizedBox(height: 48),
                Center(
                  child: Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: IntlPhoneField(
                          autofocus: true,
                          invalidNumberMessage: L10n.of(context)!.invalidPhoneNumber,
                          initialCountryCode: AppLocalization.defaultCountry.code,
                          decoration: UlDealInputDecoration(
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
                          // countries: AppLocalization.supportedCountries,
                        ),
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: SizedBox(
                              child: Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: FloatingActionButton.extended(
                                  heroTag: null,
                                  elevation: 0,
                                  highlightElevation: 0,
                                  backgroundColor: AppColor.primary.withOpacity(0.7),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                  onPressed: () {
                                    if (_phoneNumber.number.isEmpty) {
                                      setState(() {
                                        errorMsg?['phone'] = L10n.of(context)!.enterPhoneNumber;
                                      });
                                      return;
                                    } else if (!_formKey.currentState!.validate()) {
                                      return;
                                    }

                                    context.loaderOverlay.show();
                                    _proceed(_phoneNumber).then((value) => context.loaderOverlay.hide());
                                  },
                                  label: WhiteText(L10n.of(context)!.proceed),
                                ),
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
