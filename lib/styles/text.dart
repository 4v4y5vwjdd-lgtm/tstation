import 'package:flutter/material.dart';

import 'color.dart';

mixin WhiteTextMixin {
  TextStyle? get style => const TextStyle(color: Colors.white);
}

mixin GreyTextMixin {
  TextStyle? get style => const TextStyle(color: Colors.grey);
}

mixin HintTextMixin {
  TextStyle? get style => TextStyle(color: AppColor.paragraph);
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
  final GlobalKey _textKey = GlobalKey();
  double _textWidth = 0.0;
  double _textHeight = 0.0;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateTextSize();
    });
    super.initState();
  }

  @override
  void didUpdateWidget(UnderlineText oldWidget) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _updateTextSize();
    });
    super.didUpdateWidget(oldWidget);
  }

  /// Get text size for rendering the underline
  void _updateTextSize() {
    final RenderBox? renderBox = _textKey.currentContext?.findRenderObject() as RenderBox?;
    if (renderBox != null && renderBox.hasSize) {
      setState(() {
        _textWidth = renderBox.size.width;
        _textHeight = renderBox.size.height;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Text(
          widget.text,
          key: _textKey,
          style: widget.style,
          textAlign: TextAlign.end,
        ),
        // Underline
        Transform.translate(
          offset: Offset(
            0,
            _textHeight + 0.5,
          ),
          child: Container(
            width: _textWidth,
            height: MediaQuery.of(context).size.width * 0.004,
            color: widget.color,
          ),
        ),
      ],
    );
  }
}
