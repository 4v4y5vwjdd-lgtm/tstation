import 'package:flutter/material.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import 'config/definition.dart';
import 'config/routes.dart';
import 'l10n/l10n.dart';
import 'models/user.dart';
import 'services/local_storage.dart';
import 'styles/scroll_behavior.dart';
import 'utils/network.dart' as netutils;
import 'utils/toast.dart' as toast;
import 'widgets/navigation.dart';

GetIt getIt = GetIt.instance;

Future<void> main() async {
  FlutterNativeSplash.preserve(
      widgetsBinding: WidgetsFlutterBinding.ensureInitialized());

  await dotenv.load(fileName: '.env');
  getIt.registerSingleton<Logger>(Logger(
    printer:
        PrettyPrinter(methodCount: 3, errorMethodCount: 5, lineLength: 100),
  ));
  getIt.registerSingleton<Logger>(
    Logger(printer: PrettyPrinter(methodCount: 0, errorMethodCount: 0)),
    instanceName: 'msgLogger',
  );
  getIt.registerSingleton<LocalStorage>(LocalStorage());
  getIt.registerSingleton<User>(
    await User.fromLocal(lstorage: getIt.get<LocalStorage>()),
  );

  // getIt.get<User>().logout();

  FlutterNativeSplash.remove();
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
  Locale _locale = AppLocalization.defaultLocale.locale;

  void setLocale(Locale value) => setState(() => _locale = value);

  Future<void> initialize() async {
    await User.fetchUserData();
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      netutils.isOnline().then((isOnline) {
        if (!isOnline) toast.alert('未連接網路', length: Toast.LENGTH_LONG);
      });
      await initialize();
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GlobalLoaderOverlay(
      child: MaterialApp(
        title: 'UdealIdeal',
        locale: _locale,
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        theme: ThemeData(
          primarySwatch: AppColor.theme,
        ),
        home: DealAppLayout(),
        routes: routes,
        scrollBehavior: const CustomScrollBehavior(),
      ),
    );
  }
}
