import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import 'package:get_it/get_it.dart';

import '../config/definition.dart';
import '../enums/order_status.dart';
import '../enums/sorting_order.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/address.dart';
import '../models/optional.dart';
import '../models/search_query.dart';
import '../models/tag.dart';
import '../models/user.dart';
import '../screens/authentication/authentication_screen.dart';
import '../screens/home/home_screen.dart';
import '../screens/order/order_screen.dart';
import '../screens/search/enums/sorting_option.dart';
import '../screens/search/search_result_screen.dart';
import '../screens/search/search_screen.dart';
import '../screens/user_profile/profile_screen.dart';
import '../screens/user_profile/settings/setting_screen.dart';
import '../services/api.dart';
import '../styles/color.dart';
import '../utils/deal.dart';
import '../utils/dialog.dart';
import '../../../utils/toast.dart';
import 'keyword_box.dart';
import 'popup_menu.dart';
import '../screens/home/nearby_screen.dart';

GetIt _getIt = GetIt.instance;

class DealAppLayout extends StatefulWidget {
  DealAppLayout({
    super.key,
    required this.index,
    this.lastIndex,
    this.tags,
    this.address,
    this.radius,
    this.keyword,
    this.sortingOptions,
  });
  final int index;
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

  late final List<Widget> pages = [
    const HomeScreen(),
    SearchScreen(
      tags: tags,
      address: address,
      radius: radius,
      keyword: keyword,
      sortingOptions: sortingOptions,
    ),
    Container(), // Order screen
    const NearbyScreen(),
    const UserProfileScreen()
  ];

  @override
  State<DealAppLayout> createState() => _DealAppLayoutState();
}

class _DealAppLayoutState extends State<DealAppLayout> {
  int _currentIndex = 0;
  int lastTime = 0;
  DateTime? currentBackPressTime;
  final User _user = _getIt.get<User>();
  final currentCountry =
      AppLocalization.countries!.where((country) => country['code'] == AppLocalization.currentCountryCode).first;

  @override
  void initState() {
    AppLocalization.currentLocale = AppLocalization.getCurrentLocale(navigatorKey.currentContext!);
    _currentIndex = widget.index;
    super.initState();
  }

  List<PopupMenuEntry> popupMenuItems = [];

