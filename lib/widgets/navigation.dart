import 'dart:io';

import 'package:double_back_to_close_app/double_back_to_close_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:get_it/get_it.dart';

import '../config/definition.dart';
import '../enums/sorting_order.dart';
import '../l10n/l10n.dart';
import '../models/search_query.dart';
import '../models/user.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/search/enums/sorting_option.dart';
import '../screens/search/search_result_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/user_profile/profile_screen.dart';
import '../screens/user_profile/settings/setting_screen.dart';
import '../styles/color.dart';
import '../utils/dialog.dart';
import '../../../utils/toast.dart';
import 'popup_menu.dart';
import 'screen/deal_list_screen.dart';

GetIt _getIt = GetIt.instance;

class DealAppLayout extends StatefulWidget {
  DealAppLayout({super.key, required this.index});
  final int index;

  final List<Widget> pages = [
    const HomeScreen(),
    const SearchScreen(),
    const DealListScreen(key: ValueKey('latest'), option: SortingOption.time),
    const DealListScreen(key: ValueKey('nearby'), option: SortingOption.distance),
    const UserProfileScreen()
  ];

  @override
  State<DealAppLayout> createState() => _DealAppLayoutState();
}

class _DealAppLayoutState extends State<DealAppLayout> {
  int _currentIndex = 0;
  int lastTime = 0;
  DateTime? currentBackPressTime;
  final TextEditingController _keywordController = TextEditingController();
  @override
  void initState() {
    _currentIndex = widget.index;
    setState(() {});
    super.initState();
  }

