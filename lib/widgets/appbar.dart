import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../config/definition.dart';
import '../enums/order_status.dart';
import '../enums/sorting_order.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/app_notification.dart';
import '../models/optional.dart';
import '../models/search_query.dart';
import '../screens/search/enums/sorting_option.dart';
import '../screens/search/search_result_screen.dart';
import '../screens/search/search_screen.dart' show SearchType;
import '../screens/settings/setting_screen.dart';
import '../services/local_storage.dart';
import '../styles/color.dart';
import '../styles/material_icon_assets.dart';
import '../utils/deal.dart';

import 'keyword_box.dart';
import 'navigation.dart';
import 'popup_menu.dart';
import 'preset_address/preset_address_selection_screen.dart';

/// TODO: refactor
AppBar buildAppBar(
    int index,
    List<PopupMenuEntry<dynamic>> popupMenuItems,
    Map<String, dynamic> currentCountry, {
      int? lastIndex,
    }) {
  final ctx = navigatorKey.currentContext!;
  if (index == 1 && lastIndex == null) {
    return AppBar(
      backgroundColor: AppColor.primary,
      titleSpacing: 0,
      automaticallyImplyLeading: false,
      title: Text(
        L10n.of(ctx)!.platformGuide,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
        ),
      ),
      centerTitle: true,
      elevation: 2,
    );
  }

  final showHomeAreaSwitcher = isHomeAreaVisible();

  Map<int, AppBar> appbar = {
    0: AppBar(
      elevation: 2,
      backgroundColor: Colors.white,
      titleSpacing: 0,
      automaticallyImplyLeading: false,
      leadingWidth: showHomeAreaSwitcher ? null : 0,
      leading: showHomeAreaSwitcher
          ? GestureDetector(
        onTap: () {
          LocalStorage lstorage = GetIt.instance.get<LocalStorage>();
          Navigator.of(navigatorKey.currentContext!).push(
            MaterialPageRoute(
              builder: (context) => PresetAddressSelectionScreen(
                max: 1,
                countryCode: AppLocalization.currentCountryCode!,
                submitType: SubmitType.appLocation,
                onSubmit: (option) async {
                  if (option != null) {
                    lstorage.write(key: 'location', value: jsonEncode(option.toJson()));
                    lstorage.write(key: 'country', value: option.countryCode.toString());
                    AppLocalization.currentCountryCode = option.countryCode.toString();
                    AppLocalization.locationMap = option.toJson();
                  } else {
                    if (await lstorage.read(key: 'location') != null) {
                      lstorage.delete(key: 'location');
                    }
                    AppLocalization.locationMap = null;
                    if (!context.mounted) return;
                  }
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const DealAppLayout(index: 0),
                    ),
                        (route) => false,
                  );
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
              AppLocalization.locationMap == null ? displayCountryName(currentCountry) : locationName(AppLocalization.locationMap!),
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
            hintText: L10n.of(navigatorKey.currentContext!)!.findSomeGoodStuff,
            onSubmitted: (value) {
              Navigator.of(navigatorKey.currentContext!).push(
                MaterialPageRoute(
                  builder: (context) {
                    SearchQuery query = SearchQuery(
                      sortingOptions: Map.fromIterable(
                        SortingOption.values,
                        value: (e) => SortingOrder.none,
                      ),
                    );
                    query = query.copyWith(
                      keyword: Optional(value),
                      status: Optional(OrderStatus.dealerApply),
                    );
                    return SearchResultScreen(
                      type: SearchType.all,
                      query: query,
                      onFilter: (type) {
                        replaceWithHomeAndOpenSearch(
                          navigatorKey.currentContext!,
                          keyword: value,
                          type: type,
                        );
                      },
                    );
                  },
                ),
              );
            },
          ),
        ),
      ),
      actions: [
        index == 4
            ? IconButton(
          icon: ColorFiltered(
            colorFilter:
            ColorFilter.mode(AppColor.primary, BlendMode.srcIn),
            child: Image.asset(
              MaterialIconAssets.settingsMenu,
              width: 24,
              height: 24,
              fit: BoxFit.contain,
            ),
          ),
          onPressed: () =>
              Navigator.of(navigatorKey.currentContext!).push(
                MaterialPageRoute(
                  builder: (context) => const SettingScreen(),
                ),
              ),
        )
            : PopupMenu(
          iconColor: AppColor.primary,
          items: popupMenuItems,
        ),
      ],
    ),
    1: AppBar(
      backgroundColor: AppColor.primary,
      actions: [
        PopupMenu(
          iconColor: Colors.white,
          items: popupMenuItems,
        )
      ],
      titleSpacing: 0,
      automaticallyImplyLeading: false,
      leading: IconButton(
        icon: const Icon(
          Icons.arrow_back_ios,
          color: Colors.white,
          size: 20,
        ),
        onPressed: () {
          if (lastIndex != null) {
            Navigator.of(navigatorKey.currentContext!).pushAndRemoveUntil(
              PageRouteBuilder(
                pageBuilder: (context, animation1, animation2) => DealAppLayout(index: lastIndex),
                transitionDuration: Duration.zero,
                reverseTransitionDuration: Duration.zero,
              ),
                  (route) => false,
            );
          }
        },
      ),
      title: Text(
        L10n.of(navigatorKey.currentContext!)!.search,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
        ),
      ),
      centerTitle: true,
      elevation: 2,
    ),
    3: AppBar(
      backgroundColor: AppColor.primary,
      actions: [
        TextButton(
          onPressed: () async {
            await AppNotification.readAll().then((value) {
              Navigator.of(navigatorKey.currentContext!).pushAndRemoveUntil(
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) => const DealAppLayout(index: 3),
                  transitionDuration: Duration.zero,
                  reverseTransitionDuration: Duration.zero,
                ),
                    (route) => false,
              );
            });
          },
          child: Text(
            L10n.of(navigatorKey.currentContext!)!.markAllAsRead,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 12,
            ),
          ),
        ),
      ],
      titleSpacing: 0,
      automaticallyImplyLeading: false,
      title: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: L10n.of(navigatorKey.currentContext!)!.notification,
              style: const TextStyle(
                fontSize: 18,
              ),
            ),
            if (Global.notificationCount != null && Global.notificationCount! > 0)
              TextSpan(
                text: ' (${Global.notificationCount})',
                style: const TextStyle(
                  fontSize: 14,
                ),
              ),
          ],
          style: const TextStyle(
            color: Colors.white,
          ),
        ),
      ),
      centerTitle: true,
      elevation: 2,
    ),
  };
  return (appbar[index] ?? appbar[0])!;
}
