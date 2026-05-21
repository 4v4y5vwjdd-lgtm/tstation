import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../config/definition.dart';
import '../l10n/l10n.dart';
import '../services/local_storage.dart';
import '../styles/color.dart';
import '../utils/deal.dart';
import 'keyword_box.dart';
import 'popup_menu.dart';
import 'preset_address/preset_address_selection_screen.dart';

/// 首頁頂部導航：左側地區、中間搜尋框、右側三點選單。
class HomeAppbarSearch extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppbarSearch({
    super.key,
    required this.currentCountry,
    required this.hintText,
    required this.onSearchSubmitted,
    required this.popupMenuItems,
    this.onAfterLocationChanged,
    this.actions,
  });

  final Map<String, dynamic> currentCountry;
  final String hintText;
  final void Function(String keyword) onSearchSubmitted;
  final List<PopupMenuEntry<dynamic>> popupMenuItems;
  final VoidCallback? onAfterLocationChanged;
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final showHomeAreaSwitcher = isHomeAreaVisible();

    return AppBar(
      elevation: 2,
      backgroundColor: Colors.white,
      titleSpacing: 0,
      automaticallyImplyLeading: false,
      leadingWidth: showHomeAreaSwitcher ? null : 0,
      leading: showHomeAreaSwitcher
          ? GestureDetector(
              onTap: () {
                final lstorage = GetIt.instance.get<LocalStorage>();
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => PresetAddressSelectionScreen(
                      max: 1,
                      countryCode: AppLocalization.currentCountryCode!,
                      submitType: SubmitType.appLocation,
                      onSubmit: (option) async {
                        if (option != null) {
                          await lstorage.write(
                            key: 'location',
                            value: jsonEncode(option.toJson()),
                          );
                          await lstorage.write(
                            key: 'country',
                            value: option.countryCode.toString(),
                          );
                          AppLocalization.currentCountryCode =
                              option.countryCode.toString();
                          AppLocalization.locationMap = option.toJson();
                        } else {
                          if (await lstorage.read(key: 'location') != null) {
                            await lstorage.delete(key: 'location');
                          }
                          AppLocalization.locationMap = null;
                          if (!context.mounted) return;
                        }
                        if (onAfterLocationChanged != null) {
                          onAfterLocationChanged!();
                        }
                      },
                    ),
                  ),
                );
              },
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppLocalization.locationMap == null
                        ? displayCountryName(currentCountry)
                        : locationName(AppLocalization.locationMap!),
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColor.title,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(right: 3.0),
                    child: Icon(
                      Icons.keyboard_arrow_down_outlined,
                      color: AppColor.primary,
                      size: 16,
                    ),
                  ),
                ],
              ),
            )
          : null,
      title: Padding(
        padding: EdgeInsets.only(left: showHomeAreaSwitcher ? 0 : 12),
        child: SizedBox(
          height: 40,
          child: KeywordBox(
            minListHeight: 40.0,
            maxListHeight: 160,
            hintText: hintText,
            onSubmitted: onSearchSubmitted,
          ),
        ),
      ),
      actions: actions ??
          [
            PopupMenu(
              iconColor: AppColor.primary,
              items: popupMenuItems,
            ),
          ],
    );
  }
}
