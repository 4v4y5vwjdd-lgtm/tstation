import 'package:flutter/material.dart';

import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';
import '../../../styles/color.dart';

class TextRatingBar extends StatefulWidget {
  final String? text;
  final String? appendText;
  final String? initialValue;
  final Function(double? value)? onChanged;
  const TextRatingBar({
    super.key,
    this.text,
    this.appendText,
    this.initialValue,
    this.onChanged,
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
        return Row(
          children: [
            SizedBox(
              width: AppLocalization.currentLocale != SupportedLocale.en ? 60 : 85,
              child: Text(
                widget.text ?? '',
                style: TextStyle(
                  color: AppColor.primary,
                  fontSize: 14,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(right: 20.0, left: 3),
              child: RatingBar.builder(
                initialRating: rating ?? 0.0,
                ignoreGestures: widget.initialValue != null,
                itemSize: 25,
                itemPadding: const EdgeInsets.only(right: 3),
                glowColor: Colors.transparent,
                itemBuilder: (context, index) => Icon(
                  Symbols.kid_star_rounded,
                  fill: 1,
                  color: AppColor.secondary,
                ),
                onRatingUpdate: (value) {
                  setState(() {
                    rating = value;
                  });
                  widget.onChanged?.call(value);
                },
              ),
              // child: PannableRatingBar(
              //   spacing: 3,
              //   rate: rating ?? 0.0,
              //   valueTransformer:
              //       widget.initialValue != null ? rawValueTransformer : (value) => value.round().toDouble(),
              //   gestureType: GestureType.tapOnly,
              //   items: List.generate(
              //     5,
              //     (index) => RatingWidget(
              //       selectedColor: AppColor.secondary,
              //       unSelectedColor: Colors.grey,
              //       child: const Icon(
              //         Symbols.kid_star_rounded,
              //         size: 20,
              //         fill: 1,
              //       ),
              //     ),
              //   ),
              //   onChanged: widget.initialValue != null
              //       ? null
              //       : (value) {
              //           setState(() {
              //             rating = value;
              //           });
              //           widget.onChanged?.call(value);
              //         },
              // ),
            ),
          ],
        );
      },
    );
  }
}
