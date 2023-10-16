import 'package:flutter/material.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_native_splash/flutter_native_splash.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get_it/get_it.dart';
import 'package:get_time_ago/get_time_ago.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:timezone/data/latest.dart' as tz;

import 'config/definition.dart';
import 'config/routes.dart';
import 'l10n/l10n.dart';
import 'models/user.dart';
import 'services/api.dart';
import 'services/local_storage.dart';
import 'styles/color.dart';
import 'styles/scroll_behavior.dart';
import 'utils/network.dart' as netutils;
import 'utils/toast.dart' as toast;
import 'widgets/navigation.dart';

GetIt _getIt = GetIt.instance;

Future<void> main() async {
  WidgetsBinding widgetsBinding = WidgetsFlutterBinding.ensureInitialized();
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);
  await dotenv.load(fileName: '.env');

  _getIt.registerSingleton<Logger>(Logger(
    printer: PrettyPrinter(methodCount: 5, errorMethodCount: 5, lineLength: 100),
  ));
  _getIt.registerSingleton<Logger>(
    Logger(printer: PrettyPrinter(methodCount: 0, errorMethodCount: 0)),
    instanceName: 'msgLogger',
  );
  _getIt.registerSingleton<LocalStorage>(LocalStorage());
  _getIt.registerSingleton<User>(
    await User.fromLocal(lstorage: _getIt.get<LocalStorage>()),
  );
  tz.initializeTimeZones();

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

  void setLocale(Locale value) {
    if (mounted) {
      setState(() => _locale = value);
    }
  }

  final user = _getIt.get<User>();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      netutils.isOnline().then((isOnline) {
        if (!isOnline) toast.alert('未連接網路', length: Toast.LENGTH_LONG);
      });
      if (user.isLoggedIn) {
        await user.fetchUserData();
        await Api().post(
          path: '/api/auth/check-registration',
          payload: {
            'country': _getIt.get<User>().phoneCountryCode,
            'number': _getIt.get<User>().phoneNumber,
          },
        ).then((res) {
          if (!res.data!['is_registered']) {
            user.logout();
          }
        });
      }
      GetTimeAgo.setDefaultLocale('zh_tr');

      FlutterNativeSplash.remove();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GlobalLoaderOverlay(
      overlayColor: Colors.grey.withOpacity(0.5),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'UdealIdeal',
        locale: _locale,
        localizationsDelegates: L10n.localizationsDelegates,
        supportedLocales: L10n.supportedLocales,
        theme: ThemeData(
          primarySwatch: AppColor.theme,
          useMaterial3: false,
        ),
        home: DealAppLayout(index: 0),
        routes: routes,
        scrollBehavior: const CustomScrollBehavior(),
      ),
    );
  }
}
