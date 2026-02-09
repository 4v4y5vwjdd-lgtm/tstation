import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../utils/toast.dart';
import '../config/definition.dart';
import '../enums/page_component.dart';
import '../enums/sorting_order.dart';
import '../enums/supported_locale.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/address.dart';
import '../models/deal_notification.dart';
import '../models/search_query.dart';
import '../models/tag.dart';
import '../models/translation.dart';
import '../models/user.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/authentication/register_pwd_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/notification/notification_screen.dart';
import '../screens/order/order_screen.dart';
import '../screens/payment_method_screen.dart';
import '../screens/search/enums/sorting_option.dart';
import '../screens/search/search_result_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/settings/setting_screen.dart';
import '../screens/user_profile/deal_record/legal_document_page.dart';
import '../screens/user_profile/profile_screen.dart';
import '../screens/user_profile/user_inactive_screen.dart';
import '../services/api.dart';
import '../styles/color.dart';
import '../utils/compliance_dialog.dart';
import '../utils/dialog.dart';
import '../utils/misc.dart';

import 'appbar.dart';
import 'fixed_center_docked.dart';
import 'simple_version_checker.dart';

GetIt _getIt = GetIt.instance;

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
    this.type = SearchType.deal
  });
  final int index;
  final SearchType type;
  final int? lastIndex;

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
  late final List<Widget> pages = [
    const HomeScreen(),
    SearchScreen(
      tags: widget.tags,
      address: widget.address,
      radius: widget.radius,
      keyword: widget.keyword,
      sortingOptions: widget.sortingOptions,
      type: widget.type,
    ),
    Container(), // Order screen
    NotificationScreen(
      onRead: (count) async {
        Global.notificationCount = count ?? await DealNotification.count();
        setState(() {});
      },
    ),
    UserProfileScreen(key: _profileKey,)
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

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(const Duration(milliseconds: 250));

      await _checkAppVersion();

      if (_user.isLoggedIn) {
        await _user.updateUserStatus();
        if (_user.banned) {
          Map<String, dynamic> resData = await _user.fetchDeclinedDetails();
          if (!mounted) return;
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => UserInactiveScreen(
                details: resData['declined'],
              ),
            ),
          );
        }
      }
      if (!(_user.hasPassword ?? false) && _user.isLoggedIn) {
        await Future.delayed(const Duration(milliseconds: 250), () {
          AppToast.warn(L10n.of(context)!.noPassword);
          if (!mounted) return;
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => const RegisterPwdScreen(),
            ),
          );
        });
      }
      Global.notificationCount = await DealNotification.count();
      setState(() {});
    });
    AppLocalization.currentLocale = AppLocalization.getCurrentLocale(navigatorKey.currentContext!);
    _currentIndex = widget.index;
    super.initState();
  }

  @override
  void didChangeDependencies() {
    AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
    setState(() {

    });
    final userAgreementTitle =  Global.settings['terms_conditions_title'].get(AppLocalization.currentLocale!)?? '';

    final privacyTitle = Global.settings['privacy_policy_title'].get(AppLocalization.currentLocale!) ??'';


    popupMenuItems = [
      if (_user.isLoggedIn) ...[
        PopupMenuItem(
          value: 0,
          onTap: () async {
            await _user.updateUserStatus();
            if (!mounted) return;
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
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const OrderScreen(),
                    ),
                  );
                } else {
                  AppToast.info(res.message);
                }
              });
            });
          },
          child: Row(
            children: [
              Icon(
                Icons.add,
                color: AppColor.paragraph,
                size: 15,
              ),
              const SizedBox(
                width: 5,
              ),
              Text.rich(
                TextSpan(
                  text: L10n.of(context)!.post,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(
          height: 5,
        ),
      ],
      PopupMenuItem(
        value: 1,
        onTap: () {
          if (_user.isLoggedIn) {
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => const DealAppLayout(index: 4),
              ),
              (route) => false,
            );
          } else {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const AuthenticationScreen(),
              ),
            );
          }
        },
        child: Row(
          children: [
            Image.asset(
              'assets/images/btn/user_inactive.png',
              height: 15,
              width: 15,
            ),
            const SizedBox(
              width: 5,
            ),
            Text.rich(
              TextSpan(
                text: L10n.of(context)!.profile2,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
      const PopupMenuDivider(
        height: 5,
      ),
      if (_user.isLoggedIn) ...[
        PopupMenuItem(
          value: 2,
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const SettingScreen(),
              ),
            );
          },
          child: Row(
            children: [
              Icon(
                Icons.settings,
                color: AppColor.paragraph,
                size: 15,
              ),
              const SizedBox(
                width: 5,
              ),
              Text.rich(
                TextSpan(
                  text: L10n.of(context)!.setting,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
        const PopupMenuDivider(
          height: 5,
        ),
      ],
      PopupMenuItem(
        value: 3,
        onTap: () {
          languageSwitch(context);
        },
        child: Row(
          children: [
            Icon(
              Icons.language,
              color: AppColor.paragraph,
              size: 15,
            ),
            const SizedBox(
              width: 5,
            ),
            Text.rich(
              TextSpan(
                text: L10n.of(context)!.language,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
      ),
      if (_user.isLoggedIn) ...[
        const PopupMenuDivider(
          height: 5,
        ),
        PopupMenuItem(
          value: 4,
          onTap: () async {
            context.loaderOverlay.show();
            await _user.logout().then((value) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => const DealAppLayout(index: 0),
                ),
                (route) => false,
              );
              context.loaderOverlay.hide();
            });
          },
          child: Row(
            children: [
              Icon(
                Icons.logout,
                color: AppColor.paragraph,
                size: 15,
              ),
              const SizedBox(
                width: 5,
              ),
              Text.rich(
                TextSpan(
                  text: L10n.of(context)!.logout,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
      // 用户协议和隐私政策
      if (!_user.isLoggedIn) ...[
        const PopupMenuDivider(
          height: 5,
        ),
        PopupMenuItem(
          value: 5,
          onTap: () async {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => LegalDocumentPage(
                    title: userAgreementTitle, remark: 'Terms and Conditions'),
              ),
            );
          },
          child: Row(
            children: [
              Icon(
                Icons.privacy_tip_outlined,
                color: AppColor.paragraph,
                size: 15,
              ),
              const SizedBox(
                width: 5,
              ),
              Text.rich(
                TextSpan(
                  text: userAgreementTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
      if (!_user.isLoggedIn) ...[
        const PopupMenuDivider(
          height: 5,
        ),
        PopupMenuItem(
          value: 6,
          onTap: () async {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => LegalDocumentPage(
                    title: privacyTitle, remark: 'Privacy Policy'),
              ),
            );
          },
          child: Row(
            children: [
              Icon(
                Icons.privacy_tip_outlined,
                color: AppColor.paragraph,
                size: 15,
              ),
              const SizedBox(
                width: 5,
              ),
              Text.rich(
                TextSpan(
                  text: privacyTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    ];
    super.didChangeDependencies();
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
        ),
        floatingActionButton: keyboardIsOpened
            ? Container()
            : SizedBox(
                height: 50,
                width: 50,
                child: FittedBox(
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
                      width: 18,
                      height: 18,
                      errorBuilder: (context, error, stackTrace) => Image.asset(
                        'assets/images/icon_108x108.png',
                        width: 50,
                        height: 50,
                      ),
                    ),
                  ),
                ),
              ),
        floatingActionButtonLocation: const FixedCenterDocked(offset: 25),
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
                  'assets/images/btn/search_inactive.png',
                  height: 18,
                ),
                activeIcon: Image.asset(
                  'assets/images/btn/search.png',
                  height: 18,
                ),
                label: L10n.of(context)!.search,
              ),
              BottomNavigationBarItem(
                icon: SizedBox()/*Image.asset(
                  dotenv.env['APP_ICON']!,
                  height: 50,
                  width: 50,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Image.asset(
                    'assets/images/icon_108x108.png',
                    height: 50,
                    width: 50,
                  ),
                )*/,
                label: '',
              ),
              BottomNavigationBarItem(
                icon: Stack(
                  children: [
                    Transform.translate(
                      offset: const Offset(0, -2),
                      child: SizedBox(
                        height: 18,
                        child: Icon(
                          Symbols.notifications,
                          color: AppColor.paragraph,
                          size: 22,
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
                activeIcon: Stack(
                  children: [
                    Transform.translate(
                      offset: const Offset(0, -2),
                      child: SizedBox(
                        height: 18,
                        child: Icon(
                          Symbols.notifications,
                          color: AppColor.primary,
                          size: 22,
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
    if (_user.isLoggedIn) {
      await _user.updateUserStatus();
      if (_user.banned) {
        Map<String, dynamic> resData = await _user.fetchDeclinedDetails();
        if (!mounted) return;
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => UserInactiveScreen(
              details: resData['declined'],
            ),
          ),
        );
      }
    }
    if (!mounted) return;
    if (!_getIt<User>().isLoggedIn && pages[index] is! HomeScreen && pages[index] is! SearchScreen) {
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
          if (!context.mounted) return;
          // To pass in the last index for the search page
          // 取消清除所有路由,避免清除其他页面的状态
          // Navigator.of(context).pushAndRemoveUntil(
          //   PageRouteBuilder(
          //     pageBuilder: (context, animation1, animation2) => DealAppLayout(
          //       index: 1,
          //       lastIndex: Global.lastIndex,
          //     ),
          //     transitionDuration: Duration.zero,
          //     reverseTransitionDuration: Duration.zero,
          //   ),
          //   (route) => false,
          // );
          break;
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
          final query = SearchQuery(
            sortingOptions: Map.fromIterable(SortingOption.values, value: (e) => SortingOrder.none),
          );
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => SearchResultScreen(query: query),
            ),
          );
          return;
      }

      _currentIndex = index;
      Global.notificationCount = await DealNotification.count();

      if (index == 4) {
        _profileKey.currentState?.fetchData();
      }
      if (mounted) setState(() {});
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

}
