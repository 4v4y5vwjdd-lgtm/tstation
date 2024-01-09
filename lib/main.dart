import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timeago/timeago.dart' as timeago;
import 'package:uni_links/uni_links.dart';

import 'config/definition.dart';
import 'config/package.dart';
import 'config/routes.dart';
import 'enums/network_status.dart';
import 'l10n/l10n.dart';
import 'models/user.dart';
import 'services/api.dart';
import 'services/local_storage.dart';
import 'styles/color.dart';
import 'styles/scroll_behavior.dart';
import '../utils/toast.dart';
import 'utils/misc.dart';
import 'utils/network.dart';
import 'widgets/custom_splash_screen.dart';
import 'widgets/navigation.dart';

GetIt _getIt = GetIt.instance;
bool _initialUriIsHandled = false;
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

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
  DealResponse? res = await Api().get(path: '/api/settings');
  NetworkAssets.captchaImagePath = res?.data!['settings']['captcha_image_path'];
  NetworkAssets.logoImagePath = res?.data!['settings']['app_logo_path'];
  runApp(
    DealApp(
      locale: locale,
      initResponse: res,
    ),
  );
}

class DealApp extends StatefulWidget {
  final Locale locale;
  final DealResponse? initResponse;
  const DealApp({
    super.key,
    required this.locale,
    this.initResponse,
  });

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
  StreamSubscription? _sub;
  Uri? _initialUri;
  Uri? _latestUri;
  Object? _err;

  void setLocale(Locale value) {
    setState(() => _locale = value);
  }

  Future<void> initialize() async {
    LocalStorage lstorage = GetIt.instance.get<LocalStorage>();

    final settings = widget.initResponse?.data!['settings'];
    if (await lstorage.read(key: 'country') == null) {
      AppLocalization.currentCountryCode = settings['country_code'];
      lstorage.write(key: 'country', value: AppLocalization.currentCountryCode!);
    } else {
      AppLocalization.currentCountryCode = await lstorage.read(key: 'country');
    }

    final newColor = AppColor.key.map((k) {
      final colorValue = settings['${k}_color']?.toString().replaceFirst(RegExp(r'#'), 'ff');
      final colorInt = int.parse(colorValue!, radix: 16);
      return Color(colorInt);
    }).toList();

    AppColor.key.asMap().forEach((index, key) {
      if (index < newColor.length) {
        AppColor.setProperty(key, newColor[index]);
      }
    });
    GoogleMapApi.active = settings['google_map_status'] == 'active';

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

  void _handleIncomingLinks() {
    if (!kIsWeb) {
      _sub = uriLinkStream.listen((Uri? uri) {
        if (!mounted) return;
        setState(() {
          _latestUri = uri;
          _err = null;
        });
        handleDeepLink(_latestUri!);
      }, onError: (Object err) {
        if (!mounted) return;
        setState(() {
          _latestUri = null;
          if (err is FormatException) {
            _err = err;
          } else {
            _err = null;
          }
        });
      });
    }
  }

  Future<void> _handleInitialUri() async {
    if (!_initialUriIsHandled) {
      _initialUriIsHandled = true;
      try {
        final uri = await getInitialUri();

        if (!mounted) return;
        setState(() => _initialUri = uri);
      } on PlatformException {
        AppToast.alert('falied to get initial uri');
      } on FormatException catch (err) {
        if (!mounted) return;
        AppToast.alert('malformed initial uri');
        setState(() => _err = err);
      }
    }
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
    _handleIncomingLinks();
    _handleInitialUri();
    WidgetsBinding.instance.addObserver(this);
    super.initState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _sub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GlobalLoaderOverlay(
      overlayColor: Colors.grey.withOpacity(0.5),
      useDefaultLoading: false,
      overlayWidgetBuilder: (progress) => Center(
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
        maxUnderScrollExtent: 100,
        footerTriggerDistance: 80,
        enableLoadingWhenFailed: true,
        hideFooterWhenNotFull: true,
        enableBallisticLoad: false,
        child: MaterialApp(
          navigatorKey: navigatorKey,
          debugShowCheckedModeBanner: false,
          title: 'UdealIdeal',
          locale: _locale,
          localizationsDelegates: L10n.localizationsDelegates,
          supportedLocales: L10n.supportedLocales,
          theme: ThemeData(
            primarySwatch: AppColor.theme,
            useMaterial3: false,
          ),
          home: Builder(builder: (context) {
            return CustomSplashScreen(
              logo: NetworkAssets.logoImagePath != null
                  ? Image(
                      image: NetworkImage(
                        NetworkAssets.logoImagePath!,
                      ),
                      height: 60,
                      width: 60,
                    )
                  : const Image(
                      image: AssetImage('assets/images/icon/default.png'),
                    ),
              loadingIndicator: Padding(
                padding: const EdgeInsets.only(top: 20.0),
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
              initialUri: _initialUri,
            );
          }),
          routes: routes,
          scrollBehavior: const CustomScrollBehavior(),
        ),
      ),
    );
  }
}
