import 'package:flutter/material.dart';

import '../styles/color.dart';

class RatingLevelButton extends StatefulWidget {
  final String text;
  final bool isSelected;
  final Function() onTap;
  const RatingLevelButton({
    super.key,
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<RatingLevelButton> createState() => _RatingLevelButtonState();
}

class _RatingLevelButtonState extends State<RatingLevelButton> {
  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: widget.onTap,
      style: TextButton.styleFrom(
        splashFactory: NoSplash.splashFactory,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: EdgeInsets.zero,
        minimumSize: const Size(0, 0),
      ),
      child: SizedBox(
        height: 30,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: widget.isSelected ? AppColor.secondary : Colors.white,
                border: Border.all(color: AppColor.secondary),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                widget.text,
                style: TextStyle(
                  color: widget.isSelected ? Colors.white : AppColor.secondary,
                  fontSize: 13,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
