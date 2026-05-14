import 'dart:async';

import 'package:flutter/material.dart';

import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';
import '../../../l10n/l10n.dart';
import '../../../models/translation.dart';
import '../../../styles/color.dart';
import '../../../styles/material_icon_assets.dart';
import '../../../utils/server_clock.dart';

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
    final parsedBase = HomeAnnouncementParsed.parse(text);
    final openedAt = _parseOrderAcceptanceOpenedAt();
    final showCountdown = parsedBase.hasPlaceholder &&
        openedAt != null &&
        openedAt.isAfter(ServerClock.now);
    final parsed = parsedBase.withTarget(showCountdown ? openedAt : null);
    final l10n = L10n.of(context);
    if (l10n == null) {
      return const SizedBox.shrink();
    }
    return Material(
      color: AppColor.warning,
      child: SizedBox(
        height: 40,
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 10, end: 6),
              child: Image.asset(
                MaterialIconAssets.notificationsActive,
                width: 22,
                height: 22,
                color: AppColor.title,
                colorBlendMode: BlendMode.srcIn,
              ),
            ),
            Expanded(
              child: _HomeAnnouncementMarquee(
                parsed: parsed,
                l10n: l10n,
                style: TextStyle(
                  color: AppColor.title,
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

DateTime? _parseOrderAcceptanceOpenedAt() {
  final raw = Global.settings['order_acceptance_opened_at']?.toString();
  if (raw == null) return null;
  final value = raw.trim();
  if (value.isEmpty || value.toLowerCase() == 'null') return null;
  return _parseLooseDateTime(value);
}

/// 后台 `app_pages.details_*` 里只要包含 `{{...}}` 占位，就启用倒计时插槽；
/// 实际倒计时目标时间来自 `order_acceptance_opened_at`。
class HomeAnnouncementParsed {
  HomeAnnouncementParsed._(
      this.prefix,
      this.suffix,
      this.target,
      this.hasPlaceholder,
      );

  final String prefix;
  final String suffix;
  final DateTime? target;
  final bool hasPlaceholder;

  factory HomeAnnouncementParsed.parse(String raw) {
    final m = _firstPlaceholderMatch(raw);
    if (m == null) {
      return HomeAnnouncementParsed._(raw, '', null, false);
    }
    // 占位内容本身不参与时间解析，仅作为“允许显示倒计时”的标记。
    return HomeAnnouncementParsed._(
      raw.substring(0, m.start),
      raw.substring(m.end),
      null,
      true,
    );
  }

  HomeAnnouncementParsed withTarget(DateTime? nextTarget) {
    return HomeAnnouncementParsed._(
      prefix,
      suffix,
      nextTarget,
      hasPlaceholder,
    );
  }

  bool get hasCountdown => target != null;
}

RegExpMatch? _firstPlaceholderMatch(String raw) {
  final patterns = <RegExp>[
    // {{...}} and \{\{...\}\}, allow empty placeholder like {{}}
    RegExp(r'(\\?\{\\?\{\s*([^{}]*?)\s*\\?\}\\?\})'),
    // {0} style fallback, allow empty {}
    RegExp(r'(\{\s*([^{}]*?)\s*\})'),
    // Full-width braces: ｛｛...｝｝, allow empty
    RegExp(r'(｛｛\s*([^｛｝]*?)\s*｝｝)'),
  ];
  for (final re in patterns) {
    final m = re.firstMatch(raw);
    if (m != null) {
      return m;
    }
  }
  return null;
}

DateTime? _parseLooseDateTime(String s) {
  var t = s.trim();
  if (t.isEmpty) return null;
  if (!t.contains('T') && RegExp(r'^\d{4}-\d{2}-\d{2}\s+\d').hasMatch(t)) {
    t = t.replaceFirst(RegExp(r'\s+'), 'T');
  }
  return DateTime.tryParse(t);
}

String _formatHomeAnnouncementCountdown(Duration d, L10n l10n) {
  if (d.isNegative || d.inSeconds <= 0) {
    return '';
  }
  final sec = d.inSeconds;
  final days = sec ~/ 86400;
  final h = (sec % 86400) ~/ 3600;
  final m = (sec % 3600) ~/ 60;
  final s = sec % 60;
  final hs = h.toString().padLeft(2, '0');
  final ms = m.toString().padLeft(2, '0');
  final ss = s.toString().padLeft(2, '0');
  if (days > 0) {
    return l10n.homeAnnouncementCountdownDhms(days.toString(), hs, ms, ss);
  }
  if (h > 0) {
    return l10n.homeAnnouncementCountdownHms(hs, ms, ss);
  }
  if (m > 0) {
    return l10n.homeAnnouncementCountdownMs(m.toString(), ss);
  }
  return l10n.homeAnnouncementCountdownS(s.toString());
}

class _HomeAnnouncementMarquee extends StatefulWidget {
  const _HomeAnnouncementMarquee({
    required this.parsed,
    required this.l10n,
    required this.style,
  });

  final HomeAnnouncementParsed parsed;
  final L10n l10n;
  final TextStyle style;

  @override
  State<_HomeAnnouncementMarquee> createState() => _HomeAnnouncementMarqueeState();
}

class _HomeAnnouncementMarqueeState extends State<_HomeAnnouncementMarquee> {
  final ScrollController _controller = ScrollController();
  int _gen = 0;
  Timer? _countdownTimer;
  ValueNotifier<String>? _countdownLabel;

  String get _plainFull =>
      widget.parsed.prefix + widget.parsed.suffix;

  @override
  void initState() {
    super.initState();
    if (widget.parsed.hasCountdown) {
      _countdownLabel = ValueNotifier<String>(_tickLabel());
      if (_countdownLabel!.value.isNotEmpty) {
        _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (!mounted || _countdownLabel == null) return;
          final v = _tickLabel();
          _countdownLabel!.value = v;
          if (v.isEmpty) {
            _countdownTimer?.cancel();
            _countdownTimer = null;
          }
        });
      }
    }
    _scheduleStart();
  }

  String _tickLabel() {
    final t = widget.parsed.target!;
    return _formatHomeAnnouncementCountdown(
      t.difference(ServerClock.now),
      widget.l10n,
    );
  }

  @override
  void didUpdateWidget(covariant _HomeAnnouncementMarquee oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldP = oldWidget.parsed;
    final p = widget.parsed;
    final changed = oldP.prefix != p.prefix ||
        oldP.suffix != p.suffix ||
        oldP.target != p.target ||
        oldWidget.l10n.localeName != widget.l10n.localeName;
    if (!changed) return;
    _gen++;
    if (_controller.hasClients) {
      _controller.jumpTo(0);
    }
    if (oldP.hasCountdown != p.hasCountdown) {
      _countdownTimer?.cancel();
      _countdownTimer = null;
      _countdownLabel?.dispose();
      _countdownLabel = null;
      if (p.hasCountdown) {
        _countdownLabel = ValueNotifier<String>(_tickLabel());
        if (_countdownLabel!.value.isNotEmpty) {
          _countdownTimer = Timer.periodic(const Duration(seconds: 1), (_) {
            if (!mounted || _countdownLabel == null) return;
            final v = _tickLabel();
            _countdownLabel!.value = v;
            if (v.isEmpty) {
              _countdownTimer?.cancel();
              _countdownTimer = null;
            }
          });
        }
      }
    } else if (p.hasCountdown && _countdownLabel != null) {
      final v = _tickLabel();
      _countdownLabel!.value = v;
      if (v.isEmpty) {
        _countdownTimer?.cancel();
        _countdownTimer = null;
      } else {
        _countdownTimer ??= Timer.periodic(const Duration(seconds: 1), (_) {
          if (!mounted || _countdownLabel == null) return;
          final next = _tickLabel();
          _countdownLabel!.value = next;
          if (next.isEmpty) {
            _countdownTimer?.cancel();
            _countdownTimer = null;
          }
        });
      }
    }
    _scheduleStart();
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

    final w = widget.parsed.hasCountdown
        ? _lineWidthForCountdown(
      _countdownLabel?.value ?? _tickLabel(),
    )
        : _lineWidthForPlain(_plainFull);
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
    _countdownTimer?.cancel();
    _countdownLabel?.dispose();
    _controller.dispose();
    super.dispose();
  }

  double _lineWidthForPlain(String text) {
    final t = TextPainter(
      text: TextSpan(text: text, style: widget.style),
      maxLines: 1,
      textDirection: Directionality.of(context),
    )..layout();
    return t.width;
  }

  double _lineWidthForCountdown(String label) {
    final tp = TextPainter(
      text: TextSpan(text: widget.parsed.prefix, style: widget.style),
      maxLines: 1,
      textDirection: Directionality.of(context),
    )..layout();
    final tc = TextPainter(
      text: TextSpan(text: label, style: widget.style),
      maxLines: 1,
      textDirection: Directionality.of(context),
    )..layout();
    final ts = TextPainter(
      text: TextSpan(text: widget.parsed.suffix, style: widget.style),
      maxLines: 1,
      textDirection: Directionality.of(context),
    )..layout();
    return tp.width + tc.width + ts.width;
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.parsed.hasCountdown) {
      return _buildPlain(_plainFull);
    }
    return ValueListenableBuilder<String>(
      valueListenable: _countdownLabel!,
      builder: (context, label, _) {
        return _buildPlain(
          '${widget.parsed.prefix}$label${widget.parsed.suffix}',
          lineWidthOverride: _lineWidthForCountdown(label),
          countdownMarqueeRow: _countdownMarqueeRow(label),
          countdownMiddle: label,
        );
      },
    );
  }

  Widget _countdownMarqueeRow(String label) {
    final s = widget.style;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(widget.parsed.prefix, style: s, maxLines: 1),
        Text(label, style: s, maxLines: 1),
        Text(widget.parsed.suffix, style: s, maxLines: 1),
        const SizedBox(width: _kMarqueeGap),
        Text(widget.parsed.prefix, style: s, maxLines: 1),
        Text(label, style: s, maxLines: 1),
        Text(widget.parsed.suffix, style: s, maxLines: 1),
      ],
    );
  }

  /// [countdownMarqueeRow]：跑马灯两行重复段，仅中间倒计时随秒刷新。
  Widget _buildPlain(
      String fullText, {
        double? lineWidthOverride,
        Widget? countdownMarqueeRow,
        String? countdownMiddle,
      }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = lineWidthOverride ?? _lineWidthForPlain(fullText);
        if (w <= constraints.maxWidth + 0.5) {
          return Align(
            alignment: AlignmentDirectional.centerStart,
            child: countdownMiddle != null
                ? Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.parsed.prefix, style: widget.style, maxLines: 1),
                Text(countdownMiddle, style: widget.style, maxLines: 1),
                Text(widget.parsed.suffix, style: widget.style, maxLines: 1),
              ],
            )
                : Text(
              fullText,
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
            child: countdownMarqueeRow ??
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(fullText, style: widget.style, maxLines: 1),
                    const SizedBox(width: _kMarqueeGap),
                    Text(fullText, style: widget.style, maxLines: 1),
                  ],
                ),
          ),
        );
      },
    );
  }
}
