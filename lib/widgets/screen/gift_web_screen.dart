import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logger/logger.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

import '../../config/definition.dart';
import '../../enums/sorting_order.dart';
import '../../enums/supported_locale.dart';
import '../../l10n/l10n.dart';
import '../../models/deal_notification.dart';
import '../../models/search_query.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/notification/notification_screen.dart';
import '../../screens/search/enums/sorting_option.dart';
import '../../screens/search/search_result_screen.dart';
import '../../screens/user_profile/profile_screen.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../../styles/material_icon_assets.dart';
import '../fixed_center_docked.dart';
import '../navigation.dart';
import 'jbj_webview.dart';
import 'platform_guide_tab.dart'; // 导入插件

class GiftWebScreen extends StatefulWidget {
  const GiftWebScreen({
    super.key,
  });

  @override
  State<GiftWebScreen> createState() => _GiftWebScreenState();
}

class _GiftWebScreenState extends State<GiftWebScreen> {
  late final WebViewController _controller;
  bool _isControllerInitialized = false;
  int _currentIndex = 2;
  final GlobalKey<PlatformGuideTabState> _platformGuideKey =
  GlobalKey<PlatformGuideTabState>();
  final GlobalKey<UserProfileScreenState> _profileKey = GlobalKey<UserProfileScreenState>();
  String? initialAppIntroTab = 'plan';
  late final List<Widget> pages = [
    const HomeScreen(),
    PlatformGuideTab(
      key: _platformGuideKey,
      initialAppIntroTab: initialAppIntroTab,
    ),
    Container(), // Order screen
    NotificationScreen(
      onRead: (count) async {
        Global.notificationCount = count ?? await DealNotification.count();
        setState(() {});
      },
    ),
    UserProfileScreen(key: _profileKey,)
    // PaymentMethodScreen()
  ];
  @override
  void initState() {
    super.initState();
    _initWebView();
  }

