import 'package:flutter/material.dart';

import '../../../models/tag.dart';
import '../../../styles/color.dart';

class TagOptionButton extends StatefulWidget {
  const TagOptionButton({
    super.key,
    required this.option,
    required this.canSelect,
    this.onPressed,
  });

  final Tag option;
  final bool Function(Tag tag, Type type) canSelect;
  final void Function(Tag option)? onPressed;

  @override
  State<TagOptionButton> createState() => _TagOptionButtonState();
}

class _TagOptionButtonState extends State<TagOptionButton> {
  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: OutlinedButton(
        style: ButtonStyle(
          side: MaterialStateProperty.all(
            BorderSide(color: AppColor.primary, width: 1.0, style: BorderStyle.solid),
          ),
        ),
        onPressed: () {
          if (widget.canSelect.call(widget.option, Tag)) {
            widget.onPressed?.call(widget.option);
          }
        },
        child: Text(
          widget.option.text,
          style: TextStyle(
            color: AppColor.primary,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}
