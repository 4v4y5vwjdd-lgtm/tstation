import 'package:flutter/material.dart';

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
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(right: 8.0, left: 3),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _StarRatingRow(
                      value: rating,
                      readOnly: widget.initialValue != null,
                      onChanged: (value) {
                        setState(() {
                          rating = value;
                        });
                        widget.onChanged?.call(value);
                      },
                    ),
                    if (rating != null) ...[
                      const SizedBox(width: 6),
                      Text(
                        rating!.toStringAsFixed(0),
                        style: TextStyle(
                          color: AppColor.secondary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// 圆角星星 PNG；实心星用 [AppColor.secondary] 着色。
class _StarRatingRow extends StatelessWidget {
  static const int _starCount = 5;
  static const double _starSize = 25;
  static const String _starFilledAsset = 'assets/images/star_filled.png';
  static const String _starEmptyAsset = 'assets/images/star_empty.png';

  final double? value;
  final bool readOnly;
  final ValueChanged<double?> onChanged;

  const _StarRatingRow({
    required this.value,
    required this.readOnly,
    required this.onChanged,
  });

  Widget _buildStar(bool selected) {
    if (selected) {
      return Image.asset(
        _starFilledAsset,
        width: _starSize,
        height: _starSize,
        fit: BoxFit.contain,
        color: AppColor.secondary,
        colorBlendMode: BlendMode.srcIn,
        errorBuilder: (_, __, ___) => Icon(
          Icons.star,
          size: _starSize,
          color: AppColor.secondary,
        ),
      );
    }

    return Image.asset(
      _starEmptyAsset,
      width: _starSize,
      height: _starSize,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Icon(
        Icons.star_border,
        size: _starSize,
        color: Colors.grey.shade400,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(_starCount, (index) {
        final starValue = index + 1;
        final selected = value != null && starValue <= value!;
        final star = _buildStar(selected);

        if (readOnly) {
          return Padding(
            padding: EdgeInsets.only(right: index < _starCount - 1 ? 6 : 0),
            child: star,
          );
        }

        return Padding(
          padding: EdgeInsets.only(right: index < _starCount - 1 ? 6 : 0),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () {
                if (value != null && starValue == value!.round()) {
                  onChanged(null);
                } else {
                  onChanged(starValue.toDouble());
                }
              },
              borderRadius: BorderRadius.circular(4),
              child: star,
            ),
          ),
        );
      }),
    );
  }
}
