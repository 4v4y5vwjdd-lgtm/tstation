import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:material_dialogs/dialogs.dart';
import 'package:material_dialogs/shared/types.dart';

import '../config/definition.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/user.dart';

import '../screens/user_profile/settings/setting_screen.dart';
import '../services/local_storage.dart';
import '../styles/color.dart';
import 'navigation.dart';

GetIt _getIt = GetIt.instance;

class RightSlideMenu extends StatefulWidget {
  const RightSlideMenu({super.key});

  @override
  State<RightSlideMenu> createState() => _RightSlideMenuState();
}

class _RightSlideMenuState extends State<RightSlideMenu> {
  LocalStorage lstorage = GetIt.instance.get<LocalStorage>();
  @override
  Widget build(BuildContext context) {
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
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.verified_user),
              title: const Text('Profile'),
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            // ListTile(
            //   leading: const Icon(Icons.settings),
            //   title: const Text('Settings'),
            //   onTap: () {
            //     Navigator.of(context).pop();
            //   },
            // ),
            ListTile(
              leading: const Icon(Icons.border_color),
              title: const Text('Feedback'),
              onTap: () {
                Navigator.of(context).pop();
              },
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: Text(L10n.of(context)!.setting),
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const SettingScreen(),
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.translate),
              title: Text(L10n.of(context)!.language),
              onTap: () {
                Dialogs.materialDialog(
                  context: context,
                  title: '設置語言',
                  titleStyle: const TextStyle(
                    color: AppColor.primary,
                    fontSize: 18,
                  ),
                  customViewPosition: CustomViewPosition.BEFORE_ACTION,
                  customView: Column(
                    children: [
                      Divider(
                        color: AppColor.paragraph,
                        height: 0,
                      ),
                      TextButton(
                        child: Text(
                          L10n.of(context)!.zhHk,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        onPressed: () {
                          DealApp.setLocale(context, const Locale('zh', 'HK'));
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
                          });
                          lstorage.write(key: 'lang', value: 'zhHK');
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (context) => DealAppLayout(index: 0),
                            ),
                            (route) => false,
                          );
                        },
                      ),
                      Divider(
                        color: AppColor.paragraph,
                        height: 0,
                      ),
                      TextButton(
                        child: Text(
                          L10n.of(context)!.zhCH,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        onPressed: () {
                          DealApp.setLocale(context, const Locale('zh'));
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
                          });
                          lstorage.write(key: 'lang', value: 'zh');
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (context) => DealAppLayout(index: 0),
                            ),
                            (route) => false,
                          );
                        },
                      ),
                      Divider(
                        color: AppColor.paragraph,
                        height: 0,
                      ),
                      TextButton(
                        child: Text(
                          L10n.of(context)!.en,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        onPressed: () {
                          DealApp.setLocale(context, const Locale('en'));
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
                          });
                          lstorage.write(key: 'lang', value: 'en');
                          Navigator.of(context).pushAndRemoveUntil(
                            MaterialPageRoute(
                              builder: (context) => DealAppLayout(index: 0),
                            ),
                            (route) => false,
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
            _getIt<User>().isLoggedIn
                ? ListTile(
                    leading: const Icon(Icons.exit_to_app),
                    title: Text(L10n.of(context)!.logout),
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
