import 'package:flutter/material.dart';

class PopupMenu extends StatelessWidget {
  final List<PopupMenuItem> items;
  const PopupMenu({super.key, required this.items});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(5),
      ),
      icon: const Icon(
        Icons.more_vert,
        color: Colors.white,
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
