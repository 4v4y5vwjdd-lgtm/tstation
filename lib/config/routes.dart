import 'package:flutter/material.dart';

import '../screens/authentication/authentication.dart';
import '../screens/home/home.dart';

Map<String, WidgetBuilder> routes = {
  '/index': (context) => const HomeScreen(),
  '/login': (context) => const AuthenticationScreen(),
};
