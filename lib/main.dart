import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'package:deal/config/routes.dart';
import 'package:deal/config/definition.dart' as def;
import 'package:deal/widgets/bottom_nav_bar.dart';

import 'l10n/l10n.dart';
import 'models/user.dart';

GetIt getIt = GetIt.instance;

void main() {
  getIt.registerSingleton<User>(User());
  runApp(const DealApp());
}

class DealApp extends StatefulWidget {
  const DealApp({super.key});

  @override
  State<DealApp> createState() => _DealAppState();

  /// Sets the locale of the app to the specified [newLocale].
  static void setLocale(BuildContext context, Locale newLocale) {
    _DealAppState? state = context.findAncestorStateOfType<_DealAppState>();
    state!.setLocale(newLocale);
  }
}

class _DealAppState extends State<DealApp> {
  Locale _locale = def.defaultLocale;

  void setLocale(Locale value) => setState(() => _locale = value);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'UdealIdeal',
      locale: _locale,
      localizationsDelegates: L10n.localizationsDelegates,
      supportedLocales: L10n.supportedLocales,
      theme: ThemeData(
        primarySwatch: def.AppColor.theme,
      ),
      home: DealAppLayout(),
      routes: routes,
    );
  }
}
