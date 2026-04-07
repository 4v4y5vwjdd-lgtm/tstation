import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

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
      data: Theme.of(context).copyWith(
        dividerColor: AppColor.paragraph.withOpacity(0.4),
        canvasColor: Colors.white,
        textTheme: GoogleFonts.getTextTheme(Global.settings['google_font_family']),
      ),
      child: PopupMenuButton(
        surfaceTintColor: Colors.white,
        elevation: 0,
        padding: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          side: BorderSide(
            width: 0.3,
            color: AppColor.paragraph,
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
              .firstWhereOrNull((item) => item.runtimeType == PopupMenuItem ? (item as PopupMenuItem).value == value : false);
          if (selectedItem.runtimeType == PopupMenuItem) {
            (selectedItem as PopupMenuItem).onTap?.call(); // Call the corresponding action for the selected item
          }
        },
      ),
    );
  }
}
