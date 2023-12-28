import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:pinput/pinput.dart';

import '../../exceptions/no_internet_exception.dart';
import '../../l10n/l10n.dart';
import '../../models/user.dart';
import '../../screens/user_profile/settings/security_screen.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../../utils/dialog.dart';
import '../../utils/toast.dart';

class OtpInputScreen extends StatefulWidget {
  final String countryCode;
  final String number;
  const OtpInputScreen({
    super.key,
    required this.countryCode,
    required this.number,
  });

  @override
  State<OtpInputScreen> createState() => _OtpInputScreenState();
}

class _OtpInputScreenState extends State<OtpInputScreen> {
  Map<String, dynamic>? errorMsg;
  Timer? _timer;
  final User _user = GetIt.instance.get<User>();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<FormFieldState> _fieldKey = GlobalKey<FormFieldState>();
  bool validate = true;

  @override
  void initState() {
    _startTimer();
    super.initState();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Starts the "retry timer" count down
  void _startTimer() {
    _timer = Timer.periodic(
      const Duration(seconds: 1),
      (Timer timer) {
        setState(() => _timer!.tick > 30 ? timer.cancel() : null);
      },
    );
  }

  bool _isTimerActivated() {
    return _timer != null && _timer!.isActive;
  }

  @override
  Widget build(BuildContext context) {
    final defaultPinTheme = PinTheme(
      width: 45,
      height: 45,
      textStyle: const TextStyle(
        fontSize: 18,
        color: Colors.black,
        fontWeight: FontWeight.w400,
      ),
      decoration: BoxDecoration(
        border: Border.all(
          color: AppColor.paragraph.withOpacity(0.5),
          width: 0.5,
        ),
        borderRadius: BorderRadius.circular(5),
      ),
    );

    final focusedPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(
        color: AppColor.primary.withOpacity(0.7),
      ),
      borderRadius: BorderRadius.circular(8),
    );

    final submittedPinTheme = defaultPinTheme.copyWith(
      decoration: defaultPinTheme.decoration!.copyWith(
        color: AppColor.primary.withOpacity(0.1),
      ),
    );
    final errorPinTheme = defaultPinTheme.copyDecorationWith(
      border: Border.all(
        color: AppColor.error.withOpacity(0.7),
      ),
      borderRadius: BorderRadius.circular(8),
    );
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
          L10n.of(context)!.otp,
          style: const TextStyle(
            fontSize: 18.0,
            color: Colors.white,
          ),
        ),
      ),
      body: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '輸入驗證碼',
                style: TextStyle(fontSize: 20),
              ),
            ],
          ),
          const SizedBox(
            height: 10,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.always,
                child: FormField(
                  key: _fieldKey,
                  validator: (value) {
                    if (value == false) {
                      return '驗證碼錯誤';
                    }
                    return null;
                  },
                  builder: (FormFieldState<bool> field) => SizedBox(
                    width: MediaQuery.of(context).size.width,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        isCollapsed: true,
                        border: InputBorder.none,
                        errorBorder: InputBorder.none,
                        error: !validate
                            ? Padding(
                                padding: const EdgeInsets.only(top: 10.0),
                                child: Center(
                                  child: Text(
                                    field.errorText ?? '',
                                    style: const TextStyle(
                                      color: AppColor.error,
                                      fontWeight: FontWeight.w500,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              )
                            : null,
                      ),
                      child: Pinput(
                        autofocus: true,
                        androidSmsAutofillMethod: AndroidSmsAutofillMethod.smsUserConsentApi,
                        forceErrorState: !validate,
                        length: 6,
                        defaultPinTheme: defaultPinTheme,
                        focusedPinTheme: focusedPinTheme,
                        submittedPinTheme: submittedPinTheme,
                        errorPinTheme: errorPinTheme,
                        onCompleted: (value) async {
                          try {
                            var res = await Api().put(
                              path: '/api/user',
                              payload: {
                                'phone': {
                                  'country': widget.countryCode,
                                  'number': widget.number,
                                },
                                'otp': value,
                              },
                            );
                            if (!(res?.success ?? false)) {
                              setState(() {
                                validate = false;
                                field.didChange(false);
                              });
                            } else {
                              if (context.mounted) {
                                setState(() {
                                  validate = true;
                                  field.didChange(true);
                                });
                                AppToast.success(L10n.of(context)!.phoneUpdated);
                                await _user.fetchUserData(context).then((value) {
                                  Navigator.of(context).pop();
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
                        showCursor: true,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(
            height: 50,
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('沒有收到驗證碼?'),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextButton(
                onPressed: () async {
                  if (_isTimerActivated()) {
                    return;
                  }
                  _startTimer();
                },
                // style: const ButtonStyle(splashFactory: NoSplash.splashFactory),
                child: _isTimerActivated()
                    ? Text(
                        '${L10n.of(context)!.sendOtp}(${30 - _timer!.tick})',
                        style: const TextStyle(
                          color: AppColor.disabled,
                          fontSize: 14,
                        ),
                      )
                    : Text(
                        L10n.of(context)!.sendOtp,
                        style: TextStyle(
                          fontSize: 14,
                          color: !_isTimerActivated() ? AppColor.primary : AppColor.disabled,
                        ),
                      ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
