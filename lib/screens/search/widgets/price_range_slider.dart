import 'package:flutter/material.dart';

class PriceRangeSlider extends StatefulWidget {
  const PriceRangeSlider({super.key, required this.range});

  final RangeValues range;

  @override
  State<PriceRangeSlider> createState() => _PriceRangeSliderState();
}

class _PriceRangeSliderState extends State<PriceRangeSlider> {
  late RangeValues _priceRange;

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
        Text.rich(
          TextSpan(children: [
            const TextSpan(text: '任務費 '),
            _priceRange.end >= 1000
                ? TextSpan(
                    text:
                        '\$${_priceRange.start.round()} - \$${_priceRange.end.round()}+')
                : TextSpan(
                    text:
                        '\$${_priceRange.start.round()} - \$${_priceRange.end.round()}'),
          ]),
        ),
        RangeSlider(
          values: _priceRange,
          max: 1000,
          divisions: 1000,
          labels: RangeLabels(
            _priceRange.start.round().toString(),
            _priceRange.end >= 1000
                ? '1000+'
                : _priceRange.end.round().toString(),
          ),
          onChanged: (RangeValues values) {
            setState(() {
              _priceRange = values;
            });
          },
        )
      ],
    );
  }
}
