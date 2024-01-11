import 'package:flutter/material.dart';

import 'package:flutter_pannable_rating_bar/flutter_pannable_rating_bar.dart';

import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';
import '../../../styles/color.dart';

class TextRatingBar extends StatefulWidget {
  final String text;
  final String? appendText;
  final String? initialValue;
  final Function(double? value)? onChanged;
  const TextRatingBar({
    super.key,
    required this.text,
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
  // English translation is too long for display
  bool isEn = AppLocalization.currentLocale == SupportedLocale.en;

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
        return SizedBox(
          width: MediaQuery.of(context).size.width * 0.55,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6.0),
            child: Row(
              mainAxisAlignment: isEn ? MainAxisAlignment.end : MainAxisAlignment.spaceEvenly,
              children: [
                Padding(
                  padding: EdgeInsets.only(right: isEn ? 5 : 0),
                  child: Text(
                    widget.text,
                    style: TextStyle(
                      color: AppColor.primary,
                      fontSize: 13,
                    ),
                  ),
                ),
                Padding(
                  padding: EdgeInsets.only(right: isEn ? 5 : 0),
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
                Text(
                  widget.appendText ?? (rating?.toStringAsFixed(1) ?? '0.0'),
                  style: TextStyle(
                    color: AppColor.paragraph.withOpacity(0.8),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
