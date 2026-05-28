import 'package:flutter/material.dart';

import '../../../styles/color.dart';

/// Price range slider
class TitledRangeSlider extends StatefulWidget {
  const TitledRangeSlider(
      this.range, {
        super.key,
        /// 滑块初始选中区间；为 null 时与 [range] 相同（兼容旧用法）。
        this.selectedValues,
        this.division,
        this.title,
        this.textDisplay = true,
        this.lowerCap,
        this.upperCap,
        this.sliderMin = 0.0,
        this.gapAfterTitle = 6,
        this.onChanged,
      });

  final RangeValues range;
  final RangeValues? selectedValues;
  final int? division;
  final String? title;
  final bool textDisplay;
  final double? lowerCap;
  final double? upperCap;
  /// [RangeSlider.min]，默认 0（价格条与年龄条均为 0 起）。
  final double sliderMin;
  /// 标题行与 [RangeSlider] 之间的垂直间距。
  final double gapAfterTitle;
  final void Function(RangeValues range)? onChanged;

  @override
  State<TitledRangeSlider> createState() => _TitledRangeSliderState();
}

class _TitledRangeSliderState extends State<TitledRangeSlider> {
  late RangeValues _priceRange;

  String _rangeText() {
    var start = widget.lowerCap != null && _priceRange.start <= widget.lowerCap!
        ? '<${widget.lowerCap}'
        : _priceRange.start.round().toString();
    var end = widget.upperCap != null && _priceRange.end >= widget.upperCap!
        ? '${widget.upperCap?.round()}+'
        : _priceRange.end.round().toString();
    return '$start - $end';
  }

  @override
  void initState() {
    super.initState();
    _priceRange = _resolvedRange();
  }

  @override
  void didUpdateWidget(TitledRangeSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedValues != widget.selectedValues ||
        oldWidget.range != widget.range ||
        oldWidget.sliderMin != widget.sliderMin) {
      setState(() => _priceRange = _resolvedRange());
    }
  }

  RangeValues _resolvedRange() {
    final maxBound = widget.range.end;
    final minBound = widget.sliderMin;
    var start = widget.selectedValues?.start ?? widget.range.start;
    var end = widget.selectedValues?.end ?? widget.range.end;
    start = start.clamp(minBound, maxBound);
    end = end.clamp(minBound, maxBound);
    if (start > end) {
      final t = start;
      start = end;
      end = t;
    }
    return RangeValues(start, end);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.textDisplay) ...[
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.title != null && widget.title!.trim().isNotEmpty) ...[
                Text(
                  widget.title!.trim(),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColor.title,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 2),
              ],
              Text(
                _rangeText(),
                style: TextStyle(
                  fontSize: 13,
                  color: AppColor.paragraph,
                  height: 1.2,
                ),
              ),
            ],
          ),
          SizedBox(height: widget.gapAfterTitle),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 5,
              rangeThumbShape: const RoundRangeSliderThumbShape(
                enabledThumbRadius: 12,
                disabledThumbRadius: 12,
                elevation: 2,
              ),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 22),
            ),
            child: RangeSlider(
              min: widget.sliderMin,
              values: _priceRange,
              max: widget.range.end,
              divisions: widget.division,
              onChanged: (RangeValues values) {
                setState(() => _priceRange = values);
                widget.onChanged?.call(values);
              },
            ),
          ),
        ),
      ],
    );
  }
}
