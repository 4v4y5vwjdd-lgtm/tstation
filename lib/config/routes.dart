import 'package:flutter/material.dart';

import '../screens/authentication/authentication_screen.dart';
import '../screens/home/home_screen.dart';

Map<String, WidgetBuilder> routes = {
  '/index': (context) => const HomeScreen(),
  '/login': (context) => const AuthenticationScreen(),
};
