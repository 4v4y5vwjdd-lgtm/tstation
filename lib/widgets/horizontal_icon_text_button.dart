import 'package:flutter/material.dart';

import '../styles/color.dart';

class HorizontalIconTextButton extends StatefulWidget {
  final String image;
  final String text;
  final bool isSelected;
  final Function() onTap;
  const HorizontalIconTextButton({
    super.key,
    required this.image,
    required this.text,
    required this.isSelected,
    required this.onTap,
  });

  @override
  State<HorizontalIconTextButton> createState() =>
      _HorizontalIconTextButtonState();
}

class _HorizontalIconTextButtonState extends State<HorizontalIconTextButton> {
  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: widget.onTap,
      style: TextButton.styleFrom(
        splashFactory: NoSplash.splashFactory,
      ),
      child: SizedBox(
        height: 30,
        child: Row(
          children: [
            Image.asset(widget.image),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: widget.isSelected ? AppColor.primary : Colors.white,
                border: Border.all(color: AppColor.primary),
                borderRadius: BorderRadius.circular(5),
              ),
              child: Text(
                widget.text,
                style: TextStyle(
                  color: widget.isSelected ? Colors.white : AppColor.primary,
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
