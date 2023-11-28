import 'dart:async';

import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../styles/color.dart';

/// A `TextFormField` with a button to request a OTP
class OtpTextInputField extends StatefulWidget {
  const OtpTextInputField({
    super.key,
    required this.onRequestOtp,
    this.controller,
    this.retryTime = 30,
    this.errorMsg,
    this.onChange,
    required this.isRequesting,
    required this.enable,
  });

  /// A callback function that will be invoked when user press the request OTP button.
  ///
  /// A [startTimerCb] callback function will be passed in as a parameter.
  /// Invoke it when the 'retry timer' should start.
  final Function(VoidCallback startTimerCb) onRequestOtp;

  /// Time window between each OTP request.
  ///
  /// Set to 0 to disable the time restriction between each request.
  final int retryTime;
  final TextEditingController? controller;
  final String? errorMsg;
  final void Function()? onChange;
  final bool isRequesting;
  final bool enable;

  @override
  State<OtpTextInputField> createState() => _OtpTextInputFieldState();
}

class _OtpTextInputFieldState extends State<OtpTextInputField> {
  /// user OTP input
  String? get userInput => widget.controller?.text;

  Timer? _timer;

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
        setState(() => _timer!.tick > widget.retryTime ? timer.cancel() : null);
      },
    );
  }

  bool _isTimerActivated() {
    return _timer != null && _timer!.isActive;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      keyboardType: TextInputType.number,
      controller: widget.controller,
      enabled: widget.enable,
      validator: (value) => value == '' ? L10n.of(context)!.required : null,
      onChanged: (value) {
        widget.onChange?.call();
      },
      decoration: InputDecoration(
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelText: L10n.of(context)!.otp,
        labelStyle: TextStyle(
          color: AppColor.theme,
          fontSize: 16,
        ),
        errorText: widget.errorMsg,
        suffixIcon: TextButton(
          onPressed: () async {
            if (_isTimerActivated()) {
              return;
            }
            widget.onRequestOtp(_startTimer);
          },
          // style: const ButtonStyle(splashFactory: NoSplash.splashFactory),
          child: _isTimerActivated()
              ? Text(
                  '${L10n.of(context)!.sendOtp}（${widget.retryTime - _timer!.tick}）',
                  style: const TextStyle(
                    color: AppColor.disabled,
                    fontSize: 14,
                  ),
                )
              : Text(
                  L10n.of(context)!.sendOtp,
                  style: TextStyle(
                    fontSize: 14,
                    color: widget.enable ? AppColor.primary : AppColor.disabled,
                  ),
                ),
        ),
      ),
    );
  }
}
