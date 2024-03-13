import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:global_configuration/global_configuration.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timeago/timeago.dart' as timeago;

import 'config/definition.dart';
import 'config/package.dart';
import 'config/routes.dart';
import 'enums/page_component.dart';
import 'l10n/l10n.dart';
import 'models/translation.dart';
import 'models/user.dart';
import 'services/api.dart';
import 'services/local_storage.dart';
import 'styles/color.dart';
import 'styles/scroll_behavior.dart';
import 'utils/fileio.dart';
import 'utils/misc.dart';
import 'utils/network.dart';
import 'utils/package.dart';
import 'widgets/custom_splash_screen.dart';
import 'widgets/navigation.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';

GetIt _getIt = GetIt.instance;
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final GoogleMapsFlutterPlatform mapsImplementation = GoogleMapsFlutterPlatform.instance;
  if (mapsImplementation is GoogleMapsFlutterAndroid) {
    mapsImplementation.useAndroidViewSurface = true;
    mapsImplementation.initializeWithRenderer(AndroidMapRenderer.latest);
  }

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
  LocalStorage lstorage = GetIt.instance.get<LocalStorage>();
  String? primary = (await lstorage.read(key: 'primary_color'));
  if (primary != null) {
    AppColor.setProperty('primary', Color(int.parse(primary, radix: 16)));
  }
  Locale locale = localeFromLocal(await GetIt.instance.get<LocalStorage>().read(key: 'lang')) ??
      AppLocalization.defaultLocale.locale;
  Global.logoImagePath = 'https://app.udealideal.com/cms/images/app_logo.png';
  runApp(
    DealApp(
      locale: locale,
    ),
  );
}

class DealApp extends StatefulWidget {
  final Locale locale;
  const DealApp({
    super.key,
    required this.locale,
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
  late AppLinks _appLinks;
  Uri? initLink;
  StreamSubscription<Uri>? _linkSubscription;
  bool initialized = false; // To avoid duplicate API call
  final NetworkStatusService _connectivity = NetworkStatusService.instance;
  TextTheme? _customTextTheme;
  void setLocale(Locale value) {
    setState(() => _locale = value);
  }

  Future<void> initialize() async {
    if (!initialized) {
      initialized = true;
      LocalStorage lstorage = GetIt.instance.get<LocalStorage>();

      var res = await Api().get(path: '/api/settings');
      final settings = res!.data!['settings'];
      try {
        _customTextTheme = GoogleFonts.getTextTheme(settings['google_font_family']);
      } catch (e) {
        _customTextTheme = GoogleFonts.getTextTheme('Montserrat');
      }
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
        if (key == 'primary') {
          lstorage.write(key: 'primary_color', value: newColor[index].value.toRadixString(16));
        }
        if (index < newColor.length) {
          AppColor.setProperty(key, newColor[index]);
        }
      });
      Global.mapSearchActive = settings['google_map_status'] == 'active';
      Global.dealCapacity = int.parse(settings['max_create']);
      Global.tagCapacity = int.parse(settings['tag_capacity']);
      Global.finishTime = int.parse(settings['finish_time']);
      Global.autoCompleteTime = int.parse(settings['complete_time']);
      Global.autoNotCompleteTime = int.parse(settings['not_complete_time']);
      Global.captchaImagePath = settings['captcha_image'];
      await Api().get(path: '/api/settings/pages')?.then((value) {
        var paymentPage = (value.data!['pages'] as List).where((e) => e['remark'] == 'Price Info').firstOrNull;
        Global.paymentPage[PageComponent.title] = Translation.fromFieldName('page', paymentPage);
        Global.paymentPage[PageComponent.details] = Translation.fromFieldName('details', paymentPage);
      });
      double percentage = double.parse(settings['commission_percentage']);
      Global.commissionPercentage = percentage.toStringAsFixed(percentage.truncateToDouble() == percentage ? 0 : 1);
      AppConnectivity.shareUrl = settings['share_url'];
      tz.initializeTimeZones();
      timeago.setLocaleMessages('en', CustomEnMessages());
      timeago.setLocaleMessages('zh', CustomZhHKMessages());
      timeago.setLocaleMessages('zh_CN', CustomZhMessages());
      if (!mounted) return;
      await precacheImage(
        NetworkImage(
          Global.captchaImagePath!,
        ),
        context,
      ).then((value) async {
        await precacheImage(
          NetworkImage(
            Global.logoImagePath!,
          ),
          context,
        );
      });
      if (mounted) AppLocalization.supportedCountries = await AppLocalization.getSupportedCountries(context);
      if (mounted) await User.initialize(context);
    }
  }

  Future<void> initDeepLinks() async {
    _appLinks = AppLinks();

    // Check initial link if app was in cold state (terminated)
    initLink = await _appLinks.getInitialAppLink();
    setState(() {});
    // Handle link when app is in warm state (front or background)
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) {
      handleDeepLink(uri);
    });
  }

  @override
  void initState() {
    _connectivity.initialize();
    _connectivity.networkStream.listen(null);
    initDeepLinks();
    WidgetsBinding.instance.addObserver(this);
    super.initState();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _linkSubscription?.cancel();
    _connectivity.disposeStream();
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
        headerBuilder: () => customHeader(),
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
            primaryColor: AppColor.primary,
            colorScheme: const ColorScheme.light().copyWith(primary: AppColor.primary),
            useMaterial3: false,
            textTheme: _customTextTheme,
          ),
          home: CustomSplashScreen(
            locale: _locale,
            logo: const Image(
              image: AssetImage('assets/images/icon_100.png'),
              height: 75,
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
            initialUri: initLink,
          ),
          routes: routes,
          scrollBehavior: const CustomScrollBehavior(),
        ),
      ),
    );
  }
}
