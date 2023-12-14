import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timeago/timeago.dart' as timeago;

import 'config/definition.dart';
import 'config/package.dart';
import 'config/routes.dart';
import 'enums/network_status.dart';
import 'l10n/l10n.dart';
import 'models/user.dart';
import 'services/local_storage.dart';
import 'styles/color.dart';
import 'styles/scroll_behavior.dart';
import '../utils/toast.dart';
import 'utils/misc.dart';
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
  Locale locale = localeFromLocal(await GetIt.instance.get<LocalStorage>().read(key: 'lang')) ??
      AppLocalization.defaultLocale.locale;
  AppLocalization.currentCountryCode = await GetIt.instance.get<LocalStorage>().read(key: 'country') ?? '1';
  runApp(
    DealApp(locale: locale),
  );
}

class DealApp extends StatefulWidget {
  final Locale locale;
  const DealApp({super.key, required this.locale});

  @override
  State<DealApp> createState() => _DealAppState();

  /// Sets the locale of the app to the specified [newLocale].
  static void setLocale(BuildContext context, Locale newLocale) {
    _DealAppState? state = context.findAncestorStateOfType<_DealAppState>();
    state!.setLocale(newLocale);
  }
}

class _DealAppState extends State<DealApp> with WidgetsBindingObserver {
  late Locale _locale = widget.locale;

  void setLocale(Locale value) {
    setState(() => _locale = value);
  }

  Future<void> initialize() async {
    ConnectivityResult status = await Connectivity().checkConnectivity();
    NetworkStatusService.getNetworkStatus(status).then((isOnline) {
      if (isOnline == NetworkStatus.offline) AppToast.alert(L10n.of(context)!.noConnection);
    });
    tz.initializeTimeZones();
    timeago.setLocaleMessages('en', CustomEnMessages());
    timeago.setLocaleMessages('zh', CustomZhHKMessages());
    timeago.setLocaleMessages('zh_CN', CustomZhMessages());
    if (context.mounted) AppLocalization.supportedCountries = await AppLocalization.getSupportedCountries(context);
    if (context.mounted) await User.initialize(context);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive || state == AppLifecycleState.hidden) {
      NetworkStatusService().pause();
    } else if (state == AppLifecycleState.resumed) {
      NetworkStatusService();
    }
  }

  @override
  void initState() {
    WidgetsBinding.instance.addObserver(this);
    super.initState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlobalLoaderOverlay(
      overlayColor: Colors.grey.withOpacity(0.5),
      useDefaultLoading: false,
      overlayWidget: const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColor.primary),
        ),
      ),
      child: RefreshConfiguration(
        headerBuilder: () => WaterDropHeader(
          complete: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.check,
                color: AppColor.paragraph,
              ),
              const SizedBox(
                width: 10,
              ),
              Text(
                '已重新整理',
                style: TextStyle(color: AppColor.paragraph),
              ),
            ],
          ),
        ),
        footerBuilder: () => ClassicFooter(
          loadStyle: LoadStyle.ShowWhenLoading,
          completeDuration: const Duration(milliseconds: 1500),
          canLoadingText: '上拉以加載更多',
          noDataText: '沒有更多資料',
          loadingText: '加載中...',
          noMoreIcon: Icon(
            Icons.clear,
            color: AppColor.paragraph,
          ),
        ),
        maxUnderScrollExtent: 100,
        footerTriggerDistance: 80,
        enableLoadingWhenFailed: true,
        hideFooterWhenNotFull: false,
        enableBallisticLoad: false,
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
            logo: const Image(
              image: AssetImage(
                'assets/images/icon/default.png',
              ),
            ),
            loadingIndicator: const Padding(
              padding: EdgeInsets.only(top: 20.0),
              child: SizedBox(
                width: 35,
                height: 35,
                child: CircularProgressIndicator(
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
      ),
    );
  }
}
