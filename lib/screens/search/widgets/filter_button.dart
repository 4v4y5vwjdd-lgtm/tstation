import 'package:flutter/material.dart';

import '../../../config/definition.dart';

class ExpandedFilterButton extends StatelessWidget {
  const ExpandedFilterButton({
    super.key,
    this.id,
    this.padding,
    this.onPressed,
    required this.child,
  });

  final int? id;
  final EdgeInsets? padding;
  final Function()? onPressed;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: padding ?? const EdgeInsets.all(8.0),
        child: OutlinedButton(
          onPressed: onPressed,
          style: ButtonStyle(
            side: MaterialStateProperty.all(
              const BorderSide(
                color: AppColor.primary,
                width: 1.0,
                style: BorderStyle.solid,
              ),
            ),
          ),
          child: child,
        ),
      ),
    );
  }
}
