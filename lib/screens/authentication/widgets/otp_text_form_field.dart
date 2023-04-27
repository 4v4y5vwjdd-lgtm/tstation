import 'dart:async';

import 'package:flutter/material.dart';

import '../../../config/definition.dart' as def;
import '../../../styles/input_decoration.dart';

/// A `TextFormField` with a button to request a OTP
class OtpTextInputField extends StatefulWidget {
  /// A callback function that will be invoked when user press the request OTP button.
  ///
  /// A [startTimerCb] callback function will be passed in as a parameter.
  /// Invoke when the 'retry timer' should start.
  final Function(VoidCallback startTimerCb) onRequestOtp;

  /// Time window between each OTP request.
  ///
  /// Set to 0 to disable the time restriction between each request.
  final int retryTime;

  final TextEditingController? controller;

  const OtpTextInputField({
    super.key,
    required this.onRequestOtp,
    this.controller,
    this.retryTime = 30,
  });

  @override
  State<OtpTextInputField> createState() => _OtpTextInputFieldState();
}

class _OtpTextInputFieldState extends State<OtpTextInputField> {
  Timer? _timer;

  /// user OTP input
  String? get userInput => widget.controller?.text;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  /// Starts the 'retry timer' count down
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
      controller: widget.controller,
      validator: (value) => value == '' ? '必填' : null,
      decoration: DealtInputDecoration(
        label: Text('驗證碼'),
        suffixIcon: TextButton(
          onPressed: () async {
            if (_isTimerActivated()) {
              return;
            }
            widget.onRequestOtp(_startTimer);
          },
          style: const ButtonStyle(splashFactory: NoSplash.splashFactory),
          child: _isTimerActivated()
              ? Text(
                  '發送驗證碼（${widget.retryTime - _timer!.tick}）',
                  style: const TextStyle(color: def.AppColor.disabled),
                )
              : Text('發送驗證碼'),
        ),
      ),
    );
  }
}
