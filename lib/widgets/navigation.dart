import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import '../../../utils/toast.dart';
import '../config/definition.dart';
import '../enums/order_status.dart';
import '../enums/sorting_order.dart';
import '../enums/supported_locale.dart';
import '../enums/user_member_status.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/address.dart';
import '../models/deal_notification.dart';
import '../models/search_query.dart';
import '../models/tag.dart';
import '../models/user.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/authentication/register_pwd_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/idle_goods_screen/idle_goods_main_screen.dart';
import '../screens/notification/notification_screen.dart';
import '../screens/search/enums/distance_filter_option.dart';
import '../screens/search/enums/sorting_option.dart';
import '../screens/search/search_result_screen.dart';
import '../screens/search/enums/search_type.dart';
import '../screens/settings/setting_screen.dart';
import '../screens/user_profile/deal_record/legal_document_page.dart';
import '../screens/user_profile/profile_screen.dart';
import '../screens/user_profile/user_inactive_screen.dart';
import '../widgets/screen/platform_guide_tab.dart';
import '../services/api.dart';
import '../styles/color.dart';
import '../styles/material_icon_assets.dart';
import '../utils/dialog.dart';
import '../utils/misc.dart';

import 'appbar.dart';
import 'home_appbar_popup_menu.dart';
import 'composes/dialog/notice_dialog.dart';
import 'fixed_center_docked.dart';
import 'simple_version_checker.dart';

GetIt _getIt = GetIt.instance;

SearchQuery _searchQueryFromReplaceParams({
  List<Tag>? tags,
  Address? address,
  double? radius,
  dynamic keyword,
  Map<SortingOption, SortingOrder>? sortingOptions,
}) {
  Map<String, dynamic>? addressJson;
  if (address is PresetAddress) {
    addressJson = address.toJson()..removeWhere((k, v) => v == null);
  }
  final sorting = sortingOptions != null
      ? Map<SortingOption, SortingOrder>.from(sortingOptions)
      : Map<SortingOption, SortingOrder>.fromIterable(
    SortingOption.values,
    value: (_) => SortingOrder.none,
  );
  var distanceFilter = DistanceFilterOption.none;
  if ((sorting[SortingOption.distance] ?? SortingOrder.none) !=
      SortingOrder.none) {
    distanceFilter = DistanceFilterOption.nearest;
    sorting[SortingOption.distance] = SortingOrder.none;
  }
  final keywordText = keyword == null
      ? null
      : (keyword is String ? keyword : keyword.toString()).trim();
  return SearchQuery(
    radius: radius ?? 0,
    sortingOptions: sorting,
    distanceFilter: distanceFilter,
    tags: tags,
    keyword: keywordText?.isEmpty == true ? null : keywordText,
    status: OrderStatus.dealerApply,
    address: addressJson,
  );
}

void replaceWithHomeAndOpenSearch(
    BuildContext context, {
      List<Tag>? tags,
      Address? address,
      double? radius,
      dynamic keyword,
      Map<SortingOption, SortingOrder>? sortingOptions,
      SearchType type = SearchType.deal,
    }) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const DealAppLayout(index: 0)),
        (route) => false,
  );
  WidgetsBinding.instance.addPostFrameCallback((_) {
    final nav = navigatorKey.currentState;
    if (nav == null) return;
    final query = _searchQueryFromReplaceParams(
      tags: tags,
      address: address,
      radius: radius,
      keyword: keyword,
      sortingOptions: sortingOptions,
    );
    nav.push(
      MaterialPageRoute<void>(
        builder: (_) => SearchResultScreen(
          type: type,
          query: query,
          onFilter: (newType) {
            replaceWithHomeAndOpenSearch(
              navigatorKey.currentContext!,
              tags: tags,
              address: address,
              radius: radius,
              keyword: keyword,
              sortingOptions: sortingOptions,
              type: newType,
            );
          },
        ),
      ),
    );
  });
}