  // 核心逻辑：异步初始化
  Future<void> _initWebView() async {
    try {
      final res = await Api().get(path: 'api/user/gift');
      final targetUrl = res!.data!['url'] as String;
      final customUA = await webViewUserAgentWithJbjAppSuffix();
      late final PlatformWebViewControllerCreationParams params;
      if (WebViewPlatform.instance is WebKitWebViewPlatform) {
        params = WebKitWebViewControllerCreationParams(
          allowsInlineMediaPlayback: true, // 允许行内播放（扫码关键）
          mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{}, // 允许自动播放
        );
      } else {
        params = const PlatformWebViewControllerCreationParams();
      }
      _controller =  WebViewController.fromPlatformCreationParams(params);
      _controller
        ..setJavaScriptMode(JavaScriptMode.unrestricted)
        ..setUserAgent(customUA)
        ..setNavigationDelegate(
          NavigationDelegate(),
        )
        ..loadRequest(Uri.parse(targetUrl));

      attachAndroidWebViewCameraPermissions(_controller);

      if (mounted) {
        setState(() {
          _isControllerInitialized = true;
        });
      }
    } catch (e, s) {
      getIt.get<Logger>().e(e, stackTrace: s);
      _handleFailure();
    }
  }

// 统一的失败处理函数
  void _handleFailure() {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(L10n.of(context)!.unknownError), duration: Duration(seconds: 2)),
    );
    Future.delayed(const Duration(milliseconds: 500), () {
      if (mounted) Navigator.of(context).pop();
    });
  }

  Future<void> _handleWebBack() async {
    if (await _controller.canGoBack()) {
      await _controller.goBack();
      return;
    }
    if (mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    bool keyboardIsOpened = MediaQuery.of(context).viewInsets.bottom >= 25.0;
    if (!_isControllerInitialized) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        await _handleWebBack();
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.black,
          elevation: 0,
          toolbarHeight: 40,
          automaticallyImplyLeading: false,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Colors.white,
              size: 20,
            ),
            onPressed: _handleWebBack,
          ),
          leadingWidth: 40,
        ),
        body: SafeArea(
          top: false,
          child: WebViewWidget(controller: _controller),
        ),
        floatingActionButton: keyboardIsOpened
            ? Container()
            : SizedBox(
          width: 80,
          height: 80,
          child: FloatingActionButton(
            heroTag: null,
            onPressed: () async {

              final query = SearchQuery(
                sortingOptions: Map.fromIterable(SortingOption.values, value: (e) => SortingOrder.none),
              );
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => SearchResultScreen(query: query),
                ),
              );
            },
            backgroundColor: Colors.transparent,
            elevation: 0,
            child: Image.asset(
              dotenv.env['APP_ICON']!,
              width: 52,
              height: 52,
              errorBuilder: (context, error, stackTrace) => Image.asset(
                'assets/images/icon_108x108.png',
                width: 52,
                height: 52,
              ),
            ),
          ),
        ),
        floatingActionButtonLocation: const FixedCenterDocked(offset: 28),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            border: Border.all(
              width: 0.5,
              color: AppColor.paragraph.withOpacity(0.6),
            ),
          ),
          child: BottomNavigationBar(
            elevation: 5,
            backgroundColor: Colors.white,
            type: BottomNavigationBarType.fixed,
            selectedItemColor: AppColor.primary,
            unselectedItemColor: AppColor.paragraph,
            showSelectedLabels: true,
            showUnselectedLabels: true,
            items: <BottomNavigationBarItem>[
              BottomNavigationBarItem(
                icon: Image.asset(
                  'assets/images/btn/home_inactive.png',
                  height: 18,
                ),
                activeIcon: Image.asset(
                  'assets/images/btn/home.png',
                  height: 18,
                ),
                label: L10n.of(context)!.home,
              ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  MaterialIconAssets.lightbulbInactive,
                  width: 20,
                  height: 20,
                  fit: BoxFit.contain,
                ),
                activeIcon: ColorFiltered(
                  colorFilter:
                  ColorFilter.mode(AppColor.primary, BlendMode.srcIn),
                  child: Image.asset(
                    MaterialIconAssets.lightbulbActive,
                    width: 20,
                    height: 20,
                    fit: BoxFit.contain,
                  ),
                ),
                label: L10n.of(context)!.playHow,
              ),
              BottomNavigationBarItem(
                icon: const SizedBox(width: 64, height: 28),
                label: '',
              ),
              BottomNavigationBarItem(
                icon: Stack(
                  children: [
                    Transform.translate(
                      offset: const Offset(0, -2),
                      child: Image.asset(
                        MaterialIconAssets.notificationsInactive,
                        width: 24,
                        height: 24,
                        fit: BoxFit.contain,
                      ),
                    ),
                    if (Global.notificationCount != null && Global.notificationCount! > 0)
                      Transform.translate(
                        offset: const Offset(14, -6),
                        child: Container(
                          height: 20,
                          width: 20,
                          decoration: BoxDecoration(
                            color: AppColor.secondary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            (Global.notificationCount ?? 0) > 99 ? '99+' : Global.notificationCount.toString(),
                            style: const TextStyle(color: Colors.white, fontSize: 9),
                          ),
                        ),
                      ),
                  ],
                ),
                activeIcon: Stack(
                  children: [
                    Transform.translate(
                      offset: const Offset(0, -2),
                      child: ColorFiltered(
                        colorFilter: ColorFilter.mode(
                          AppColor.primary,
                          BlendMode.srcIn,
                        ),
                        child: Image.asset(
                          MaterialIconAssets.notificationsActive,
                          width: 24,
                          height: 24,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                    if (Global.notificationCount != null && Global.notificationCount! > 0)
                      Transform.translate(
                        offset: const Offset(14, -6),
                        child: Container(
                          height: 20,
                          width: 20,
                          decoration: BoxDecoration(
                            color: AppColor.secondary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            (Global.notificationCount ?? 0) > 99 ? '99+' : Global.notificationCount.toString(),
                            style: const TextStyle(color: Colors.white, fontSize: 9),
                          ),
                        ),
                      ),
                  ],
                ),
                label: AppLocalization.currentLocale == SupportedLocale.en
                    ? '${L10n.of(context)!.notification.substring(0, 5)}s'
                    : L10n.of(context)!.notification,
              ),
              // BottomNavigationBarItem(
              //   icon: Image.asset(
              //     'assets/images/btn/near_inactive.png',
              //     height: 18,
              //   ),
              //   activeIcon: Image.asset(
              //     'assets/images/btn/near.png',
              //     height: 18,
              //   ),
              //   label: L10n.of(context)!.nearby,
              // ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  'assets/images/btn/user_inactive.png',
                  height: 18,
                ),
                activeIcon: Image.asset(
                  'assets/images/btn/user.png',
                  height: 18,
                ),
                label: L10n.of(context)!.profile2,
              ),
            ],
            currentIndex: _currentIndex,
            onTap: _onItemClick,
          ),
        ),
      ),
    );
  }

  void _onItemClick(int index) {
    if (index == _currentIndex) return;

    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        pageBuilder: (context, anim1, anim2) => DealAppLayout(index: index),
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
      ),
          (route) => false,
    );
  }
}