  late List<PopupMenuEntry> popupMenuItems = [
    PopupMenuItem(
      value: 0,
      onTap: () {
        countrySwitch(context);
      },
      child: Row(
        children: [
          Image.asset(
            'assets/images/btn/near_inactive.png',
            height: 18,
            width: 18,
          ),
          const SizedBox(
            width: 3,
          ),
          Text(
            AppLocalization.currentCountryCode == '1' ? '香港' : '中國',
            style: const TextStyle(fontSize: 15),
          ),
          const SizedBox(
            width: 5,
          ),
          const Icon(
            Icons.keyboard_arrow_down_outlined,
            color: AppColor.primary,
            size: 18,
          ),
        ],
      ),
    ),
    const PopupMenuDivider(
      height: 5,
    ),
    PopupMenuItem(
      value: 1,
      onTap: () {
        if (_getIt.get<User>().isLoggedIn) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => DealAppLayout(index: 4),
            ),
            (route) => false,
          );
        } else {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const AuthenticationScreen(),
            ),
          );
        }
      },
      child: Row(
        children: [
          Image.asset(
            'assets/images/btn/user_inactive.png',
            height: 15,
            width: 15,
          ),
          const SizedBox(
            width: 5,
          ),
          const Text(
            '我的',
            style: TextStyle(fontSize: 15),
          ),
        ],
      ),
    ),
    const PopupMenuDivider(
      height: 5,
    ),
    PopupMenuItem(
      value: 2,
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const SettingScreen(),
          ),
        );
      },
      child: Row(
        children: [
          Icon(
            Icons.settings,
            color: AppColor.paragraph,
            size: 15,
          ),
          const SizedBox(
            width: 5,
          ),
          Text(
            L10n.of(context)!.setting,
            style: const TextStyle(fontSize: 15),
          ),
        ],
      ),
    ),
    const PopupMenuDivider(
      height: 5,
    ),
    PopupMenuItem(
      value: 3,
      onTap: () {
        languageSwitch(context);
      },
      child: Row(
        children: [
          Icon(
            Icons.language,
            color: AppColor.paragraph,
            size: 15,
          ),
          const SizedBox(
            width: 5,
          ),
          Text(
            L10n.of(context)!.language,
            style: const TextStyle(fontSize: 15),
          ),
        ],
      ),
    ),
    if (_getIt.get<User>().isLoggedIn) ...[
      const PopupMenuDivider(
        height: 5,
      ),
      PopupMenuItem(
        value: 4,
        onTap: () {
          _getIt.get<User>().logout();
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => DealAppLayout(index: 0),
            ),
          );
        },
        child: Row(
          children: [
            Icon(
              Icons.logout,
              color: AppColor.paragraph,
              size: 15,
            ),
            const SizedBox(
              width: 5,
            ),
            Text(
              L10n.of(context)!.logout,
              style: const TextStyle(fontSize: 15),
            ),
          ],
        ),
      ),
    ]
  ];

  @override
  Widget build(BuildContext context) {
    return PopScope(
      key: ValueKey(DateTime.timestamp()),
      canPop: false,
      onPopInvoked: (didPop) {
        if (!Platform.isAndroid) SystemNavigator.pop();
        DateTime now = DateTime.now();
        if (currentBackPressTime == null || now.difference(currentBackPressTime!) > const Duration(seconds: 2)) {
          currentBackPressTime = now;
          AppToast.warn(L10n.of(context)!.pressAgainToQuit);
          return;
        }
        setState(() {
          currentBackPressTime = null;
        });
        SystemNavigator.pop();
      },
      child: Scaffold(
        appBar: AppBar(
          elevation: 2,
          backgroundColor: Colors.white,
          leading: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Image.asset('assets/images/icon_100.png'),
          ),
          title: SizedBox(
            height: 40,
            child: TextField(
              controller: _keywordController,
              textAlignVertical: TextAlignVertical.center,
              onChanged: (value) {
                // Change icon
                setState(() {});
              },
              onSubmitted: (value) {
                if (value != '') {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => SearchResultScreen(
                        query: SearchQuery(
                          keyword: value,
                          radius: 0,
                          sortingOptions: Map.fromIterable(
                            SortingOption.values,
                            value: (e) => SortingOrder.none,
                          ),
                        ),
                      ),
                    ),
                  );
                }
              },
              decoration: InputDecoration(
                hintText: L10n.of(context)!.findSomeGoodStuff,
                hintStyle: const TextStyle(fontSize: 14),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(5)),
                ),
                suffixIcon: IconButton(
                  icon: _keywordController.text != '' ? const Icon(Icons.close) : const Icon(Icons.search),
                  iconSize: 16.0,
                  onPressed: () {
                    if (_keywordController.text != '') {
                      _keywordController.clear();
                      setState(() {});
                    }
                  },
                ),
              ),
            ),
          ),
          actions: [
            _currentIndex == 4
                ? IconButton(
                    icon: const Icon(
                      Icons.settings,
                      color: AppColor.primary,
                    ),
                    onPressed: () => Navigator.of(context).push(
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
        body: widget.pages[_currentIndex],
        resizeToAvoidBottomInset: false,
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColor.primary,
          unselectedItemColor: AppColor.disabled,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: Image.asset(
                'assets/images/btn/home_inactive.png',
                height: 18,
              ),
              activeIcon: Image.asset(
                'assets/images/btn/home.png',
                height: 18,
              ),
              label: L10n.of(context)!.home,
            ),
            BottomNavigationBarItem(
              icon: Image.asset(
                'assets/images/btn/search_inactive.png',
                height: 18,
              ),
              activeIcon: Image.asset(
                'assets/images/btn/search.png',
                height: 18,
              ),
              label: L10n.of(context)!.search,
            ),
            BottomNavigationBarItem(
              icon: Image.asset(
                'assets/images/icon_100.png',
                height: 20,
              ),
              label: L10n.of(context)!.latest,
            ),
            BottomNavigationBarItem(
              icon: Image.asset(
                'assets/images/btn/near_inactive.png',
                height: 18,
              ),
              activeIcon: Image.asset(
                'assets/images/btn/near.png',
                height: 18,
              ),
              label: L10n.of(context)!.nearby,
            ),
            BottomNavigationBarItem(
              icon: Image.asset(
                'assets/images/btn/user_inactive.png',
                height: 18,
              ),
              activeIcon: Image.asset(
                'assets/images/btn/user.png',
                height: 18,
              ),
              label: L10n.of(context)!.profile,
            ),
          ],
          currentIndex: _currentIndex,
          onTap: _onItemClick,
        ),
      ),
    );
  }

  void _onItemClick(int index) {
    if (!_getIt<User>().isLoggedIn && widget.pages[index] is UserProfileScreen) {
      Navigator.pushNamed(context, '/login');
    } else {
      setState(() {
        _currentIndex = index;
      });
    }
  }
}
