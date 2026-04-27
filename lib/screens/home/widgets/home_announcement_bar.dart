import 'package:flutter/material.dart';

import '../../../config/definition.dart';
import '../../../styles/color.dart';
import '../../../enums/supported_locale.dart';
import '../../../models/translation.dart';

const Color _kAnnouncementFg = Color(0xFF0D0D0D);
const double _kMarqueeGap = 48;

class HomeAnnouncementBar extends StatelessWidget {
  const HomeAnnouncementBar({super.key, required this.translation});

  final Translation? translation;

  @override
  Widget build(BuildContext context) {
    if (AppLocalization.currentLocale == null) {
      return const SizedBox.shrink();
    }
    final text = _resolveText(translation, AppLocalization.currentLocale!);
    if (text == null || text.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    return Material(
      color: AppColor.warning,
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            const Padding(
              padding: EdgeInsetsDirectional.only(start: 10, end: 6),
              child: Icon(
                Icons.notifications_outlined,
                size: 22,
                color: _kAnnouncementFg,
              ),
            ),
            Expanded(
              child: _HomeAnnouncementMarquee(
                text: text,
                style: const TextStyle(
                  color: _kAnnouncementFg,
                  fontSize: 14,
                  height: 1.2,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

String? _resolveText(Translation? t, SupportedLocale locale) {
  if (t == null) return null;
  var s = t.get(locale, fallbackEn: false);
  if (s.isEmpty) {
    s = t.get(locale, fallbackEn: true);
  }
  if (s == 'Undefined' || s.startsWith('[MISSING:')) {
    return null;
  }
  return s;
}

class _HomeAnnouncementMarquee extends StatefulWidget {
  const _HomeAnnouncementMarquee({
    required this.text,
    required this.style,
  });

  final String text;
  final TextStyle style;

  @override
  State<_HomeAnnouncementMarquee> createState() => _HomeAnnouncementMarqueeState();
}

class _HomeAnnouncementMarqueeState extends State<_HomeAnnouncementMarquee> {
  final ScrollController _controller = ScrollController();
  int _gen = 0;

  @override
  void initState() {
    super.initState();
    _scheduleStart();
  }

  @override
  void didUpdateWidget(covariant _HomeAnnouncementMarquee oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.text != widget.text) {
      _gen++;
      _controller.jumpTo(0);
      _scheduleStart();
    }
  }

  void _scheduleStart() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _runMarquee();
    });
  }

  Future<void> _runMarquee() async {
    final int my = _gen;
    if (!mounted || my != _gen) return;
    await Future<void>.delayed(Duration.zero);
    for (var i = 0; i < 5; i++) {
      if (!mounted) return;
      if (_controller.hasClients) break;
      await Future<void>.delayed(const Duration(milliseconds: 32));
    }
    if (!mounted || !_controller.hasClients) return;
    if (my != _gen) return;

    final w = _lineWidth();
    if (w < 1) return;

    final viewW = _controller.position.viewportDimension;
    if (viewW < 1) {
      if (my == _gen) _scheduleStart();
      return;
    }

    if (w <= viewW + 0.5) {
      return;
    }

    // 单段 [正文 + 间隔] 的滚动，到头后回到 0 形成循环
    final step = w + _kMarqueeGap;
    final ms = (step * 20).round().clamp(2000, 20000);
    if (!mounted) return;
    if (my != _gen) return;

    while (mounted && _controller.hasClients && my == _gen) {
      if (!_controller.hasClients) return;
      await _controller.animateTo(
        step,
        duration: Duration(milliseconds: ms),
        curve: Curves.linear,
      );
      if (!mounted) return;
      if (my != _gen) return;
      if (_controller.hasClients) {
        _controller.jumpTo(0);
      }
    }
  }

  @override
  void dispose() {
    _gen++;
    _controller.dispose();
    super.dispose();
  }

  double _lineWidth() {
    final t = TextPainter(
      text: TextSpan(text: widget.text, style: widget.style),
      maxLines: 1,
      textDirection: Directionality.of(context),
    )..layout();
    return t.width;
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = _lineWidth();
        if (w <= constraints.maxWidth + 0.5) {
          return Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              widget.text,
              maxLines: 1,
              overflow: TextOverflow.clip,
              style: widget.style,
            ),
          );
        }
        return ClipRect(
          child: SingleChildScrollView(
            controller: _controller,
            scrollDirection: Axis.horizontal,
            physics: const NeverScrollableScrollPhysics(),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.text, style: widget.style, maxLines: 1),
                const SizedBox(width: _kMarqueeGap),
                Text(widget.text, style: widget.style, maxLines: 1),
              ],
            ),
          ),
        );
      },
    );
  }
}
