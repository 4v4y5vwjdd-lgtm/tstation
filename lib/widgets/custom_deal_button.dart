import 'package:flutter/material.dart';

class CustomDealButton extends StatelessWidget {
  final String? text;
  final VoidCallback? onPressed;
  final Color color;
  final bool isOutlined;
  final double fontSize;
  final double height;
  final Widget? child;
  final TextStyle? textStyle;
  final Color? sideColor;

  const CustomDealButton({
    super.key,
     this.text,
    required this.onPressed,
    required this.color,
    this.isOutlined = true,
    this.fontSize = 13,
    this.height = 30,
    this.child,
    this.textStyle,
    this.sideColor,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: ButtonStyle(
        shape: WidgetStateProperty.all(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(5.0)),
        ),
        side: WidgetStateProperty.all(BorderSide(color: sideColor ?? color)),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        backgroundColor: WidgetStateProperty.all(
          isOutlined ? Colors.transparent : color,
        ),
        padding: WidgetStateProperty.all(
          const EdgeInsets.symmetric(horizontal: 10),
        ),
        minimumSize: WidgetStateProperty.all(Size(0, height)),
      ),
      child: child ?? Text(
        text?.toUpperCase() ?? '',
        style: textStyle??TextStyle(
          color: isOutlined ? color : Colors.white,
          fontSize: fontSize,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}