import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../enums/user_member_status.dart';
import '../../l10n/l10n.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../utils/common.dart';
import '../../utils/misc.dart';
import '../../utils/toast.dart';
import '../../widgets/navigation.dart';
import '../idle_market/idle_market_home_screen.dart';
import '../idle_market/idle_market_search_screen.dart';
import '../user_profile/user_inactive_screen.dart';
import 'auth/idle_goods_auth_screen.dart';
import 'profile/mine_provider.dart';
import 'profile/mine_screen.dart';
import 'widget/product_screen.dart';

class IdleGoodsMainScreen extends StatefulWidget {
  final MainTab initTab;

  const IdleGoodsMainScreen({super.key, this.initTab = MainTab.home});

  @override
  State<IdleGoodsMainScreen> createState() => _IdleGoodsMainScreenState();
}

class _IdleGoodsMainScreenState extends State<IdleGoodsMainScreen> {
  MainTab _currentTab = MainTab.home;
  DateTime? _currentBackPressTime;

  int _getStackIndex(MainTab tab) {
    switch (tab) {
      case MainTab.home:
        return 0;
      case MainTab.search:
        return 1;
      case MainTab.publish:
        return 0;
      case MainTab.profile:
        return 2;
      case MainTab.timeTrade:
        return 0; // 兜底保护，实际上会被 onTap 拦截
    }
  }

  MainTab? _lastClickTab;
  DateTime? _lastClickTime;

  // 允许双击的 Tab 白名单：首页和我的
  final List<MainTab> _doubleTapSupportedTabs = [MainTab.home, MainTab.profile];

