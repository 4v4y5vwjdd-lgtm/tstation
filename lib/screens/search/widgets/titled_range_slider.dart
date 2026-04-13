import 'package:flutter/material.dart';

import '../../../styles/color.dart';

/// Price range slider
class TitledRangeSlider extends StatefulWidget {
  const TitledRangeSlider(
      this.range, {
        super.key,
        this.division,
        this.title,
        this.textDisplay = true,
        this.lowerCap,
        this.upperCap,
        this.sliderMin = 0.0,
        this.onChanged,
      });

  final RangeValues range;
  final int? division;
  final String? title;
  final bool textDisplay;
  final double? lowerCap;
  final double? upperCap;
  /// [RangeSlider.min]，默认 0（价格条与年龄条均为 0 起）。
  final double sliderMin;
  final void Function(RangeValues range)? onChanged;

  @override
  State<TitledRangeSlider> createState() => _TitledRangeSliderState();
}

class _TitledRangeSliderState extends State<TitledRangeSlider> {
  late RangeValues _priceRange;

  String _rangeText() {
    var start = widget.lowerCap != null && _priceRange.start <= widget.lowerCap! ? '<${widget.lowerCap}' : _priceRange.start.round().toString();
    var end = widget.upperCap != null && _priceRange.end >= widget.upperCap! ? '${widget.upperCap?.round()}+' : _priceRange.end.round().toString();
    return '$start - $end';
  }

  @override
  void initState() {
    _priceRange = widget.range;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.textDisplay)
          Text.rich(
            TextSpan(
              children: [
                if (widget.title != null)
                  TextSpan(
                    text: widget.title,
                    style: TextStyle(
                      fontSize: 15,
                      color: AppColor.title,
                    ),
                  ),
                TextSpan(
                  text: _rangeText(),
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColor.title,
                  ),
                ),
              ],
            ),
          ),
        RangeSlider(
          min: widget.sliderMin,
          values: _priceRange,
          max: widget.range.end,
          divisions: widget.division,
          onChanged: (RangeValues values) {
            setState(() {
              _priceRange = values;
            });
            widget.onChanged?.call(values);
          },
        )
      ],
    );
  }
}
