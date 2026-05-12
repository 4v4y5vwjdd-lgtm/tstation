import 'package:flutter/material.dart';

import '../styles/box_decoration.dart';
import '../styles/color.dart';

class LayoutBox extends StatelessWidget {
  final String? title;
  final Color? titleColor;
  final String? subtitle;
  final Widget? subtitleWidget;
  final Widget child;
  final Widget? titleTrailing;

  /// Generic layout container: rounded rect with shadow
  const LayoutBox({
    super.key,
    this.title,
    this.titleColor,
    required this.child,
    this.subtitle,
    this.subtitleWidget,
    this.titleTrailing
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: roundedBoxWithShadow,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (title != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title!,
                    style: TextStyle(
                      fontSize: 16,
                      color: titleColor ?? AppColor.title,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (subtitle != null && subtitleWidget == null)
                    Text(
                      subtitle!,
                      style: TextStyle(
                        color: AppColor.paragraph,
                        fontSize: 12,
                      ),
                    ),
                  if (subtitle == null && subtitleWidget != null) subtitleWidget!,
                  if(titleTrailing != null) titleTrailing!,
                ],
              ),
            ),
          child,
        ],
      ),
    );
  }
}
