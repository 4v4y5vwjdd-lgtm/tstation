import 'package:flutter/material.dart';

import 'package:flutter_pannable_rating_bar/flutter_pannable_rating_bar.dart';

import '../../../styles/color.dart';

class TextRatingBar extends StatefulWidget {
  final String text;
  final String? appendText;
  final String? initialValue;
  final Function(double? value)? onChanged;
  final bool center;
  const TextRatingBar({
    super.key,
    required this.text,
    this.appendText,
    this.initialValue,
    this.onChanged,
    this.center = true,
  });

  @override
  State<TextRatingBar> createState() => _TextRatingBarState();
}

class _TextRatingBarState extends State<TextRatingBar> {
  final GlobalKey<FormFieldState> _fieldKey = GlobalKey();
  double? rating;

  @override
  void initState() {
    rating = widget.initialValue != null ? double.tryParse(widget.initialValue!) : null;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FormField(
      key: _fieldKey,
      builder: (FormFieldState<double> field) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 5.0),
          child: Row(
            mainAxisAlignment: widget.center ? MainAxisAlignment.spaceBetween : MainAxisAlignment.start,
            children: [
              SizedBox(
                width: widget.center ? 110 : null,
                child: Text(
                  widget.text,
                  style: TextStyle(
                    color: AppColor.primary,
                    fontSize: 12,
                  ),
                  textAlign: TextAlign.end,
                ),
              ),
              if (!widget.center)
                const SizedBox(
                  width: 5,
                ),
              SizedBox(
                width: widget.center ? 110 : null,
                child: PannableRatingBar(
                  rate: rating ?? 0.0,
                  valueTransformer:
                      widget.initialValue != null ? rawValueTransformer : (value) => value.round().toDouble(),
                  gestureType: GestureType.tapOnly,
                  items: List.generate(
                    5,
                    (index) => RatingWidget(
                      selectedColor: AppColor.secondary,
                      unSelectedColor: Colors.grey,
                      child: TextButton(
                        onPressed: null,
                        style: TextButton.styleFrom(
                          minimumSize: const Size(0, 0),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          padding: EdgeInsets.zero,
                        ),
                        child: ColorFiltered(
                          colorFilter: const ColorFilter.mode(
                            Colors.grey,
                            BlendMode.srcIn,
                          ),
                          child: Image.asset(
                            'assets/images/square-star.png',
                            height: 20,
                          ),
                        ),
                      ),
                    ),
                  ),
                  onChanged: widget.initialValue != null
                      ? null
                      : (value) {
                          setState(() {
                            rating = value;
                          });
                          widget.onChanged?.call(value);
                        },
                ),
              ),
              if (!widget.center)
                const SizedBox(
                  width: 5,
                ),
              SizedBox(
                width: widget.center ? 110 : null,
                child: Text(
                  widget.appendText ?? (rating?.toStringAsFixed(1) ?? '0.0'),
                  style: TextStyle(
                    color: AppColor.paragraph.withOpacity(0.8),
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
