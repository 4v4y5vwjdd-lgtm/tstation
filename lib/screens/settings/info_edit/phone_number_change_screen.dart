import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/country_picker_dialog.dart';

import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../config/definition.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../main.dart';
import '../../../models/user.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../utils/dialog.dart';
import '../../../utils/toast.dart';
import '../security_screen.dart';
import '../../../widgets/screen/otp_input_screen.dart';

class PhoneNumberChangeScreen extends StatefulWidget {
  final VoidCallback? callback;
  const PhoneNumberChangeScreen({super.key, this.callback});

  @override
  State<PhoneNumberChangeScreen> createState() => _PhoneNumberChangeScreenState();
}

class _PhoneNumberChangeScreenState extends State<PhoneNumberChangeScreen> {
  final GlobalKey _formKey = GlobalKey<FormState>();
  final TextEditingController _phoneNumberController = TextEditingController();
  String countryCode = AppLocalization.defaultCountry.dialCode;
  Map<String, dynamic>? errorMsg;
  bool enable = false;
  PhoneNumber? _phoneNumber;
  bool _showSendButton = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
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
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    L10n.of(context)!.enterNewPhone,
                    style: const TextStyle(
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
                    L10n.of(context)!.receiveOTP,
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
                  autofocus: true,
                  initialCountryCode: AppLocalization.defaultCountry.code,
                  controller: _phoneNumberController,
                  pickerDialogStyle: PickerDialogStyle(
                    searchFieldInputDecoration: InputDecoration(
                      labelText: L10n.of(context)!.searchCountry,
                    ),
                  ),
                  languageCode: AppLocalization.currentLanguageCode,
                  invalidNumberMessage: L10n.of(context)!.invalidPhoneNumber,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  countries: AppLocalization.supportedCountries,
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
                              _phoneNumber = phone;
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
              if(_showSendButton)
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: FloatingActionButton.extended(
                    heroTag: null,
                    elevation: 0,
                    highlightElevation: 0,
                    backgroundColor: enable ? AppColor.primary.withOpacity(0.7) : AppColor.primary.withOpacity(0.3),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                    onPressed: enable
                        ? () async {
                      if (!(_formKey.currentState as FormState).validate()) {
                        AppToast.warn(L10n.of(context)!.generalFieldException);
                        return;
                      }
                      setState(() {
                        _showSendButton = false;
                      });

                       await captchaDialog(
                        context: context,
                        onConfirm: () async {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => OtpInputScreen(
                                countryCode: _phoneNumber!.countryCode,
                                number: _phoneNumber!.number,
                                title: L10n.of(context)!.changePhoneNo,
                                successMsg: L10n.of(context)!.phoneUpdated,
                                onCompleted: (pin) async {
                                  try {
                                    var res = await Api().put(
                                      path: '/api/user',
                                      payload: {
                                        'phone': {
                                          'country': countryCode,
                                          'number': _phoneNumber!.number,
                                        },
                                        'otp': pin,
                                      },
                                    );
                                    return res;
                                  } on InternetConnectionException catch (_) {
                                    if (context.mounted) {
                                      showNoInternetDialog(context: context);
                                    }
                                  } finally {
                                    if (context.mounted) context.loaderOverlay.hide();
                                  }
                                  return null;
                                },
                                onSuccess: (res) async {
                                  BuildContext context = navigatorKey.currentContext!;
                                  await GetIt.instance.get<User>().fetchUserData(context).then((value) {
                                    if(widget.callback != null){
                                      widget.callback!();
                                    }else{
                                      if(!context.mounted) return;
                                      Navigator.of(context).pop();
                                      Navigator.of(context).pop();
                                      Navigator.of(context).pushReplacement(
                                        MaterialPageRoute(
                                          builder: (context) => const SecurityScreen(),
                                        ),
                                      );
                                    }
                                  });
                                },
                              ),
                            ),
                          );
                        },
                      );
                      if(mounted){
                        setState(() {
                          _showSendButton = true;
                        });
                      }
                    }
                        : null,
                    label: Text(
                      L10n.of(context)!.sendOtp,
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
    );
  }
}
