
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'firebase_options.dart';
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
import 'services/chat_status_service.dart';
import 'services/local_storage.dart';
import 'services/notification_handler.dart';
import 'services/push_notification_service.dart';
import 'styles/color.dart';
import 'styles/scroll_behavior.dart';
import 'utils/misc.dart';
import 'utils/network.dart';
import 'utils/package.dart';
import 'widgets/custom_splash_screen.dart';
import 'widgets/navigation.dart';
import 'widgets/simple_version_checker.dart';

GetIt _getIt = GetIt.instance;
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
final RouteObserver<ModalRoute<void>> routeObserver = RouteObserver<ModalRoute<void>>();
StreamSubscription<Uri>? _linkSubscription;
final FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin = FlutterLocalNotificationsPlugin();
@pragma('vm:entry-point')
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  final type = message.data['type'];
  // NotificationHandler.handle(message.data);
  if (type == NotificationHandler.TYPE_CHAT_MESSAGE) {
    // PushNotificationService.showLocalNotification(message);
    print('后台信息: ${message.data}');
  }
}
// 定义高优先级通道
const AndroidNotificationChannel channel = AndroidNotificationChannel(
  'high_importance_channel', // ID，需与后端/XML一致
  '重要通知', // 名称
  description: '此通道用于显示重要提醒。',
  importance: Importance.max, // 必须是 max 才能弹横幅
  playSound: true,
);
Uri? _initUri;
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  /// Singletons
  _getIt.registerLazySingleton<Logger>(()=>Logger(
    printer: PrettyPrinter(methodCount: 5, errorMethodCount: 5, lineLength: 100),
  ));
  _getIt.registerSingleton<Logger>(
    Logger(printer: PrettyPrinter(methodCount: 0, errorMethodCount: 0)),
    instanceName: 'msgLogger',
  );
// 初始化聊天状态
  _getIt.registerSingleton<ChatStatusService>(ChatStatusService());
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
  // await initDeepLinks(); // 等待初始化完成

  final startTime = DateTime.now().millisecondsSinceEpoch;

  // 2. 初始化 Flutter Local Notifications
  if(!kIsWeb){
    const AndroidInitializationSettings initializationSettingsAndroid =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: DarwinInitializationSettings(), // iOS 初始化
    );

    await flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        if(response.payload != null){
          try{
            final Map<String, dynamic> data = jsonDecode(response.payload!);
            NotificationHandler.handle(data);
          }catch(e){
            _getIt.get<Logger>().e(e.toString());
          }
        }
      },
    );

    // 3. 在 Android 上创建通道（高版本必须手动创建）
    final androidImplementation = flutterLocalNotificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();

    await androidImplementation?.createNotificationChannel(channel);


    // Initialize Firebase with auto-generated config
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    RemoteMessage? initialMessage = await FirebaseMessaging.instance.getInitialMessage();
    if (initialMessage != null) {
      NotificationHandler.handle(initialMessage.data);
    }

    // await FirebaseAppCheck.instance.activate();
    if(!kIsWeb){
      await FirebaseAppCheck.instance.activate(
        androidProvider: AndroidProvider.playIntegrity, // Android security
        appleProvider: AppleProvider.appAttest, // iOS security
      );
    }

    FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    await PushNotificationService.initialize();
  }

  // /// Init Google Map
  // final GoogleMapsFlutterPlatform mapsImplementation = GoogleMapsFlutterPlatform.instance;
  // if (mapsImplementation is GoogleMapsFlutterAndroid) {
  //   mapsImplementation.useAndroidViewSurface = true;
  //   mapsImplementation.initializeWithRenderer(AndroidMapRenderer.latest);
  // }




  final results = await Future.wait([
    /// Get app main color from local
    /// As the loader overlay uses the primary color it need to be retrieved before initialize()
    lstorage.read(key: 'primary_color').then((primary){
      if (primary != null) {
        AppColor.setProperty('primary', Color(int.parse(primary, radix: 16)));
      }
    }),

    GetIt.instance.get<LocalStorage>().read(key: 'lang'),
  ]);
  /// Get app locale from local
  final savedLang = results[1];
  Locale locale = localeFromLocal(savedLang) ??
      AppLocalization.defaultLocale.locale;
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    // await Global.init();
    runApp(
      DealApp(
        locale: locale,
      ),
    );
  }, (Object error, StackTrace stack) {
    debugPrint("🔥 异步致命异常: $error");
    debugPrint("📜 堆栈: $stack");
  });
  /*runApp(
    DealApp(
      locale: locale,
    ),
  );*/
  WidgetsBinding.instance.addPostFrameCallback((_) async {
    final endTime = DateTime.now().millisecondsSinceEpoch;
    debugPrint('启动耗时: ${endTime - startTime}ms');
  });

}

