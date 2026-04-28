import 'dart:async';
import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../styles/color.dart';
import 'time_manager.dart';

class PriceHikeTimer extends StatefulWidget {
  final DateTime targetDate;
  final VoidCallback onFinished;
  final double scale;
  final String planName;
  final String futurePrice;

  const PriceHikeTimer(
      {super.key,
      required this.targetDate,
      required this.onFinished,
      required this.planName,
      required this.futurePrice,
      this.scale = 1});

  @override
  State<PriceHikeTimer> createState() => _PriceHikeTimerState();
}

class _PriceHikeTimerState extends State<PriceHikeTimer> {
  Timer? _timer;
  Duration _diff = Duration.zero;

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      final now = TimeManager.now;
      final diff = widget.targetDate.difference(now);
      if (diff.isNegative) {
        timer.cancel();
        widget.onFinished();
      } else {
        if (mounted) setState(() => _diff = diff);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_diff.isNegative) return const SizedBox.shrink();
    final double scale = widget.scale;
    String h = _diff.inHours.toString().padLeft(2, '0');
    String m = (_diff.inMinutes % 60).toString().padLeft(2, '0');
    String s = (_diff.inSeconds % 60).toString().padLeft(2, '0');
    String ms = (_diff.inMilliseconds % 1000 ~/ 10).toString().padLeft(2, '0');

    return Container(
      padding:  EdgeInsets.symmetric(horizontal: 8 * scale, vertical: 4 * scale),
      decoration: BoxDecoration(
        color: const Color(0xFFFDEEF1),
        borderRadius: BorderRadius.circular(6 * scale),
        // border: Border.all(color: Colors.orange.shade200, width: 0.5),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [

          Text(
            '${widget.planName} ',
            style: TextStyle(
              fontSize: 11 * scale,
              color: AppColor.secondary,
              fontWeight: FontWeight.w500,
            ),
          ),

          /*Icon(Icons.bolt, size: 12 * scale, color:  Color(0xFFE94C6E)),
           SizedBox(width: 4 * scale),*/
          _text(h), _dot(), _text(m), _dot(), _text(s),
           SizedBox(width: 2 * scale),
          Text(
            '.$ms',
            style: TextStyle(
              fontSize: 10 * scale,
              color: AppColor.secondary,
              fontFeatures: const [FontFeature.tabularFigures()],
              fontWeight: FontWeight.bold,
            ),
          ),
          Text(
            ' ${L10n.of(context)!.afterAddTo} ${widget.futurePrice}',
            style: TextStyle(
              fontSize: 11 * scale,
              color: AppColor.secondary,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _text(String val) => Text(
    val,
    style: TextStyle(
      fontSize: 11 * widget.scale,
      fontWeight: FontWeight.bold,
      color: AppColor.secondary,
      fontFeatures: const [FontFeature.tabularFigures()],
    ),
  );

  Widget _dot() => Text(':', style: TextStyle(fontSize: 11 * widget.scale, color: Colors.orange.shade900, fontWeight: FontWeight.bold));
}