class DealAppLayout extends StatefulWidget {
  const DealAppLayout({
    super.key,
    required this.index,
    this.lastIndex,
    this.tags,
    this.address,
    this.radius,
    this.keyword,
    this.sortingOptions,
    this.type = SearchType.deal,
    this.initialAppIntroTab,
    this.initialAppIntroRevealJuryQa = false,
  });
  final int index;
  final SearchType type;
  final int? lastIndex;

  /// 玩法 WebView（appintro）首次載入後要切到的 H5 分頁 key，例如 `activate`。
  final String? initialAppIntroTab;

  /// 與 [initialAppIntroTab] 為 `qa` 時併用：載入後展開並捲動至含陪審說明的 Q&A 區塊（H5 `data-qa-jury-target`）。
  final bool initialAppIntroRevealJuryQa;

  /// Initial values of [tags] for search page when filter is clicked
  final List<Tag>? tags;

  /// Initial values of [address] for search page when filter is clicked
  final Address? address;

  /// Initial values of [radius] for search page when filter is clicked
  final double? radius;

  /// Initial values of [keyword] for search page when filter is clicked
  final dynamic keyword;

  /// Initial values of [sortingOptions] for search page if refreshed
  final Map<SortingOption, SortingOrder>? sortingOptions;

  @override
  State<DealAppLayout> createState() => _DealAppLayoutState();
}

class _DealAppLayoutState extends State<DealAppLayout> {
  final GlobalKey<UserProfileScreenState> _profileKey = GlobalKey<UserProfileScreenState>();
  final GlobalKey<PlatformGuideTabState> _platformGuideKey =
  GlobalKey<PlatformGuideTabState>();
  late final List<Widget> pages = [
    const HomeScreen(),
    PlatformGuideTab(
      key: _platformGuideKey,
      initialAppIntroTab: widget.initialAppIntroTab,
      initialAppIntroRevealJuryQa: widget.initialAppIntroRevealJuryQa,
    ),
    Container(), // Order screen
    NotificationScreen(
      onRead: (count) async {
        Global.notificationCount = count ?? await DealNotification.count();
        setState(() {});
      },
    ),
    UserProfileScreen(key: _profileKey,),
    // PaymentMethodScreen()
    // GiftWebScreen(),
  ];
  int _currentIndex = 0;
  int lastTime = 0;
  DateTime? currentBackPressTime;
  final User _user = _getIt.get<User>();
  Map<String, dynamic> currentCountry = AppLocalization.countries!
      .where((country) =>
  country['code'] == AppLocalization.currentCountryCode)
      .firstOrNull ??
      AppLocalization.countries?.first;
  List<PopupMenuEntry> popupMenuItems = [];

  int _lastClickIndex = -1;
  DateTime? _lastClickTime;
  final List<int> _doubleTapSupportedIndexes = [0, 4];

  @override
  void initState() {
    AppLocalization.currentLocale = AppLocalization.getCurrentLocale(navigatorKey.currentContext!);
    _currentIndex = widget.index;
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(milliseconds: 250));
      if(!mounted)return;
      if(Global.needsUpdate){
        SimpleVersionChecker.showUpdateDialog(context, Global.isForceUpdate);
        Global.needsUpdate = false;
      }

