import 'package:flutter/material.dart';

import '../screens/home.dart';
import '../screens/authentication/authentication.dart';

Map<String, WidgetBuilder> routes = {
  '/index': (context) => const HomeScreen(),
  '/login': (context) => const AuthenticationScreen(),
};
