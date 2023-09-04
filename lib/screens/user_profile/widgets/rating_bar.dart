import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';

import '../../../config/definition.dart';

class TextRatingBar extends StatefulWidget {
  final String text;
  final Function(double? value)? onChanged;
  const TextRatingBar({
    super.key,
    required this.text,
    this.onChanged,
  });

  @override
  State<TextRatingBar> createState() => _TextRatingBarState();
}

class _TextRatingBarState extends State<TextRatingBar> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Text(
            widget.text,
            style: const TextStyle(color: AppColor.primary),
          ),
          RatingBar.builder(
            glow: false,
            tapOnlyMode: true,
            itemCount: 5,
            itemPadding: const EdgeInsets.symmetric(horizontal: 1.0),
            itemBuilder: (context, index) => const Icon(
              Icons.star,
              color: AppColor.secondary,
            ),
            itemSize: 20,
            onRatingUpdate: (rating) {
              widget.onChanged?.call(rating);
            },
          ),
        ],
      ),
    );
  }
}
