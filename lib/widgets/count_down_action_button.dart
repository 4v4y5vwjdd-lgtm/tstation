import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../styles/color.dart';
import 'custom_deal_button.dart';

class CountdownActionButton extends StatefulWidget {
  final VoidCallback? onFinished;
  final int endMs;
  final String finishedText;
  final Function()? onPressed;

  const CountdownActionButton(
      {super.key,
      this.onFinished,
      required this.endMs, this.onPressed, required this.finishedText});

  @override
  State<CountdownActionButton> createState() => _CountdownActionButtonState();
}

class _CountdownActionButtonState extends State<CountdownActionButton> {
  Timer? _timer;
  late int _endTime;
  bool _canFinish = false;
  String _timeString = '';

  @override
  void initState() {
    super.initState();
    _updateStatus();
    _endTime = widget.endMs;
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      final now = DateTime.now().millisecondsSinceEpoch;
      if (now >= _endTime) {
        setState(() {
          _canFinish = true;
          _timer?.cancel();
        });
        if (widget.onFinished != null) widget.onFinished!();
      } else {
        final remaining = Duration(milliseconds: _endTime - now);
        setState(() {
          _canFinish = false;
          _timeString = "${remaining.inMinutes.toString().padLeft(2, '0')}:${(remaining.inSeconds % 60).toString().padLeft(2, '0')}";
        });
      }
    });
  }

  // 当外部传入的 endMs 发生变化时，重新启动计时器
  @override
  void didUpdateWidget(covariant CountdownActionButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.endMs != widget.endMs) {
      _timer?.cancel();
      _updateStatus();
      _startTimer();
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _updateStatus() {
    final now = DateTime.now().millisecondsSinceEpoch;
    if (now >= widget.endMs) {
      _canFinish = true;
      _timer?.cancel();
    } else {
      _canFinish = false;
      final remaining = Duration(milliseconds: widget.endMs - now);
      // 格式化：保持 00:00 格式
      _timeString = "${remaining.inMinutes.toString().padLeft(2, '0')}:${(remaining.inSeconds % 60).toString().padLeft(2, '0')}";
    }
  }

  @override
  Widget build(BuildContext context) {
    return CustomDealButton(
      text: _canFinish ? widget.finishedText : _timeString,
      color: _canFinish ? AppColor.primary : AppColor.paragraph.withValues(alpha: 0.5),
      onPressed: _canFinish ? widget.onPressed : null,
      isOutlined: false,
    );
  }
}