      if (_user.isLoggedIn) {
        await _user.updateUserStatus();
        if (_user.isAccountRestricted) {
          Map<String, dynamic> resData = await _user.fetchDeclinedDetails();
          if (!mounted) return;
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => UserInactiveScreen(
                details: resData['declined'],
                cantLogin: true,
              ),
            ),
          );
        }
        if (!(_user.hasPassword ?? false)) {
          await Future.delayed(const Duration(milliseconds: 250), () async{
            if (!mounted) return;
            AppToast.warn(L10n.of(context)!.noPassword);
            await Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const RegisterPwdScreen(),
              ),
            );
          });
        }

        await Future.wait([
              ()async{
            if(!mounted)return;
            await NoticeManager.checkAndShowNotice(context);
          }(),
          DealNotification.count().then((count) => Global.notificationCount = count)
        ]);
      }

      if(!mounted) return;
      final isHomeActive = ModalRoute.of(context)?.isCurrent ?? false;
      if(!_user.hasMembership &&  !Global.entryDialogShown && _currentIndex == 0 && isHomeActive){
        showEntrySelectDialog(context);
        Global.entryDialogShown = true;
      }
      setState(() {});
    });

  }

  @override
  void didChangeDependencies() {
    AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
    setState(() {

    });
    popupMenuItems = buildHomeAppbarPopupMenuItems(
      context,
      user: _user,
      includePlayHow: true,
      onPlayHowTap: () async {
        setState(() {
          Global.lastIndex = _currentIndex;
          _currentIndex = 1;
        });
        Global.notificationCount = await DealNotification.count();
        if (mounted) setState(() {});
      },
      onProfileWhenLoggedIn: () {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => const DealAppLayout(index: 4),
          ),
              (route) => false,
        );
      },
      onAfterLogout: () {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => const DealAppLayout(index: 0),
          ),
              (route) => false,
        );
      },
    );
    super.didChangeDependencies();
  }

  Future<void> _handlePlatformGuideBack() async {
    if (_currentIndex != 1 || widget.lastIndex != null) return;
    final st = _platformGuideKey.currentState;
    if (st != null && await st.tryGoBackInWebView()) {
      return;
    }
    if (!mounted) return;
    setState(() {
      _currentIndex = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    bool keyboardIsOpened = MediaQuery.of(context).viewInsets.bottom >= 25.0;
    return CustomWillPopScope(
      canReturn: false,
      onWillPop: () async {
        if (widget.lastIndex != null) {
          Navigator.of(context).pushAndRemoveUntil(
            PageRouteBuilder(
              pageBuilder: (context, animation1, animation2) => DealAppLayout(index: widget.lastIndex!),
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
            ),
                (route) => false,
          );
          return true;
        }
        if (_currentIndex == 1 && widget.lastIndex == null) {
          await _handlePlatformGuideBack();
          return false;
        } else {
          DateTime now = DateTime.now();
          if (currentBackPressTime == null || now.difference(currentBackPressTime!) > const Duration(seconds: 2)) {
            currentBackPressTime = now;
            AppToast.warn(L10n.of(context)!.pressAgainToQuit);
            return false;
          }
          setState(() {
            currentBackPressTime = null;
          });
          SystemNavigator.pop();
          return true;
        }
      },
      child: Scaffold(
        appBar: buildAppBar(
          _currentIndex,
          popupMenuItems,
          currentCountry,
          lastIndex: widget.lastIndex,
          onPlatformGuideBack: _handlePlatformGuideBack,
        ),
        floatingActionButton: keyboardIsOpened
            ? Container()
            : SizedBox(
          width: 80,
          height: 80,
          child: FloatingActionButton(
            heroTag: null,
            onPressed: () async {
              /*if (!_user.isLoggedIn) {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const AuthenticationScreen(),
                          ),
                        );
                      } else {
                        await _user.updateUserStatus();
                        if (!context.mounted) return;
                        if (!_user.active) {
                          genericDialog(
                            context: context,
                            title: L10n.of(context)!.cannotCreate,
                            msg: L10n.of(context)!.inactiveUser,
                          );
                          return;
                        }
                        if (!_user.canPost) {
                          genericDialog(
                              context: context,
                              title: L10n.of(context)!.cantPostTitle,
                              msg: L10n.of(context)!.cantPostTip);
                          return;
                        }
                        ComplianceDialog.show(context, onConfirm: ()async{
                          await Api().get(
                            path: '/api/order/check-limit',
                            queries: {
                              'country_code': AppLocalization.currentCountryCode,
                            },
                          )?.then((res) {
                            if (res.success) {
                              if(context.mounted){
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const OrderScreen(),
                                  ),
                                );
                              }
                            } else {
                              AppToast.info(res.message);
                            }
                          });
                        });
                      }*/
              _navigatorToSearchResult();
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
        // body: pages[_currentIndex],
        body: IndexedStack(
          index: _currentIndex,
          children: pages, // 保持 pages 列表中的所有 Widget
        ),
        resizeToAvoidBottomInset: _currentIndex == 0 ? false : true,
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

  /// Bottom nav actions
  void _onItemClick(int index) async {
    closeKeyboard();

    DateTime now = DateTime.now();
    if (_doubleTapSupportedIndexes.contains(index) && _currentIndex == index) {
      if (_lastClickIndex == index &&
          _lastClickTime != null &&
          now.difference(_lastClickTime!) < const Duration(milliseconds: 300)) {

        // 触发双击事件
        _handleDoubleTap(index);

        // 重置时间并直接结束，不触发下面的普通点击逻辑
        _lastClickTime = null;
        return;
      }
    }
    // 记录当前点击作为下一次的参照
    _lastClickIndex = index;
    _lastClickTime = now;

    if (_user.isLoggedIn) {
      await _user.updateUserStatus();
      if (_user.isAccountRestricted) {
        Map<String, dynamic> resData = await _user.fetchDeclinedDetails();
        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => UserInactiveScreen(
              details: resData['declined'],
              cantLogin: true,
            ),
          ),
        );
      }
    }
    if (!mounted) return;
    if (index == 4) {
      if(_user.isLoggedIn && !_user.hasMembership){
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_)=>IdleGoodsMainScreen(initTab: MainTab.profile,)));
        return;
      }
      _profileKey.currentState?.fetchData();
      _profileKey.currentState?.refreshOnTabSwitch();
    }
    if (!_getIt<User>().isLoggedIn &&
        pages[index] is! HomeScreen &&
        index != 1) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const AuthenticationScreen(),
          // builder: (context) => const PaymentMethodScreen(),
        ),
      );
    } else {
      setState(() {
        Global.lastIndex = _currentIndex;
      });

      switch (index) {
        case 1:
          setState(() {
            Global.lastIndex = _currentIndex;
            _currentIndex = 1;
          });
          Global.notificationCount = await DealNotification.count();
          if (mounted) setState(() {});
          return;
        case 2:
        /*await _user.updateUserStatus();
          if (!mounted) return;
          if (!_user.active) {
            genericDialog(
              context: context,
              title: L10n.of(context)!.cannotCreate,
              msg: L10n.of(context)!.inactiveUser,
            );
            return;
          }
          if (!context.mounted) return;
          await Api().get(
            path: '/api/order/check-limit',
            queries: {
              'country_code': AppLocalization.currentCountryCode,
            },
          )?.then((res) {
            if (res.success) {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const OrderScreen(),
                ),
              );
            } else {
              AppToast.info(res.message);
            }
          });*/
          _navigatorToSearchResult();
          return;
      }

      _currentIndex = index;
      if(_user.hasMembership){
        Global.notificationCount = await DealNotification.count();
      }
      if (mounted) setState(() {});
    }
  }

  void _handleDoubleTap(int index) {
    switch (index) {
      case 0:
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_)=>IdleGoodsMainScreen()));
        break;
      case 4:
        Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_)=>IdleGoodsMainScreen(initTab: MainTab.profile,)));
        break;
    }
  }
  Future<void> _checkAppVersion() async {
    try {
      final res = await Future.wait([
        _getForceUpdate(),
        SimpleVersionChecker.isUpdateAvailable()
      ]);
      bool needsUpdate = res[1] as bool;
      bool forceUpdate = res[1] ?? true;
      if (needsUpdate && mounted) {
        SimpleVersionChecker.showUpdateDialog(context, forceUpdate);
      }
    } catch (e) {
      debugPrint('版本检查失败: $e');
    }
  }
  Future<bool?> _getForceUpdate() async{
    final res = await Api().get(path: 'api/settings/key', queries: {'key': 'app_force_update'});
    if(res?.success ?? false){
      return  res?.data!['data'] == '1';
    }
    return null;
  }
  void _navigatorToSearchResult(){
    final query = SearchQuery(
      sortingOptions: Map.fromIterable(SortingOption.values, value: (e) => SortingOrder.none),
    );
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => SearchResultScreen(
          type: SearchType.all,
          query: query,
          onFilter: (type) {
            replaceWithHomeAndOpenSearch(
              navigatorKey.currentContext!,
              type: type,
            );
          },
        ),
      ),
    );
  }
}
