import 'package:flutter/material.dart';

class PopupMenu extends StatelessWidget {
  final List<PopupMenuItem> items;
  final Color? iconColor;
  const PopupMenu({
    super.key,
    required this.items,
    this.iconColor = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5),
      ),
      icon: Icon(
        Icons.more_vert,
        color: iconColor,
      ),
      position: PopupMenuPosition.under,
      itemBuilder: (BuildContext context) {
        return items.map((item) {
          return PopupMenuItem(
            value: item.value,
            child: item.child,
          );
        }).toList();
      },
      onSelected: (value) {
        final selectedItem = items.firstWhere((item) => item.value == value);
        selectedItem.onTap?.call(); // Call the corresponding action for the selected item
      },
    );
  }
}