  @override
  void didChangeDependencies() {
    popupMenuItems = [
      if (_user.isLoggedIn) ...[
        PopupMenuItem(
          value: 0,
          onTap: () async {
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
                builder: (context) => DealAppLayout(index: 4),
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
            await _user.logout().then((value) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(
                  builder: (context) => DealAppLayout(index: 0),
                ),
                (route) => false,
              );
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
        appBar: _currentIndex == 1
            ? AppBar(
                backgroundColor: AppColor.primary,
                actions: [
                  PopupMenu(
                    iconColor: AppColor.primary,
                    items: popupMenuItems,
                  )
                ],
                titleSpacing: 0,
                automaticallyImplyLeading: false,
                leading: IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios,
                    color: Colors.white,
                    size: 20,
                  ),
                  onPressed: () {
                    if (widget.lastIndex != null) {
                      Navigator.of(context).pushAndRemoveUntil(
                        PageRouteBuilder(
                          pageBuilder: (context, animation1, animation2) => DealAppLayout(index: widget.lastIndex!),
                          transitionDuration: Duration.zero,
                          reverseTransitionDuration: Duration.zero,
                        ),
                        (route) => false,
                      );
                    }
                  },
                ),
                title: Text(
                  L10n.of(context)!.searchDeal,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                  ),
                ),
                centerTitle: true,
                elevation: 2,
              )
            : AppBar(
                elevation: 2,
                backgroundColor: Colors.white,
                titleSpacing: 0,
                leading: GestureDetector(
                  onTap: () {
                    countrySwitch(context);
                  },
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        displayCountryName(currentCountry),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w400,
                          color: AppColor.title,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(right: 3.0),
                        child: Icon(
                          Icons.keyboard_arrow_down_outlined,
                          color: AppColor.primary,
                          size: 16,
                        ),
                      ),
                    ],
                  ),
                ),
                title: SizedBox(
                  height: 40,
                  child: KeywordBox(
                    minListHeight: 40.0,
                    maxListHeight: 160,
                    hintText: L10n.of(context)!.findSomeGoodStuff,
                    onSubmitted: (value) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) {
                            SearchQuery query = SearchQuery(
                              sortingOptions: Map.fromIterable(
                                SortingOption.values,
                                value: (e) => SortingOrder.none,
                              ),
                            );
                            query = query.copyWith(
                              keyword: Optional(value),
                              status: Optional(OrderStatus.dealerApply),
                            );
                            return SearchResultScreen(
                              query: query,
                              onFilter: () {
                                Navigator.of(context).pushAndRemoveUntil(
                                  MaterialPageRoute(
                                    builder: (context) => DealAppLayout(
                                      index: 1,
                                      lastIndex: 0,
                                      keyword: value,
                                    ),
                                  ),
                                  (route) => false,
                                );
                              },
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
                actions: [
                  _currentIndex == 4
                      ? IconButton(
                          icon: Icon(
                            Icons.settings,
                            color: AppColor.primary,
                          ),
                          onPressed: () => Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => const SettingScreen(),
                            ),
                          ),
                        )
                      : PopupMenu(
                          iconColor: AppColor.primary,
                          items: popupMenuItems,
                        ),
                ],
              ),
        floatingActionButton: keyboardIsOpened
            ? Container()
            : SizedBox(
                height: 60,
                width: 60,
                child: FittedBox(
                  child: FloatingActionButton(
                    heroTag: null,
                    onPressed: () async {
                      print(_user.token);
                      if (!_user.isLoggedIn) {
                        AppToast.info(L10n.of(context)!.notLoggedIn);
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (context) => const AuthenticationScreen(),
                          ),
                        );
                      } else {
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
                      }
                    },
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    child: Global.logoImagePath != null
                        ? Image.network(
                            Global.logoImagePath!,
                            width: 50,
                            height: 50,
                          )
                        : Image.asset(
                            'assets/images/icon_100.png',
                            width: 50,
                            height: 50,
                          ),
                  ),
                ),
              ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        body: widget.pages[_currentIndex],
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
                icon: Stack(
                  children: [
                    Transform.translate(
                      offset: const Offset(0, 18),
                      child: Text(
                        L10n.of(context)!.post,
                        style: TextStyle(
                          color: AppColor.secondary,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                label: '',
              ),
              BottomNavigationBarItem(
                icon: Image.asset(
                  'assets/images/btn/near_inactive.png',
                  height: 18,
                ),
                activeIcon: Image.asset(
                  'assets/images/btn/near.png',
                  height: 18,
                ),
                label: L10n.of(context)!.nearby,
              ),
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

  void _onItemClick(int index) async {
    if (!_getIt<User>().isLoggedIn && widget.pages[index] is UserProfileScreen) {
      Navigator.pushNamed(context, '/login');
    } else {
      switch (index) {
        case 1:
          setState(() {
            Global.lastIndex = _currentIndex;
          });
          if (!context.mounted) return;
          // To pass in the last index for the search page
          Navigator.of(context).pushAndRemoveUntil(
            PageRouteBuilder(
              pageBuilder: (context, animation1, animation2) => DealAppLayout(
                index: 1,
                lastIndex: Global.lastIndex,
              ),
              transitionDuration: Duration.zero,
              reverseTransitionDuration: Duration.zero,
            ),
            (route) => false,
          );
          break;
        case 2:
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
          });
          return;
        case 3:
          final enable = await Geolocator.isLocationServiceEnabled();
          if (!enable) {
            if (!context.mounted) return;
            AppToast.info(L10n.of(context)!.locationDisabled);
            return;
          }
      }
      setState(() {
        _currentIndex = index;
      });
    }
  }
}
