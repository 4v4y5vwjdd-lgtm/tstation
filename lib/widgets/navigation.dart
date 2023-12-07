import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:get_it/get_it.dart';

import '../l10n/l10n.dart';
import '../models/user.dart';
import '../screens/home/home_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/user_profile/profile_screen.dart';
import '../screens/user_profile/settings/setting_screen.dart';
import '../styles/color.dart';
import '../widgets/side_menu.dart';
import '../../../utils/toast.dart';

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
            Builder(
              builder: (BuildContext context) {
                return IconButton(
                  icon: _currentIndex == 4
                      ? const Icon(
                          Icons.settings,
                          color: AppColor.primary,
                        )
                      : const Icon(
                          Icons.more_horiz,
                          color: AppColor.primary,
                        ),
                  onPressed: () => _currentIndex == 4
                      ? Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const SettingScreen(),
                          ),
                        )
                      : Scaffold.of(context).openEndDrawer(),
                );
              },
            )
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
