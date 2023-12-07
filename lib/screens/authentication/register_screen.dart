import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:intl_phone_field/phone_number.dart';

import '../../l10n/l10n.dart';
import '../../models/user.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../../styles/input_decorations.dart';
import '../../styles/text.dart';
import '../../utils/misc.dart';
import '../../utils/toast.dart';

import 'register_pwd_screen.dart';
import 'widgets/otp_text_form_field.dart';
import 'widgets/terms_form_field.dart';

GetIt getIt = GetIt.instance;

class RegisterScreen extends StatefulWidget {
  final PhoneNumber phoneNumber;
  const RegisterScreen({
    super.key,
    required this.phoneNumber,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();

  late PhoneNumber _phoneNumber;
  late final TextEditingController _otpController = TextEditingController();

  Map<String, dynamic>? errorMsg;
  bool isRequesting = false;

  @override
  void initState() {
    _phoneNumber = widget.phoneNumber;
    super.initState();
  }

  @override
  void dispose() {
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
            onPressed: () => '',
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
                L10n.of(context)!.newAccReg,
                style: const TextStyle(fontSize: 24),
              ),
              const SizedBox(height: 48),
              Center(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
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
                      Padding(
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
                              context: context,
                              path: '/api/auth/otp',
                              payload: {
                                'phone': {
                                  'country': _phoneNumber.countryCode.replaceAll(RegExp(r'\D'), ''),
                                  'number': _phoneNumber.number,
                                },
                              },
                            );

                            if (!(res?.success ?? false)) {
                              setState(() {
                                isRequesting = false;
                              });
                              AppToast.alert(res?.message ?? '');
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
                          onPressed: () async {
                            if (!_formKey.currentState!.validate()) return;
                            closeKeyboard();

                            var res = await Api().post(
                              context: context,
                              path: '/api/auth/register',
                              payload: {
                                'phone': {
                                  'country': _phoneNumber.countryCode.replaceAll(RegExp(r'\D'), ''),
                                  'number': _phoneNumber.number
                                },
                                'otp': _otpController.text,
                              },
                            );

                            if (!(res?.success ?? false)) {
                              setState(() {
                                errorMsg = formatErrorMap(res?.validationErrors());
                              });
                            } else {
                              getIt.get<User>().login(token: res!.data!['token']);

                              if (context.mounted) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) {
                                      return const RegisterPwdScreen();
                                    },
                                  ),
                                );
                              }
                            }
                          },
                          label: WhiteText(L10n.of(context)!.register),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed: () {},
                    style: TextButton.styleFrom(foregroundColor: Colors.black),
                    child: Text(L10n.of(context)!.encounteredProblem),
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
