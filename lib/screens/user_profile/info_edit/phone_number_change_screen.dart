import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';

import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../config/definition.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/user.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/toast.dart';
import '../../authentication/widgets/otp_text_form_field.dart';
import '../settings/security_screen.dart';

GetIt _getIt = GetIt.instance;

class PhoneNumberChangeScreen extends StatefulWidget {
  const PhoneNumberChangeScreen({super.key});

  @override
  State<PhoneNumberChangeScreen> createState() => _PhoneNumberChangeScreenState();
}

class _PhoneNumberChangeScreenState extends State<PhoneNumberChangeScreen> {
  final GlobalKey _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneNumberController = TextEditingController();
  final TextEditingController _otpController = TextEditingController();
  String countryCode = AppLocalization.defaultCountry.dialCode;
  Map<String, dynamic>? errorMsg;
  bool isRequesting = false;
  bool enable = false;
  final User _user = _getIt.get<User>();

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
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  L10n.of(context)!.phoneNumber,
                  style: TextStyle(
                    color: AppColor.theme,
                    fontSize: 12,
                  ),
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: IntlPhoneField(
                    initialCountryCode: 'HK',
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
                            context: context,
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
                    countries: AppLocalization.supportedCountries,
                  ),
                ),
                const SizedBox(
                  height: 12,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: OtpTextInputField(
                    enable: enable,
                    isRequesting: isRequesting,
                    controller: _otpController,
                    errorMsg: errorMsg?['otp'],
                    onChange: () {
                      setState(() {
                        errorMsg?['otp'] = null;
                      });
                    },
                    onRequestOtp: (startTimerCb) async {
                      closeKeyboard();
                      setState(() {
                        isRequesting = true;
                      });
                      try {
                        var res = await Api().post(
                          context: context,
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
                            isRequesting = false;
                            errorMsg = formatErrorMap(res?.validationErrors());
                          });
                        } else {
                          startTimerCb();
                        }
                      } on InternetConnectionException catch (_) {
                        if (context.mounted) {
                          showNoInternetDialog(context: context);
                          setState(() {
                            isRequesting = false;
                          });
                        }
                      }
                    },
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
                    highlightElevation: 0,
                    backgroundColor: AppColor.primary.withOpacity(0.7),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                    onPressed: () async {
                      closeKeyboard();
                      if (!(_formKey.currentState as FormState).validate()) {
                        AppToast.warn(L10n.of(context)!.generalFieldException);
                        return;
                      }
                      context.loaderOverlay.show();
                      try {
                        var res = await Api().put(
                          context: context,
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
                        if (!(res?.success ?? false)) {
                          setState(() {
                            errorMsg = formatErrorMap(res?.validationErrors());
                          });
                        } else {
                          if (context.mounted) {
                            AppToast.success(L10n.of(context)!.phoneUpdated);
                            await _user.fetchUserData(context).then((value) {
                              Navigator.of(context).pop();
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (context) => const SecurityScreen(),
                                ),
                              );
                            });
                          }
                        }
                      } on InternetConnectionException catch (_) {
                        if (context.mounted) {
                          showNoInternetDialog(context: context);
                        }
                      } finally {
                        if (context.mounted) context.loaderOverlay.hide();
                      }
                    },
                    label: Text(
                      L10n.of(context)!.save,
                      style: const TextStyle(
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
