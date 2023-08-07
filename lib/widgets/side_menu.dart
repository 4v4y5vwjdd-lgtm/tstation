import 'package:deal/models/user.dart';
import 'package:deal/screens/authentication/authentication_screen.dart';
import 'package:flutter/material.dart';

import '../main.dart';

class RightSlideMenu extends StatelessWidget {
  const RightSlideMenu({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: MediaQuery.of(context).size.width * 0.6,
      child: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: <Widget>[
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Colors.green,
                image: DecorationImage(
                  image: AssetImage('assets/images/dealicon.png'),
                ),
              ),
              child: Text(
                'Side menu',
                style: TextStyle(color: Colors.white, fontSize: 25),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.input),
              title: Text('Welcome'),
              onTap: () => {},
            ),
            ListTile(
              leading: const Icon(Icons.verified_user),
              title: Text('Profile'),
              onTap: () => {Navigator.of(context).pop()},
            ),
            ListTile(
              leading: const Icon(Icons.settings),
              title: Text('Settings'),
              onTap: () => {Navigator.of(context).pop()},
            ),
            ListTile(
              leading: const Icon(Icons.border_color),
              title: Text('Feedback'),
              onTap: () => {Navigator.of(context).pop()},
            ),
            getIt<User>().isLoggedIn
                ? ListTile(
                    leading: const Icon(Icons.exit_to_app),
                    title: Text('Logout'),
                    onTap: () {
                      getIt.get<User>().logout();
                      Scaffold.of(context).closeEndDrawer();
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) {
                            return const AuthenticationScreen();
                          },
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
