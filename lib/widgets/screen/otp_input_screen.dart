import 'dart:async';

import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:pinput/pinput.dart';

import '../../config/package.dart';
import '../../exceptions/no_internet_exception.dart';
import '../../l10n/l10n.dart';
import '../../models/user.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../../utils/dialog.dart';
import '../../utils/toast.dart';

class OtpInputScreen extends StatefulWidget {
  final String countryCode;
  final String number;
  final Future<DealResponse?> Function(String pin)? onCompleted;
  final Function(DealResponse res)? onSuccess;
  final String? title;
  final String? successMsg;
  const OtpInputScreen({
    super.key,
    this.onCompleted,
    this.onSuccess,
    this.title,
    this.successMsg,
    required this.countryCode,
    required this.number,
  });

  @override
  State<OtpInputScreen> createState() => _OtpInputScreenState();
}

class _OtpInputScreenState extends State<OtpInputScreen> {
  Map<String, dynamic>? errorMsg;
  Timer? _timer;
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
  void _startTimer() async {
    bool success = await User.getOtp(
      countryCode: widget.countryCode,
      number: widget.number,
    );
    if (!success) return;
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
          L10n.of(context)!.otp,
          style: const TextStyle(
            fontSize: 18.0,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        mainAxisSize: MainAxisSize.max,
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Column(
            children: [
              if (widget.title != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 5.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        widget.title!,
                        style: const TextStyle(fontSize: 25),
                      ),
                    ],
                  ),
                ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    L10n.of(context)!.enterOtp,
                    style: TextStyle(fontSize: 16, color: AppColor.paragraph),
                  ),
                ],
              ),
            ],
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
                      return L10n.of(context)!.incorrectOtp;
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
                                    style: TextStyle(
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
                        //listenForMultipleSmsOnAndroid: true,
                        //androidSmsAutofillMethod: AndroidSmsAutofillMethod.smsUserConsentApi,
                        forceErrorState: !validate,
                        length: 6,
                        defaultPinTheme: defaultPinTheme,
                        focusedPinTheme: focusedPinTheme,
                        submittedPinTheme: submittedPinTheme,
                        errorPinTheme: errorPinTheme,
                        onCompleted: (value) async {
                          DealResponse? res;
                          try {
                            res = await widget.onCompleted?.call(value);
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
                                AppToast.success(widget.successMsg ?? res!.message);
                                widget.onSuccess?.call(res!);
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
            height: 70,
          ),
          Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    L10n.of(context)!.didNotReceive,
                    style: TextStyle(fontSize: 14, color: AppColor.paragraph),
                  ),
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
                    style: TextButton.styleFrom(
                      minimumSize: const Size(0, 0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: _isTimerActivated()
                        ? Text(
                            '${L10n.of(context)!.resend}(${30 - _timer!.tick})',
                            style: TextStyle(
                              color: AppColor.paragraph.withOpacity(0.4),
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                            ),
                          )
                        : Text(
                            L10n.of(context)!.sendOtp,
                            style: TextStyle(
                              fontSize: 14,
                              color: !_isTimerActivated() ? AppColor.primary : AppColor.paragraph.withOpacity(0.4),
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                  ),
                ],
              )
            ],
          ),
        ],
      ),
    );
  }
}
