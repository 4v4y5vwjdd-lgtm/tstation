import 'package:flutter/material.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';

import 'package:intl_phone_field/intl_phone_field.dart';

import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../../../widgets/screen/otp_input_screen.dart';

class PhoneNumberChangeScreen extends StatefulWidget {
  const PhoneNumberChangeScreen({super.key});

  @override
  State<PhoneNumberChangeScreen> createState() => _PhoneNumberChangeScreenState();
}

class _PhoneNumberChangeScreenState extends State<PhoneNumberChangeScreen> {
  final GlobalKey _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneNumberController = TextEditingController();
  String countryCode = AppLocalization.defaultCountry.dialCode;
  Map<String, dynamic>? errorMsg;
  bool isRequesting = false;
  bool enable = false;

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
        title: Text(
          L10n.of(context)!.changePhoneNo,
          style: const TextStyle(
            fontSize: 18.0,
            color: Colors.white,
          ),
        ),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '請輸入新電話號碼',
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 25,
                        ),
                      ),
                    ],
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        '您將會收到6位數字的驗證碼',
                        style: TextStyle(
                          color: AppColor.paragraph,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(
                    height: 50,
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width,
                    child: IntlPhoneField(
                      initialCountryCode: AppLocalization.defaultCountry.code,
                      controller: _phoneNumberController,
                      pickerDialogStyle: PickerDialogStyle(
                        searchFieldInputDecoration: InputDecoration(
                          labelText: L10n.of(context)!.searchCountry,
                        ),
                      ),
                      invalidNumberMessage: L10n.of(context)!.invalidPhoneNumber,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      onChanged: (phone) async {
                        setState(() {
                          countryCode = phone.countryCode.substring(1);
                          errorMsg?['phone_'] = null;
                          errorMsg?['phone.number'] = null;
                        });
                        try {
                          if (phone.isValidNumber()) {
                            await Api().post(
                              path: '/api/user/phone',
                              payload: {
                                'phone': {
                                  'country': countryCode,
                                  'number': phone.number,
                                }
                              },
                            )?.then((res) {
                              if (res.success) {
                                setState(() {
                                  enable = true;
                                });
                              } else {
                                setState(() {
                                  errorMsg ??= {};
                                  errorMsg?['phone.number'] = res.message;
                                  enable = false;
                                });
                              }
                            });
                          }
                        } catch (_) {
                          setState(() {
                            enable = false;
                          });
                        }
                      },
                      decoration: InputDecoration(
                        errorText: errorMsg?['phone_'] ?? errorMsg?['phone.number'],
                      ),
                    ),
                  ),
                  const SizedBox(
                    height: 50,
                  ),
                  SizedBox(
                    width: MediaQuery.of(context).size.width,
                    child: FloatingActionButton.extended(
                      heroTag: null,
                      elevation: 0,
                      highlightElevation: 0,
                      backgroundColor: AppColor.primary.withOpacity(0.7),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      onPressed: () async {
                        if (!(_formKey.currentState as FormState).validate()) {
                          AppToast.warn(L10n.of(context)!.generalFieldException);
                          return;
                        }
                        captchaDialog(
                          context: context,
                          onConfirm: () async {
                            var res = await Api().post(
                              path: '/api/auth/otp',
                              payload: {
                                'phone': {
                                  'country': countryCode,
                                  'number': _phoneNumberController.text,
                                },
                              },
                            );

                            if (!(res?.success ?? false)) {
                              setState(() {
                                errorMsg = formatErrorMap(res?.validationErrors());
                              });
                            } else {
                              if (!context.mounted) return;
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => OtpInputScreen(
                                    countryCode: countryCode,
                                    number: _phoneNumberController.text,
                                  ),
                                ),
                              );
                            }
                          },
                        );
                      },
                      label: Text(
                        L10n.of(context)!.sendOtp,
                        style: const TextStyle(
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.1,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
