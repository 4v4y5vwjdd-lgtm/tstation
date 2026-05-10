import 'package:flutter/material.dart';

import '../../styles/color.dart';

class AppTag extends StatelessWidget {
  final String text;
  final Color? bgColor;
  final Color? textColor;
  final double? fontSize;

  const AppTag({super.key, required this.text, this.bgColor, this.textColor, this.fontSize});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: bgColor ?? Color(0xFFE6F0FF), //
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        text,
        style:  TextStyle(
          color: textColor ?? Colors.black,
          fontSize: fontSize ?? 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}