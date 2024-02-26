import 'package:flutter/material.dart';

import '../../../models/tag.dart';
import '../../../styles/color.dart';

class TagSelectionDisplay extends StatelessWidget {
  const TagSelectionDisplay({
    super.key,
    this.width,
    this.height,
    this.deletable = true,
    this.onDeleted,
    this.onPressed,
    required this.tag,
  });

  final double? width;
  final double? height;
  final bool deletable;
  final void Function(TagSelectionDisplay box)? onDeleted;
  final void Function(Tag tag)? onPressed;
  final Tag tag;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 30.0,
      decoration: BoxDecoration(
        borderRadius: const BorderRadius.all(
          Radius.circular(5.0),
        ),
        color: AppColor.primary,
      ),
      margin: const EdgeInsets.only(right: 5.0, bottom: 5),
      child: OutlinedButton(
        onPressed: () {
          onDeleted != null ? onDeleted?.call(this) : onPressed?.call(tag);
        },
        style: ButtonStyle(
          side: MaterialStateProperty.all(
            BorderSide(color: AppColor.primary, width: 1.0, style: BorderStyle.solid),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              tag.text,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
              ),
            ),
            const SizedBox(width: 4.0),
            const Icon(
              Icons.cancel,
              size: 14.0,
              color: Colors.white,
            )
          ],
        ),
      ),
    );
  }
}
