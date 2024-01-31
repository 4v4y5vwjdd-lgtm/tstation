import 'package:flutter/material.dart';

import '../config/definition.dart';
import '../styles/color.dart';

class PopupMenu extends StatelessWidget {
  final List<PopupMenuEntry> items;
  final Color? iconColor;
  const PopupMenu({
    super.key,
    required this.items,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: ThemeData(
        dividerColor: AppColor.paragraph.withOpacity(0.4),
        textTheme: Global.customTextTheme?.merge(
          const TextTheme(
            bodySmall: TextStyle(letterSpacing: -0.3),
            bodyMedium: TextStyle(letterSpacing: -0.3),
            bodyLarge: TextStyle(letterSpacing: -0.3),
          ),
        ),
      ),
      child: PopupMenuButton(
        elevation: 0,
        shape: RoundedRectangleBorder(
          side: BorderSide(
            width: 0.3,
            color: AppColor.paragraph.withOpacity(0.7),
          ),
          borderRadius: BorderRadius.circular(3),
        ),
        icon: Icon(
          Icons.more_vert,
          color: iconColor,
        ),
        position: PopupMenuPosition.under,
        itemBuilder: (BuildContext context) {
          return items.map<PopupMenuEntry>((item) {
            return item.runtimeType == PopupMenuItem
                ? PopupMenuItem(
                    value: (item as PopupMenuItem).value,
                    child: item.child,
                  )
                : item;
          }).toList();
        },
        onSelected: (value) {
          final selectedItem = items
              .firstWhere((item) => item.runtimeType == PopupMenuItem ? (item as PopupMenuItem).value == value : false);
          if (selectedItem.runtimeType == PopupMenuItem) {
            (selectedItem as PopupMenuItem).onTap?.call(); // Call the corresponding action for the selected item
          }
        },
      ),
    );
  }
}
