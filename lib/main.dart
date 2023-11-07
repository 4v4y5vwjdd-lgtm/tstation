import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timeago/timeago.dart' as timeago;

import 'config/definition.dart';
import 'config/package.dart';
import 'config/routes.dart';
import 'enums/network_status.dart';
import 'l10n/l10n.dart';
import 'models/os.dart';
import 'models/user.dart';
import 'services/local_storage.dart';
import 'styles/color.dart';
import 'styles/scroll_behavior.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../utils/toast.dart';
import 'utils/network.dart';
import 'widgets/custom_splash_screen.dart';
import 'widgets/navigation.dart';

GetIt _getIt = GetIt.instance;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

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
  var deviceInfo = await DeviceOs.checkOsVersion();
  _getIt.registerSingleton<DeviceOs>(DeviceOs(deviceInfo['platform'], int.tryParse(deviceInfo['version'])));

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
  final DeviceOs _deviceOs = _getIt.get<DeviceOs>();

  void setLocale(Locale value) {
    setState(() => _locale = value);
  }

  Future<void> initialize() async {
    tz.initializeTimeZones();
    timeago.setLocaleMessages('zh_CN', CustomZhMessages());
    timeago.setLocaleMessages('zh', CustomZhHKMessages());
    ConnectivityResult status = await Connectivity().checkConnectivity();
    NetworkStatusService.getNetworkStatus(status).then((isOnline) {
      if (isOnline == NetworkStatus.offline) AppToast.alert('未連接網路', length: Toast.LENGTH_LONG);
    });
    AppLocalization.supportedCountries = await AppLocalization.getSupportedCountries();
    await User.initialize();
  }

  @override
  Widget build(BuildContext context) {
    return GlobalLoaderOverlay(
      overlayColor: Colors.grey.withOpacity(0.5),
      useDefaultLoading: false,
      overlayWidget: const Center(
        child: CircularProgressIndicator.adaptive(
          valueColor: AlwaysStoppedAnimation<Color>(AppColor.primary),
        ),
      ),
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
        home: CustomSplashScreen(
          /// Splash screen icons are different for Android 12+ and 12-
          /// This is to handle the size difference when transition to the loading screen
          logo: _deviceOs.platform == 'Android' && _deviceOs.version != null && _deviceOs.version! >= 12
              ? Image.asset(
                  'assets/images/icon_200.png',
                  height: 100,
                )
              : const Image(
                  image: AssetImage(
                    'assets/images/icon/default.png',
                  ),
                ),
          loadingIndicator: const Padding(
            padding: EdgeInsets.only(top: 20.0),
            child: SizedBox(
              width: 35,
              height: 35,
              child: CircularProgressIndicator.adaptive(
                valueColor: AlwaysStoppedAnimation<Color>(AppColor.primary),
              ),
            ),
          ),
          future: initialize(),
          done: DealAppLayout(index: 0),
        ),
        routes: routes,
        scrollBehavior: const CustomScrollBehavior(),
      ),
    );
  }
}
