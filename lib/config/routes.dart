import 'package:deal/screens/home.dart';
import 'package:deal/screens/login.dart';
import 'package:flutter/material.dart';

Map<String, WidgetBuilder> routes = {
  '/index': (context) => const HomeScreen(),
  '/login': (context) => const AuthenticationScreen(),
};
