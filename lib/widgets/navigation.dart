import 'dart:io';

import 'package:collection/collection.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:get_it/get_it.dart';

import '../config/definition.dart';
import '../l10n/l10n.dart';
import '../models/user.dart';
import '../screens/home/home_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/user_profile/profile_screen.dart';
import '../screens/user_profile/settings/setting_screen.dart';
import '../styles/color.dart';
import '../utils/dialog.dart';
import '../widgets/side_menu.dart';
import '../../../utils/toast.dart';
import 'popup_menu.dart';

GetIt _getIt = GetIt.instance;

class DealAppLayout extends StatefulWidget {
  DealAppLayout({super.key, required this.index});
  final int index;

  final List<Widget> pages = [
    const HomeScreen(),
    const SearchScreen(),
    const Placeholder(color: Colors.red),
    const Placeholder(color: Colors.blue),
    const UserProfileScreen()
  ];

  @override
  State<DealAppLayout> createState() => _DealAppLayoutState();
}

class _DealAppLayoutState extends State<DealAppLayout> {
  int _currentIndex = 0;
  int lastTime = 0;
  @override
  void initState() {
    _currentIndex = widget.index;
    super.initState();
  }

  late List<PopupMenuItem> popupMenuItems = [
    PopupMenuItem(
      value: 0,
      onTap: () {
        countrySwitch(context);
      },
      child: Row(
        children: [
          const Icon(
            Icons.location_on,
            size: 15,
          ),
          Text(
            AppLocalization.currentCountryCode == '1' ? '香港' : '中國',
            style: const TextStyle(fontSize: 14),
          ),
          const Icon(
            Icons.keyboard_arrow_down_outlined,
            color: AppColor.primary,
            size: 18,
          ),
        ],
      ),
    ),
    PopupMenuItem(
      value: 1,
      onTap: () {
        countrySwitch(context);
      },
      child: Row(
        children: [
          Image.asset(
            'assets/images/btn/user.png',
            height: 15,
          ),
          const Text(
            '我的',
            style: TextStyle(fontSize: 14),
          ),
          const SizedBox(
            width: 18,
          ),
        ],
      ),
    ),
    PopupMenuItem(
      value: 2,
      onTap: () {
        countrySwitch(context);
      },
      child: Row(
        children: [
          const Icon(
            Icons.location_on,
            size: 15,
          ),
          Text(
            AppLocalization.currentCountryCode == '1' ? '香港' : '中國',
            style: const TextStyle(fontSize: 14),
          ),
          const Icon(
            Icons.keyboard_arrow_down_outlined,
            color: AppColor.primary,
            size: 18,
          ),
        ],
      ),
    ),
    PopupMenuItem(
      value: 3,
      onTap: () {
        countrySwitch(context);
      },
      child: Row(
        children: [
          const Icon(
            Icons.location_on,
            size: 15,
          ),
          Text(
            AppLocalization.currentCountryCode == '1' ? '香港' : '中國',
            style: const TextStyle(fontSize: 14),
          ),
          const Icon(
            Icons.keyboard_arrow_down_outlined,
            color: AppColor.primary,
            size: 18,
          ),
        ],
      ),
    ),
    PopupMenuItem(
      value: 4,
      onTap: () {
        countrySwitch(context);
      },
      child: Row(
        children: [
          const Icon(
            Icons.location_on,
            size: 15,
          ),
          Text(
            AppLocalization.currentCountryCode == '1' ? '香港' : '中國',
            style: const TextStyle(fontSize: 14),
          ),
          const Icon(
            Icons.keyboard_arrow_down_outlined,
            color: AppColor.primary,
            size: 18,
          ),
        ],
      ),
    ),
  ];

  late Map<String, Function> popupButton = {
    (AppLocalization.currentCountryCode == '1' ? '香港' : '中國'): () {
      countrySwitch(context);
    },
    '我的': () {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => DealAppLayout(index: 4),
        ),
        (route) => false,
      );
    },
    L10n.of(context)!.setting: () {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const SettingScreen(),
        ),
      );
    },
    L10n.of(context)!.language: () {
      languageSwitch(context);
    },
    if (_getIt.get<User>().isLoggedIn)
      L10n.of(context)!.logout: () {
        _getIt.get<User>().logout();
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => DealAppLayout(index: 0),
          ),
        );
      },
  };

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        if (!Platform.isAndroid) {
          return true;
        }
        int diff = DateTime.now().second - lastTime;
        if (diff >= 0 && diff < 2) {
          lastTime = 0;
          SystemNavigator.pop();
          return true;
        } else {
          lastTime = DateTime.now().second;
          AppToast.warn(L10n.of(context)!.pressAgainToQuit);
          return false;
        }
      },
      child: Scaffold(
        endDrawer: const RightSlideMenu(),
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
              textAlignVertical: TextAlignVertical.center,
              decoration: InputDecoration(
                hintText: '找好東西...',
                hintStyle: const TextStyle(fontSize: 14),
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(5)),
                ),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  iconSize: 16.0,
                  onPressed: () {
                    // Perform the search query here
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
                    // items: popupMenuItems,
                    items: popupButton.entries
                        .mapIndexed((index, entry) {
                          String key = entry.key;
                          void Function()? value = entry.value as void Function()?;

                          return MapEntry(
                            index,
                            PopupMenuItem(
                              value: index,
                              onTap: value,
                              child: Row(
                                children: [
                                  Text(
                                    key,
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        })
                        .map((entry) => entry.value)
                        .toList(),
                  ),
          ],
        ),
        body: widget.pages[_currentIndex],
        bottomNavigationBar: BottomNavigationBar(
          type: BottomNavigationBarType.fixed,
          selectedItemColor: AppColor.primary,
          unselectedItemColor: AppColor.disabled,
          showSelectedLabels: true,
          showUnselectedLabels: true,
          items: <BottomNavigationBarItem>[
            BottomNavigationBarItem(
              icon: const Icon(Icons.home),
              label: L10n.of(context)!.home,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.search),
              label: L10n.of(context)!.search,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.new_releases_rounded),
              label: L10n.of(context)!.latest,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.location_on),
              label: L10n.of(context)!.nearby,
            ),
            BottomNavigationBarItem(
              icon: const Icon(Icons.person),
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
