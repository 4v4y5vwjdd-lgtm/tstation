import 'dart:math' show min;

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../styles/color.dart';

/// 純文字；超過 [collapsedMaxLines] 行時顯示「展開 / 收起」。
class ExpandablePlainText extends StatefulWidget {
  const ExpandablePlainText({
    super.key,
    required this.text,
    required this.style,
    required this.l,
    this.collapsedMaxLines = 2,
  });

  final String text;
  final TextStyle style;
  final L10n l;
  final int collapsedMaxLines;

  @override
  State<ExpandablePlainText> createState() => _ExpandablePlainTextState();
}

class _ExpandablePlainTextState extends State<ExpandablePlainText> {
  bool _expanded = false;

  TextStyle _effectiveStyle(BuildContext context) {
    return DefaultTextStyle.of(context).style.merge(widget.style);
  }

  bool _needsExpandToggle(
      BuildContext context,
      TextStyle effectiveStyle,
      double maxWidth,
      TextDirection direction,
      ) {
    final t = widget.text.trim();
    if (t.isEmpty) {
      return false;
    }
    if (!maxWidth.isFinite || maxWidth <= 0) {
      return false;
    }
    final tp = TextPainter(
      text: TextSpan(text: t, style: effectiveStyle),
      textScaler: MediaQuery.textScalerOf(context),
      locale: Localizations.maybeLocaleOf(context),
      textDirection: direction,
    )..layout(maxWidth: maxWidth);
    return tp.computeLineMetrics().length > widget.collapsedMaxLines;
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.text.trim();
    if (t.isEmpty) {
      return const SizedBox.shrink();
    }
    final direction = Directionality.of(context);
    final effectiveStyle = _effectiveStyle(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final screenW = MediaQuery.sizeOf(context).width;
        var maxW = constraints.maxWidth;
        if (!maxW.isFinite || maxW <= 0) {
          maxW = screenW - 86;
        } else if (maxW > screenW - 48) {
          maxW = screenW - 86;
        } else {
          maxW = min(maxW, screenW);
        }
        final needsToggle = _needsExpandToggle(context, effectiveStyle, maxW, direction);
        if (!needsToggle) {
          return Text(t, style: widget.style);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              t,
              style: widget.style,
              maxLines: _expanded ? null : widget.collapsedMaxLines,
              overflow: _expanded ? TextOverflow.visible : TextOverflow.ellipsis,
            ),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => setState(() => _expanded = !_expanded),
                icon: Icon(_expanded ? Icons.expand_less : Icons.expand_more, size: 20),
                label: Text(_expanded ? widget.l.juryCollapse : widget.l.juryExpand),
                style: TextButton.styleFrom(
                  foregroundColor: AppColor.title,
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