Future<void> initDeepLinks() async {
  final _appLinks = AppLinks();
  /*// 冷启动
  try {
     _initUri = await _appLinks.getInitialLink();
  } catch (e) {
    print('Failed to get initial uri: $e');
  }*/

  // Handle link when app is in warm state (front or background)
  _linkSubscription = _appLinks.uriLinkStream.listen((uri) async {
    handleDeepLink(uri);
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

  final NetworkStatusService _connectivity = NetworkStatusService.instance;
  TextTheme? _customTextTheme;
  void setLocale(Locale value) {
    setState(() => _locale = value);
  }

  Future<void> initialize() async {
    if (!initialized) {
      initialized = true;
      LocalStorage lstorage = GetIt.instance.get<LocalStorage>();

      // 加载locationMap
      await Future.wait([
        lstorage.read(key: 'location').then((res) {
          if (res != null) {
            AppLocalization.locationMap = jsonDecode(res);
          }
        }),

        // 加载setting 和 city
        Future(() async {
          await Api().get(path: '/api/settings')?.then((res) {
            // Generic app settings that are managed via CMS
            __processAppSettings(res);
          });
        }),


        updateLanguageLocale(),


        fetchShortPages(),

        fetchPages(),
        // 初始化用户
            () async {
          if (!mounted) return;
          await User.initialize(context);
        }(),

        // Get the text for review's criteria
        Review.getCriteria(),

        Future(()async{
          // Set timezone
          tz.initializeTimeZones();
          final timezoneInfo = await FlutterTimezone.getLocalTimezone();
          //
          AppLocalization.currentTimeZone = timezoneInfo.identifier;
        }),

      ]);

      // Localization for timeago
      timeago.setLocaleMessages('en', CustomEnMessages());
      timeago.setLocaleMessages('zh', CustomZhHKMessages());
      timeago.setLocaleMessages('zh_CN', CustomZhMessages());

      /*WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          precacheImage(AssetImage(dotenv.env['CAPTCHA_IMAGE']!), context).catchError((e) => print(e));
          precacheImage(AssetImage(dotenv.env['APP_ICON']!), context).catchError((e) => print(e));
        }
      });*/

    }
  }

  Future<void> updateLanguageLocale()async{
    final savedLang = await GetIt.instance.get<LocalStorage>().read(key: 'lang');
    if(localeFromLocal(savedLang) == null){
      AppLanguage.fetchLanguages().catchError((e){
        GetIt.instance.get<Logger>().e(e.toString());
        return <AppLanguage>[];
      }).then((languages){

        try{
          Locale? defaultLocal;
          final visible = languages.where((l)=>l.isVisible).toList();
          final defaultLanguage = visible.firstWhere((l)=>l.isDefaultLang);
          defaultLocal = localeFromLocal(defaultLanguage.locale);
          setLocale(defaultLocal!);
        }catch (e){
          GetIt.instance.get<Logger>().e(e);
        }
      });
    }
  }

  void __processAppSettings(DealResponse? res){

    LocalStorage lstorage = GetIt.instance.get<LocalStorage>();
    Global.settings.addAll(res!.data!['settings']);
    try {
      _customTextTheme = GoogleFonts.getTextTheme(Global.settings['google_font_family']);
    } catch (e) {
      _customTextTheme = GoogleFonts.getTextTheme('Montserrat');
    }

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
    AppConnectivity.shareUrl = Global.settings['share_url'];
    AppLocalization.countries = res.data!['countries'];
    AppLocalization.countryMap = {for (var country in AppLocalization.countries!) country['dialing_code'].toString(): country['code'].toString()};
    List countryCodes = AppLocalization.countries!.map((e) => e['dialing_code']).toList();
    AppLocalization.supportedCountries = intl_phone.countries.where((e) => countryCodes.contains(e.dialCode)).toList();
    // 设置最新版本号
    SimpleVersionChecker.setServerVersion(version: Global.settings['app_version']);
  }

  // 获取长协议名称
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

  // 加载部分短协议
  Future<void> fetchShortPages()async{
    final res = await Api().post(path: '/api/settings/getMultiplePages', payload: {
      'remarks': ['Price Info', 'Deal Rules', 'Mystery Rules', 'Service Rules', 'Home Announcement',]
    });
    if(res?.success ?? false){
      _processShortPages(res!.data!['pages']);
    }
  }

  // 处理短的协议
  void _processShortPages(List pages){
    for (var pageData in pages) {
      String remark = pageData['remark'];
      // 根据 remark 存入对应的全局变量
      if (remark == 'Price Info') {
        Global.settings['payment_page'] = <PageComponent, Translation>{
          PageComponent.title: Translation.fromFieldName('page', pageData),
          PageComponent.details: Translation.fromFieldName('details', pageData),
        };
      } else if (remark == 'Deal Rules') {
        Global.settings['deal_rules'] = <PageComponent, Translation>{
          PageComponent.title: Translation.fromFieldName('page', pageData),
          PageComponent.details: Translation.fromFieldName('details', pageData),
        };
      }else if(remark == 'Mystery Rules'){
        Global.settings['mystery_rules'] = <PageComponent, Translation>{
          PageComponent.title: Translation.fromFieldName('page', pageData),
          PageComponent.details: Translation.fromFieldName('details', pageData),
        };
      }else if(remark == 'Service Rules'){
        Global.settings['service_rules'] = <PageComponent, Translation>{
          PageComponent.title: Translation.fromFieldName('page', pageData),
          PageComponent.details: Translation.fromFieldName('details', pageData),
        };
      } else if (remark == 'Home Announcement') {
        Global.settings['home_announcement'] = Translation.fromFieldName('details', pageData);
      }
    }
  }


  /// Initialization for Deep Linking
  Future<void> initDeepLinks() async {
    _appLinks = AppLinks();
    /*// 冷启动
    try {
      final initialUri = await _appLinks.getInitialLink();
      if (initialUri != null) {
        // 延迟到 Widget 树挂载完成再处理
        WidgetsBinding.instance.addPostFrameCallback((_) {
          handleDeepLink(initialUri);
        });
      }
    } catch (e) {
      print('Failed to get initial uri: $e');
    }*/

    // Handle link when app is in warm state (front or background)
    _linkSubscription = _appLinks.uriLinkStream.listen((uri) async {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        handleDeepLink(uri);
      });
    });
  }

  @override
  void initState() {
    NotificationHandler.clearBadge();
    _connectivity.initialize();
    _connectivity.networkStream.listen(null);
    initDeepLinks();
    WidgetsBinding.instance.addObserver(this);
    /*WidgetsBinding.instance.addPostFrameCallback((_)async {
      if (_initUri != null) {
        handleDeepLink(_initUri!);
        _initUri = null; // 避免重复处理
      }
    });*/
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
          navigatorObservers: [routeObserver],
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
          routes: {
            '/profile': (context) => const DealAppLayout(index: 4,),
          },
        ),
      ),
    );
  }
}
