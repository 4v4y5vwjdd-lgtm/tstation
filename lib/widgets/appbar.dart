import 'package:flutter/material.dart';

import '../config/definition.dart';
import '../enums/order_status.dart';
import '../enums/sorting_order.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/app_notification.dart';
import '../models/optional.dart';
import '../models/search_query.dart';
import '../services/local_storage.dart';
import '../screens/search/enums/sorting_option.dart';
import '../utils/market_search_history.dart';
import 'package:get_it/get_it.dart';
import '../screens/search/search_result_screen.dart';
import '../screens/search/search_screen.dart' show SearchType;
import '../screens/settings/setting_screen.dart';
import '../styles/color.dart';
import '../styles/material_icon_assets.dart';

import 'home_appbar_search.dart';
import 'navigation.dart';
import 'popup_menu.dart';

/// TODO: refactor
PreferredSizeWidget buildAppBar(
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

  if (index == 0 || index == 4) {
    return HomeAppbarSearch(
      currentCountry: currentCountry,
      hintText: L10n.of(ctx)!.findSomeGoodStuff,
      popupMenuItems: popupMenuItems,
      onAfterLocationChanged: () {
        Navigator.of(navigatorKey.currentContext!).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => const DealAppLayout(index: 0),
          ),
              (route) => false,
        );
      },
      onSearchSubmitted: (value) async {
        final keyword = value.trim();
        if (keyword.isNotEmpty) {
          await MarketSearchHistory.addRecent(
            GetIt.instance.get<LocalStorage>(),
            keyword,
          );
        }
        if (!navigatorKey.currentContext!.mounted) return;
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
      actions: index == 4
          ? [
        IconButton(
  if (index == 0 || index == 4) {
    return HomeAppbarSearch(
      currentCountry: currentCountry,
      hintText: L10n.of(ctx)!.findSomeGoodStuff,
      popupMenuItems: popupMenuItems,
      onAfterLocationChanged: () {
        Navigator.of(navigatorKey.currentContext!).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => const DealAppLayout(index: 0),
          ),
              (route) => false,
        );
      },
      onSearchSubmitted: (value) {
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
      actions: index == 4
          ? [
        IconButton(
          icon: ColorFiltered(
            colorFilter: ColorFilter.mode(AppColor.primary, BlendMode.srcIn),
            child: Image.asset(
              MaterialIconAssets.settingsMenu,
              width: 24,
              height: 24,
              fit: BoxFit.contain,
            ),
          ),
          onPressed: () => Navigator.of(navigatorKey.currentContext!).push(
            MaterialPageRoute(
              builder: (context) => const SettingScreen(),
            ),
          ),
        ),
      ]
          : null,
    );
  }

  final Map<int, PreferredSizeWidget> appbar = {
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
  return appbar[index] ??
      HomeAppbarSearch(
        currentCountry: currentCountry,
        hintText: L10n.of(ctx)!.findSomeGoodStuff,
        popupMenuItems: popupMenuItems,
        onAfterLocationChanged: () {
          Navigator.of(navigatorKey.currentContext!).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => const DealAppLayout(index: 0),
            ),
                (route) => false,
          );
        },
        onSearchSubmitted: (value) {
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
      );
}
