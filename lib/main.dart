import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:get_it/get_it.dart';

import 'config/routes.dart';
import 'config/definition.dart' as def;
import 'l10n/l10n.dart';
import 'models/user.dart';
import 'services/local_storage.dart';
import 'utils/network.dart' as netutils;
import 'utils/toast.dart' as toast;
import 'widgets/navigation.dart';

GetIt getIt = GetIt.instance;

Future<void> main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  await dotenv.load(fileName: ".env");
  getIt.registerSingleton<LocalStorage>(LocalStorage());
  getIt.registerSingleton<User>(await User.fromLocal());

  getIt<User>().logout();

  FlutterNativeSplash.remove(); // close the splash screen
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
    netutils.isOnline().then((isOnline) =>
        {if (!isOnline) toast.alert("未連接網路", length: Toast.LENGTH_LONG)});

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
