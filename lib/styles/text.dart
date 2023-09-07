import 'package:flutter/material.dart';

import '../config/definition.dart';

mixin WhiteTextMixin {
  TextStyle? get style => const TextStyle(color: Colors.white);
}

mixin GreyTextMixin {
  TextStyle? get style => const TextStyle(color: Colors.grey);
}

mixin HintTextMixin {
  TextStyle? get style => const TextStyle(color: AppColor.hint);
}

class WhiteText = Text with WhiteTextMixin;
class GreyText = Text with GreyTextMixin;
class HintText = Text with HintTextMixin;

class UnderlineText extends StatelessWidget {
  final String text;
  final TextStyle style;
  final Color color;

  const UnderlineText({
    super.key,
    required this.text,
    required this.style,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.transparent,
      child: Stack(
        children: [
          Text(
            text,
            style: style,
          ),
          Positioned(
            top: MediaQuery.of(context).size.height * 0.027,
            left: 0,
            right: 0,
            bottom: 0,
            child: Divider(
              color: color,
              thickness: MediaQuery.of(context).size.height * 0.002,
            ),
          ),
        ],
      ),
    );
  }
}
