import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../styles/color.dart';

/// 標籤 + 正文；超過 [maxCollapsedLines] 行時顯示「展開 / 收起」。
class ExpandableLabelBodyText extends StatefulWidget {
  const ExpandableLabelBodyText({
    super.key,
    required this.label,
    required this.body,
    this.labelStyle,
    this.bodyStyle,
    this.maxCollapsedLines = 2,
  });

  final String label;
  final String body;
  final TextStyle? labelStyle;
  final TextStyle? bodyStyle;
  final int maxCollapsedLines;

  @override
  State<ExpandableLabelBodyText> createState() => _ExpandableLabelBodyTextState();
}

class _ExpandableLabelBodyTextState extends State<ExpandableLabelBodyText> {
  bool _expanded = false;
  bool _needsToggle = false;
  int? _cachedLayoutKey;
  int? _pendingLayoutKey;

  TextStyle get _labelStyle =>
      widget.labelStyle ?? TextStyle(fontSize: 14, color: AppColor.primary);
  TextStyle get _bodyStyle =>
      widget.bodyStyle ?? TextStyle(fontSize: 14, color: AppColor.paragraph);

  @override
  void didUpdateWidget(covariant ExpandableLabelBodyText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.label != widget.label ||
        oldWidget.body != widget.body ||
        oldWidget.maxCollapsedLines != widget.maxCollapsedLines) {
      _cachedLayoutKey = null;
      _pendingLayoutKey = null;
      _expanded = false;
      _needsToggle = false;
    }
  }

  void _scheduleOverflowCheck(double maxWidth) {
    if (!maxWidth.isFinite || maxWidth <= 0) {
      return;
    }
    final layoutKey = Object.hash(
      maxWidth,
      widget.body,
      widget.label,
      widget.maxCollapsedLines,
    );
    if (_cachedLayoutKey == layoutKey) {
      return;
    }
    if (_pendingLayoutKey == layoutKey) {
      return;
    }
    _pendingLayoutKey = layoutKey;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _pendingLayoutKey = null;
      if (!mounted) {
        return;
      }
      if (Object.hash(
        maxWidth,
        widget.body,
        widget.label,
        widget.maxCollapsedLines,
      ) !=
          layoutKey) {
        return;
      }
      final span = TextSpan(
        children: [
          TextSpan(text: widget.label, style: _labelStyle),
          TextSpan(text: widget.body, style: _bodyStyle),
        ],
      );
      final tp = TextPainter(
        text: span,
        textDirection: Directionality.of(context),
        maxLines: widget.maxCollapsedLines,
      )..layout(maxWidth: maxWidth);
      final exceeds = tp.didExceedMaxLines;
      if (!mounted) {
        return;
      }
      setState(() {
        _needsToggle = exceeds;
        _cachedLayoutKey = layoutKey;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _scheduleOverflowCheck(constraints.maxWidth);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(text: widget.label, style: _labelStyle),
                  TextSpan(text: widget.body, style: _bodyStyle),
                ],
              ),
              maxLines: _expanded ? null : widget.maxCollapsedLines,
              overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
            ),
            if (_needsToggle)
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: AppColor.title,
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: () => setState(() => _expanded = !_expanded),
                  icon: Icon(
                    _expanded ? Icons.expand_less : Icons.expand_more,
                    size: 20,
                    color: AppColor.title,
                  ),
                  label: Text(
                    _expanded
                        ? L10n.of(context)!.juryCollapse
                        : L10n.of(context)!.juryExpand,
                    style: const TextStyle(
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
