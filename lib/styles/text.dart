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

class UnderlineText extends StatefulWidget {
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
  State<UnderlineText> createState() => _UnderlineTextState();
}

class _UnderlineTextState extends State<UnderlineText> {
  final _textKey = GlobalKey();

  Map<String, double> _getTextSize(GlobalKey key) {
    final RenderBox? renderBox = key.currentContext?.findRenderObject() as RenderBox?;
    return {
      'width': renderBox?.size.width ?? 0.0,
      'height': renderBox?.size.height ?? 0.0,
    };
  }

  @override
  void initState() {
    // Calculate height and width after the widget is fully rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
<<<<<<< Updated upstream
      _getTextSize(_textKey);
      setState(() {});
=======
      if (mounted) {
        setState(() {
          _getTextSize(_textKey);
        });
      }
>>>>>>> Stashed changes
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Text(
          widget.text,
          key: _textKey,
          style: widget.style,
        ),
        // Underline
        Transform.translate(
          offset: Offset(
            0,
            _getTextSize(_textKey)['height']! + 0.5,
          ),
          child: Container(
            width: _getTextSize(_textKey)['width']!,
            height: MediaQuery.of(context).size.width * 0.004,
            color: widget.color,
          ),
        ),
      ],
    );
  }
}
