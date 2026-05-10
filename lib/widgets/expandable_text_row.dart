import 'package:flutter/material.dart';

import '../styles/color.dart';

class ExpandableTextRow extends StatefulWidget {
  final IconData icon;
  final Color iconColor;
  final String text;
  final Color textColor;
  final String? label; // 可选前缀，如「特殊要求」

  const ExpandableTextRow({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.text,
    required this.textColor,
    this.label,
  });

  @override
  State<ExpandableTextRow> createState() => _ExpandableTextRowState();
}
class _ExpandableTextRowState extends State<ExpandableTextRow>
    with TickerProviderStateMixin {
  bool _expanded = false;
  bool _overflow = false;

  @override
  Widget build(BuildContext context) {
    final textStyle = TextStyle(
      fontSize: 16,
      color: widget.textColor,
    );
    final displayText = widget.label != null
        ? '${widget.label}: ${widget.text}'
        : widget.text;
    return LayoutBuilder(builder: (context, constraints){
      final textPainter = TextPainter(
        text: TextSpan(text: displayText, style: textStyle),
        maxLines: 1,
        textDirection: TextDirection.ltr,
      )..layout(maxWidth: constraints.maxWidth - 24);
      // 24 ≈ 箭头 + 间距

      _overflow = textPainter.didExceedMaxLines;

      return AnimatedSize(
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeInOut,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(widget.icon, size: 14, color: widget.iconColor),
            ),
            const SizedBox(width: 6),

            Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() {
                    _expanded = !_expanded;
                  });
                },
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // 文本
                        Expanded(
                          child: Text(
                            widget.label != null
                                ? '${widget.label}: ${widget.text}'
                                : widget.text,
                            style: TextStyle(
                              fontSize: 16,
                              color: widget.textColor,
                            ),
                            maxLines: _expanded ? null : 1,
                            overflow: _expanded
                                ? TextOverflow.visible
                                : TextOverflow.ellipsis,
                          ),
                        ),

                        // 展开 / 收起图标
                        if(_overflow)
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _expanded = !_expanded;
                              });
                            },
                            child: AnimatedRotation(
                              turns: _expanded ? 0.5 : 0,
                              duration: const Duration(milliseconds: 200),
                              child: Icon(
                                Icons.keyboard_arrow_down,
                                size: 18,
                                color: AppColor.paragraph,
                              ),
                            ),
                          ),

                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });

  }
}

