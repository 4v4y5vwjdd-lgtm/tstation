import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';

import '../config/definition.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/user.dart';

import 'navigation.dart';

GetIt _getIt = GetIt.instance;

class RightSlideMenu extends StatefulWidget {
  const RightSlideMenu({super.key});

  @override
  State<RightSlideMenu> createState() => _RightSlideMenuState();
}

class _RightSlideMenuState extends State<RightSlideMenu> {
  @override
  Widget build(BuildContext context) {
    final word = L10n.of(context);
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.6,
      child: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            DrawerHeader(
              decoration: const BoxDecoration(
                color: Colors.white,
                image: DecorationImage(
                  image: AssetImage('assets/images/icon_100.png'),
                ),
              ),
              child: Container(),
            ),
            ListTile(
              leading: const Icon(Icons.input),
              title: const Text('Welcome'),
              onTap: () => {},
            ),
            ListTile(
              leading: const Icon(Icons.verified_user),
              title: const Text('Profile'),
              onTap: () => {Navigator.of(context).pop()},
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: const Text('Settings'),
              onTap: () => {Navigator.of(context).pop()},
            ),
            ListTile(
              leading: const Icon(Icons.border_color),
              title: const Text('Feedback'),
              onTap: () => {Navigator.of(context).pop()},
            ),
            ListTile(
              leading: const Icon(Icons.translate),
              title: Text(word!.language),
              onTap: () => {
                showDialog(
                  context: context,
                  builder: (BuildContext context) {
                    return AlertDialog(
                      actions: [
                        Align(
                          alignment: Alignment.center,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextButton(
                                child: Text(word.en),
                                onPressed: () {
                                  DealApp.setLocale(context, const Locale('en'));
                                  AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
                                  Navigator.of(context).pop();
                                  Navigator.of(context).pop();
                                  print(AppLocalization.currentLocale?.locale.toString());
                                  setState(() {});
                                },
                              ),
                              TextButton(
                                child: Text(word.zhCH),
                                onPressed: () {
                                  DealApp.setLocale(context, const Locale('zh'));
                                  AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
                                  Navigator.of(context).pop();
                                  Navigator.of(context).pop();
                                  setState(() {});
                                },
                              ),
                              TextButton(
                                child: Text(word.zhHk),
                                onPressed: () {
                                  DealApp.setLocale(context, const Locale('zh', 'HK'));
                                  AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
                                  Navigator.of(context).pop();
                                  Navigator.of(context).pop();
                                  setState(() {});
                                },
                              ),
                            ],
                          ),
                        )
                      ],
                    );
                  },
                )
              },
            ),
            _getIt<User>().isLoggedIn
                ? ListTile(
                    leading: const Icon(Icons.exit_to_app),
                    title: Text(word.logout),
                    onTap: () {
                      _getIt.get<User>().logout();
                      Scaffold.of(context).closeEndDrawer();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => DealAppLayout(index: 0),
                        ),
                      );
                    },
                  )
                : Container(),
          ],
        ),
      ),
    );
  }
}
