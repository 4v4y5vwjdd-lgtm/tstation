import 'package:flutter/material.dart';

import '../screens/authentication/authentication_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/user_profile/security_screen.dart';

Map<String, WidgetBuilder> routes = {
  '/index': (context) => const HomeScreen(),
  '/login': (context) => const AuthenticationScreen(),
  '/security': (context) => const SecurityScreen(),
};