  // 具体的双击业务分发处理
  void _handleDoubleTap(MainTab tab) {
    final user = getIt.get<User>();
    switch (tab) {
      case MainTab.home:
        pushReplaceScreen(context, DealAppLayout(index: 0));
        break;
      case MainTab.profile:
        if (user.hasMembership) {
          pushReplaceScreen(context, DealAppLayout(index: 4));
        }
        break;
      default:
        break;
    }
  }

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initTab;
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      canReturn: false,
      onWillPop: () async {
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
          return true;
        }
        final now = DateTime.now();
        if (_currentBackPressTime == null ||
            now.difference(_currentBackPressTime!) > const Duration(seconds: 2)) {
          _currentBackPressTime = now;
          AppToast.warn(L10n.of(context)!.pressAgainToQuit);
          return false;
        }
        setState(() {
          _currentBackPressTime = null;
        });
        SystemNavigator.pop();
        return true;
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF9F9F9),
        body: SafeArea(
          child: IndexedStack(
            index: _getStackIndex(_currentTab),
            children: [
              IdleMarketHomeScreen(), // 產品首页
              IdleMarketSearchScreen(), // 搜尋物品
              MineScreen(), // 我的
            ],
          ),
        ),
        bottomNavigationBar: LayoutBuilder(
          builder: (context, constraints) {
            final publishLabel = L10n.of(context)!.postItem;
            final itemWidth = constraints.maxWidth / 5;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                BottomNavigationBar(
                  currentIndex: _currentTab.index,
                  type: BottomNavigationBarType.fixed,
                  selectedItemColor: const Color(0xFF111111),
                  unselectedItemColor: Colors.grey,
                  selectedFontSize: 12,
                  unselectedFontSize: 12,
                  onTap: onTap,
                  items: [
                    BottomNavigationBarItem(
                        icon: Image.asset(
                          'assets/images/btn/home_inactive.png',
                          height: 24,
                          width: 24,
                        ),
                        activeIcon: ColorFiltered(
                          colorFilter: ColorFilter.mode(
                              AppColor.primary, BlendMode.srcIn),
                          child: Image.asset(
                            'assets/images/btn/home.png',
                            width: 24,
                            height: 24,
                            fit: BoxFit.contain,
                          ),
                        ),
                        label: L10n.of(context)!.idleGoodsHome),
                    BottomNavigationBarItem(
                        icon: Icon(Icons.search_rounded, size: 24),
                        label: L10n.of(context)!.searchItems),
                    BottomNavigationBarItem(
                        icon: Icon(Icons.add,
                            size: 24, color: AppColor.secondary),
                        activeIcon: Icon(Icons.add,
                            size: 24, color: AppColor.secondary),
                        label: ''),
                    BottomNavigationBarItem(
                        icon: ColorFiltered(
                          colorFilter: ColorFilter.mode(
                              AppColor.paragraph, BlendMode.srcIn),
                          child: Image.asset(
                            'assets/images/more_time_108dp_FFFFFF.png',
                            width: 26,
                            height: 26,
                            fit: BoxFit.contain,
                          ),
                        ),
                        activeIcon: ColorFiltered(
                          colorFilter: ColorFilter.mode(
                              AppColor.primary, BlendMode.srcIn),
                          child: Image.asset(
                            'assets/images/more_time_96dp_000000.png',
                            width: 24,
                            height: 24,
                            fit: BoxFit.contain,
                          ),
                        ),
                        label: L10n.of(context)!.timeTrading),
                    BottomNavigationBarItem(
                        icon: Icon(Icons.person_outline_rounded, size: 24),
                        label: L10n.of(context)!.profile2),
                  ],
                ),
                Positioned(
                  left: itemWidth * 2,
                  width: itemWidth,
                  // 与 BottomNavigationBar 其它 label 对齐，需加上系统底部安全区
                  bottom: 8 + MediaQuery.paddingOf(context).bottom,
                  child: IgnorePointer(
                    child: Text(
                      publishLabel,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12,
                        height: 1.2,
                        color: AppColor.secondary,
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  void _refreshMineHeader() {
    final user = getIt.get<User>();
    if (!user.isLoggedIn) return;

    final provider = getIt.get<MineProvider>();
    provider.loadCounts();
    provider.loadBlindBoxSummary();
  }

  void onTap(int index) async {
    closeKeyboard();
    final user = getIt.get<User>();
    final clickTab = MainTab.values[index];
    DateTime now = DateTime.now();

    if (_doubleTapSupportedTabs.contains(clickTab) && _currentTab == clickTab) {
      if (_lastClickTab == clickTab &&
          _lastClickTime != null &&
          now.difference(_lastClickTime!) < const Duration(milliseconds: 300)) {
        _handleDoubleTap(clickTab);

        _lastClickTime = null;
        return;
      }
    }

    // 记录单次点击
    _lastClickTab = clickTab;
    _lastClickTime = now;
    if (user.isLoggedIn) {
      await user.updateUserStatus();
      if (user.isAccountRestricted) {
        Map<String, dynamic> resData = await user.fetchDeclinedDetails();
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
    if (clickTab == MainTab.timeTrade) {
      Navigator.of(context).push(
          MaterialPageRoute(builder: (_) => DealAppLayout(index: 0)));
      return;
    }
    if (clickTab == MainTab.profile) {
      if (!user.isLoggedIn) {
        pushScreen(context, IdleGoodsAuthScreen());
        return;
      }
      if (_currentTab != MainTab.profile) {
        _refreshMineHeader();
      }
    }
    if (clickTab == MainTab.publish) {
      if (!user.isLoggedIn) {
        pushScreen(context, IdleGoodsAuthScreen());
        return;
      }
      context.loaderOverlay.show();
      await user.updateUserStatus();
      if (user.banned) {
        Map<String, dynamic> resData = await user.fetchDeclinedDetails();
        if (!mounted) return;
        context.loaderOverlay.hide();
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => UserInactiveScreen(
              details: resData['declined'],
            ),
          ),
        );
      }
      if (!mounted) return;
      context.loaderOverlay.hide();
      final res = await pushScreen<bool>(context, ProductScreen());
      if (res == true && mounted) {
        _refreshMineHeader();
        setState(() {
          _currentTab = MainTab.profile;
        });
      }
      return;
    }
    setState(() {
      _currentTab = clickTab;
    });
  }
}
