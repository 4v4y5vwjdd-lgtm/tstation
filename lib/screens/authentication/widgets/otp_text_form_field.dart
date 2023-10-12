import 'dart:async';

import 'package:flutter/material.dart';

import '../../../styles/color.dart';

/// A `TextFormField` with a button to request a OTP
class OtpTextInputField extends StatefulWidget {
  const OtpTextInputField({
    super.key,
    required this.onRequestOtp,
    this.controller,
    this.retryTime = 30,
    required this.enabled,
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
  final bool enabled;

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
      enabled: widget.enabled,
      keyboardType: TextInputType.number,
      controller: widget.controller,
      validator: (value) => value == '' ? '必須填寫' : null,
      decoration: InputDecoration(
        floatingLabelBehavior: FloatingLabelBehavior.always,
        labelText: '驗證碼',
        labelStyle: TextStyle(
          color: widget.enabled ? AppColor.theme : AppColor.theme.withOpacity(0.5),
          fontSize: 16,
        ),
        suffixIcon: TextButton(
          onPressed: widget.enabled
              ? () async {
                  if (_isTimerActivated()) {
                    return;
                  }
                  widget.onRequestOtp(_startTimer);
                }
              : null,
          style: const ButtonStyle(splashFactory: NoSplash.splashFactory),
          child: _isTimerActivated()
              ? Text(
                  '發送驗證碼（${widget.retryTime - _timer!.tick}）',
                  style: const TextStyle(
                    color: AppColor.disabled,
                    fontSize: 14,
                  ),
                )
              : const Text(
                  '發送驗證碼',
                  style: TextStyle(
                    fontSize: 14,
                  ),
                ),
        ),
      ),
    );
  }
}
