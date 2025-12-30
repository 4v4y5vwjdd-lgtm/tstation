import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:app_links/app_links.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter_android/google_maps_flutter_android.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';
import 'package:intl_phone_field/countries.dart' as intl_phone;
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';
import 'package:timeago/timeago.dart' as timeago;
import 'package:timezone/data/latest.dart' as tz;

import 'config/definition.dart';
import 'config/package.dart';
import 'enums/page_component.dart';
import 'l10n/l10n.dart';
import 'models/app_language.dart';
import 'models/review.dart';
import 'models/translation.dart';
import 'models/user.dart';
import 'services/api.dart';
import 'services/local_storage.dart';
import 'styles/color.dart';
import 'styles/scroll_behavior.dart';
import 'utils/misc.dart';
import 'utils/network.dart';
import 'utils/package.dart';
import 'widgets/custom_splash_screen.dart';
import 'widgets/navigation.dart';

GetIt _getIt = GetIt.instance;
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final startTime = DateTime.now().millisecondsSinceEpoch;
  /// Init Google Map
  /*final GoogleMapsFlutterPlatform mapsImplementation = GoogleMapsFlutterPlatform.instance;
  if (mapsImplementation is GoogleMapsFlutterAndroid) {
    mapsImplementation.useAndroidViewSurface = true;
    mapsImplementation.initializeWithRenderer(AndroidMapRenderer.latest);
  }*/


  /// Singletons
  _getIt.registerLazySingleton<Logger>(()=>Logger(
    printer: PrettyPrinter(methodCount: 5, errorMethodCount: 5, lineLength: 100),
  ));
  _getIt.registerSingleton<Logger>(
    Logger(printer: PrettyPrinter(methodCount: 0, errorMethodCount: 0)),
    instanceName: 'msgLogger',
  );
  _getIt.registerSingleton<LocalStorage>(LocalStorage());


  final res = await Future.wait([
    User.fromLocal(lstorage: _getIt.get<LocalStorage>()),
  /// Load .env
   dotenv.load(fileName: '.env'),
  ]);
  _getIt.registerSingleton<User>(
    res[0] as User
  );
  LocalStorage lstorage = GetIt.instance.get<LocalStorage>();

  final results = await Future.wait([
    /// Get app main color from local
    /// As the loader overlay uses the primary color it need to be retrieved before initialize()
    lstorage.read(key: 'primary_color').then((primary){
      if (primary != null) {
        AppColor.setProperty('primary', Color(int.parse(primary, radix: 16)));
      }
    }),

    AppLanguage.fetchLanguages().catchError((e){
      GetIt.instance.get<Logger>().e(e.toString());
      return <AppLanguage>[];
    }),

    GetIt.instance.get<LocalStorage>().read(key: 'lang'),
  ]);





  /// Get app locale from local
  Locale? defaultLocal;
  try{
    final  languages = results[1] as List<AppLanguage>;
    final visible = languages.where((l)=>l.isVisible).toList();
    final defaultLanguage = visible.firstWhere((l)=>l.isDefaultLang);
    defaultLocal = localeFromLocal(defaultLanguage.locale);
  }catch (e){
    GetIt.instance.get<Logger>().e(e);
  }
  final savedLang = results[2] as String?;
  Locale locale = localeFromLocal(savedLang) ??
      defaultLocal ??
      AppLocalization.defaultLocale.locale;
  runApp(
    DealApp(
      locale: locale,
    ),
  );
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final endTime = DateTime.now().millisecondsSinceEpoch;
    debugPrint('启动耗时: ${endTime - startTime}ms');
  });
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
  bool initialized = false; // To avoid duplicate API call
  bool warmState = false; // App running in backgroud
  late AppLinks _appLinks;
  StreamSubscription<Uri>? _linkSubscription;
  final NetworkStatusService _connectivity = NetworkStatusService.instance;
  TextTheme? _customTextTheme;
  void setLocale(Locale value) {
    setState(() => _locale = value);
  }

  Future<void> initialize() async {
    if (!initialized) {
      final startTime = DateTime.now().millisecondsSinceEpoch;
      initialized = true;
      LocalStorage lstorage = GetIt.instance.get<LocalStorage>();

      await Future.wait([
        /*lstorage.read(key: 'location').then((res) {
          if (res != null) {
            AppLocalization.locationMap = jsonDecode(res);
          }
        }),*/
        _timedTask('location', ()=>lstorage.read(key: 'location').then((res) {
          if (res != null) {
            AppLocalization.locationMap = jsonDecode(res);
          }
        })),

        /*Future(() async {
          await Api().get(path: '/api/settings')?.then((res) {
            // Generic app settings that are managed via CMS
            __processAppSettings(res);
          });
        }),*/
        _timedTask('short_pages', ()=>fetchShortPages()),


        _timedTask('pages', ()=>fetchPages()),

        _timedTask('setting', () async =>  Api().get(path: '/api/settings')?.then((res) {
          // Generic app settings that are managed via CMS
          __processAppSettings(res);
        })),

        _timedTask('User Init', ()async{if (!mounted) return;
        await User.initialize(context);}),

        // Get the text for review's criteria
        Review.getCriteria(),

        Future(()async{
          // Set timezone
          tz.initializeTimeZones();
          final timezoneInfo = await FlutterTimezone.getLocalTimezone();
          //
          AppLocalization.currentTimeZone = timezoneInfo.identifier;
        }),

        Future((){
          // Localization for timeago
          timeago.setLocaleMessages('en', CustomEnMessages());
          timeago.setLocaleMessages('zh', CustomZhHKMessages());
          timeago.setLocaleMessages('zh_CN', CustomZhMessages());
        }),
      ]);

      /*WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          precacheImage(AssetImage(dotenv.env['CAPTCHA_IMAGE']!), context).catchError((e) => print(e));
          precacheImage(AssetImage(dotenv.env['APP_ICON']!), context).catchError((e) => print(e));
        }
      });*/

      WidgetsBinding.instance.addPostFrameCallback((_) {
        final endTime = DateTime.now().millisecondsSinceEpoch;
        debugPrint('进入应用耗时: ${endTime - startTime}ms');
      });
    }
  }
  Future<void> _timedTask(String name, Future Function() task) async {
    final s = DateTime.now().millisecondsSinceEpoch;
    await task();
    debugPrint('⏱️ 任务 [$name] 耗时: ${DateTime.now().millisecondsSinceEpoch - s}ms');
  }
  void __processAppSettings(DealResponse? res){
    final watch = Stopwatch()..start();
    LocalStorage lstorage = GetIt.instance.get<LocalStorage>();
    Global.settings.addAll(res!.data!['settings']);
    try {
      _customTextTheme = GoogleFonts.getTextTheme(Global.settings['google_font_family']);
    } catch (e) {
      _customTextTheme = GoogleFonts.getTextTheme('Montserrat');
    }
    debugPrint('⏱️ 字体转换耗时: ${watch.elapsedMilliseconds}ms');
    watch.reset();

    AppLocalization.currentCountryCode = Global.settings['country_code'];
    if (AppLocalization.locationMap?['country_code'].toString() != AppLocalization.currentCountryCode.toString()) {
      AppLocalization.locationMap = null;
    }

    final newColor = AppColor.key.map((name) {
      final colorValue = Global.settings['${name}_color']?.toString().replaceFirst(RegExp(r'#'), 'ff');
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
    debugPrint('⏱️ 颜色解析耗时: ${watch.elapsedMilliseconds}ms');
    watch.reset();
    /*var paymentPage = (res.data!['pages'] as List).where((e) => e['remark'] == 'Price Info').firstOrNull;
    Global.settings['payment_page'] = <PageComponent, Translation>{
      PageComponent.title: Translation.fromFieldName('page', paymentPage),
      PageComponent.details: Translation.fromFieldName('details', paymentPage),
    };
    // 用户协议
    var userAgreementPage = (res.data!['pages'] as List)[2];
    Global.settings['user_agreement_page'] = <PageComponent, Translation>{
      PageComponent.title: Translation.fromFieldName('page', userAgreementPage),
      PageComponent.details: Translation.fromFieldName('details', userAgreementPage),
    };

    // 隐私政策
    var privacyPage = (res.data!['pages'] as List)[1];
    Global.settings['privacy_page'] = <PageComponent, Translation>{
      PageComponent.title: Translation.fromFieldName('page', privacyPage),
      PageComponent.details: Translation.fromFieldName('details', privacyPage),
    };

    // 账户注销协议
    var accountTermination = (res.data!['pages'] as List)[3];
    Global.settings['account_termination'] = <PageComponent, Translation>{
      PageComponent.title: Translation.fromFieldName('page', accountTermination),
      PageComponent.details: Translation.fromFieldName('details', accountTermination),
    };
    // 发布声明
    var publisherStatement = (res.data!['pages'] as List)[4];
    Global.settings['publisher_statement'] = <PageComponent, Translation>{
      PageComponent.title: Translation.fromFieldName('page', publisherStatement),
      PageComponent.details: Translation.fromFieldName('details', publisherStatement),
    };*/
    debugPrint('⏱️ 页面配置解析耗时: ${watch.elapsedMilliseconds}ms');
    watch.reset();
    AppConnectivity.shareUrl = Global.settings['share_url'];
    AppLocalization.countries = res.data!['countries'];
    AppLocalization.countryMap = {for (var country in AppLocalization.countries!) country['dialing_code'].toString(): country['code'].toString()};
    List countryCodes = AppLocalization.countries!.map((e) => e['dialing_code']).toList();
    AppLocalization.supportedCountries = intl_phone.countries.where((e) => countryCodes.contains(e.dialCode)).toList();
    debugPrint('⏱️ 国家列表过滤耗时: ${watch.elapsedMilliseconds}ms');
  }
  
  // 获取页面名称
  Future<void> fetchPages()async{
    final res = await Api().post(path: 'api/settings/getPages', payload: {
      'remarks': ['Privacy Policy', 'Terms and Conditions', 'Account Termination']
    });
    if(res?.success ?? false){
      _processPages(res!.data!['pages']);
    }
  }
  void _processPages(List pages){
    for (var pageData in pages) {
      String remark = pageData['remark'];
      // 根据 remark 存入对应的全局变量
      if (remark == 'Privacy Policy') {
        Global.settings['privacy_policy_title'] = Translation.fromFieldName('page', pageData);
      } else if (remark == 'Terms and Conditions') { //
        Global.settings['terms_conditions_title'] = Translation.fromFieldName('page', pageData);
      }else if(remark == 'Account Termination'){
        Global.settings['account_termination_title'] = Translation.fromFieldName('page', pageData);
      }
    }
  }

  Future<void> fetchShortPages()async{
    final res = await Api().post(path: '/api/settings/getMultiplePages', payload: {
      'remarks': ['Price Info', 'Publisher Identity Statement']
    });
    if(res?.success ?? false){
      _processShortPages(res!.data!['pages']);
    }
  }

  void _processShortPages(List pages){
    for (var pageData in pages) {
      String remark = pageData['remark'];
      // 根据 remark 存入对应的全局变量
      if (remark == 'Price Info') {
        Global.settings['payment_page'] = <PageComponent, Translation>{
          PageComponent.title: Translation.fromFieldName('page', pageData),
          PageComponent.details: Translation.fromFieldName('details', pageData),
        };
      } else if (remark == 'Publisher Identity Statement') { // 发布者身份
        Global.settings['publisher_statement'] = <PageComponent, Translation>{
          PageComponent.title: Translation.fromFieldName('page', pageData),
          PageComponent.details: Translation.fromFieldName('details', pageData),
        };
      }
    }
  }


  /// Initialization for Deep Linking
  Future<void> initDeepLinks() async {
    _appLinks = AppLinks();

    // Handle link when app is in warm state (front or background)
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) async {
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
    // Config for loader overlay
    return GlobalLoaderOverlay(
      overlayColor: Colors.grey.withOpacity(0.5),
      useDefaultLoading: false,
      overlayWidgetBuilder: (progress) => Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColor.primary),
        ),
      ),
      // Config for SmartRefresher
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
          title: dotenv.env['APP_NAME']!,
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
              image: AssetImage('assets/images/icon_108x108.png'),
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
            done: const DealAppLayout(index: 0),
          ),
          scrollBehavior: const CustomScrollBehavior(),
        ),
      ),
    );
  }
}
