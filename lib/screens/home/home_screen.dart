import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';

import '../../config/definition.dart';
import '../../enums/network_status.dart';
import '../../models/translation.dart';
import '../../enums/order_status.dart';
import '../../enums/sorting_order.dart';
import '../../l10n/l10n.dart';
import '../../models/address.dart';
import '../../models/optional.dart';
import '../../models/search_query.dart';
import '../../models/user.dart';
import '../../widgets/preset_address/preset_address_selection_screen.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/network.dart';
import '../../widgets/navigation.dart';
import '../../widgets/network_aware.dart';
import '../../widgets/tag/tag_selection_screen.dart';
import '../search/enums/sorting_option.dart';
import '../search/search_result_screen.dart';
import '../search/enums/search_type.dart';

import 'widgets/deal_grid_view.dart';
import 'widgets/home_announcement_bar.dart';
import 'widgets/home_feature_zone_carousel.dart';
import 'widgets/home_special_zone_bar.dart';
import 'widgets/mystery_deal_page_view.dart';
import '../../widgets/refresh/home_nested_water_drop_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  /// 預設顯示「賣自己時間」分頁（index 1）；index 0 為「買別人時間」。
  late final TabController _tabController =
  TabController(length: 2, vsync: this, initialIndex: 1);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  static const double _marketTabBarHeight = kHomeNestedPullRefreshPaintOffset;

  /// [app_settings] 鍵 `home_special_zone_bar_visible`：1/true=顯示首頁專區橫條，0/false=隱藏；未下發時預設顯示。
  PresetAddress? _presetFromAppLocation() {
    final map = AppLocalization.locationMap;
    if (map == null) return null;
    try {
      return PresetAddress.fromJson(Map<String, dynamic>.from(map));
    } catch (_) {
      return null;
    }
  }

  void _openHomeAreaPicker(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PresetAddressSelectionScreen(
          max: 1,
          countryCode: AppLocalization.currentCountryCode!,
          submitType: SubmitType.homeAreaSearch,
          initialValue: _presetFromAppLocation(),
          onSubmit: (option, {radiusMeters = 0.0}) {
            Navigator.of(context).pop();
            if (!context.mounted) return;
            Map<String, dynamic>? addressJson;
            if (option != null) {
              addressJson = option.toJson()
                ..removeWhere((k, v) => v == null);
            }
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => SearchResultScreen(
                  type: SearchType.all,
                  query: SearchQuery(
                    sortingOptions: Map.fromIterable(
                      SortingOption.values,
                      value: (_) => SortingOrder.none,
                    ),
                    status: OrderStatus.dealerApply,
                    address: addressJson,
                    radius: radiusMeters,
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  bool get _showHomeSpecialZoneBar {
    final raw = Global.settings['home_special_zone_bar_visible'];
    if (raw == null) return false;
    final s = raw.toString().trim().toLowerCase();
    if (s == '0' || s == 'false') {
      return false;
    }
    if (s == '1' || s == 'true') {
      return true;
    }
    return false;
  }

  Widget _buildMarketTabBarLine(BuildContext context) {
    final ThemeData parent = Theme.of(context);
    return Theme(
      data: parent.copyWith(
        textTheme: GoogleFonts.getTextTheme(
          Global.settings['google_font_family'],
          parent.textTheme,
        ).merge(
          const TextTheme(
            bodySmall: TextStyle(letterSpacing: -0.3),
            bodyMedium: TextStyle(letterSpacing: -0.3),
            bodyLarge: TextStyle(letterSpacing: -0.3),
          ),
        ),
        splashFactory: NoSplash.splashFactory,
        splashColor: Colors.transparent,
        highlightColor: Colors.transparent,
        hoverColor: Colors.transparent,
      ),
      child: TabBar(
        dividerColor: AppColor.paragraph.withOpacity(0.2),
        tabAlignment: TabAlignment.fill,
        indicatorSize: TabBarIndicatorSize.tab,
        labelPadding: EdgeInsets.zero,
        controller: _tabController,
        indicatorColor: AppColor.secondary,
        labelColor: AppColor.secondary,
        unselectedLabelColor: Colors.black,
        labelStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w400,
        ),
        tabs: [
          Tab(
            child: Text(
              L10n.of(context)!.marketTabBuyTime,
              softWrap: false,
              overflow: TextOverflow.fade,
            ),
          ),
          Tab(
            child: Text(
              L10n.of(context)!.marketTabAcceptTime,
              softWrap: false,
              overflow: TextOverflow.fade,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        /// Top search bar
        Container(
          height: 50,
          color: AppColor.primary.withOpacity(0.8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              ElevatedButton(
                onPressed: () async {
                  GetIt.instance.get<Logger>().i(GetIt.instance.get<User>().token);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => SearchResultScreen(
                        type: SearchType.all,
                        query: SearchQuery(
                          sortingOptions: Map.fromIterable(
                            SortingOption.values,
                            value: (_) => SortingOrder.none,
                          ),
                          status: OrderStatus.dealerApply,
                        ),
                        initialFiltersExpanded: true,
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  minimumSize: Size(MediaQuery.of(context).size.width * 0.3, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/btn/search.png',
                      height: 15,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      L10n.of(context)!.search,
                      style: TextStyle(
                        color: AppColor.primary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => TagSelectionScreen(
                        canCreate: false,
                        capacity: int.tryParse(Global.settings['tag_capacity']) ?? 10,
                        onSubmitted: (selectedOptions) {
                          SearchQuery query = SearchQuery(
                            sortingOptions: Map.fromIterable(
                              SortingOption.values,
                              value: (e) => SortingOrder.none,
                            ),
                          );
                          query = query.copyWith(
                            tags: Optional(selectedOptions),
                            status: Optional(OrderStatus.dealerApply),
                          );
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => SearchResultScreen(
                                type: SearchType.all,
                                query: query,
                                onFilter: (type) {
                                  replaceWithHomeAndOpenSearch(
                                    context,
                                    tags: selectedOptions,
                                    type: type,
                                  );
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  minimumSize: Size(MediaQuery.of(context).size.width * 0.3, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/btn/cat.png',
                      height: 15,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      L10n.of(context)!.category,
                      style: TextStyle(
                        color: AppColor.primary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              ElevatedButton(
                onPressed: () => _openHomeAreaPicker(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  minimumSize: Size(MediaQuery.of(context).size.width * 0.3, 30),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Image.asset(
                      'assets/images/btn/area.png',
                      height: 15,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      L10n.of(context)!.area,
                      style: TextStyle(
                        color: AppColor.primary,
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        HomeAnnouncementBar(
          translation: Global.settings['home_announcement'] as Translation?,
        ),
        Expanded(
          child: ScrollConfiguration(
            behavior: DisableScrollGlow(),
            child: StreamProvider<NetworkStatus>(
              create: (context) => NetworkStatusService.instance.networkStream,
              initialData: NetworkStatus.online,
              child: NetworkAware(
                onlineChild: NestedScrollView(
                  headerSliverBuilder: (BuildContext context, bool innerBoxIsScrolled) {
                    return <Widget>[
                      const SliverToBoxAdapter(
                        child: HomeFeatureZoneCarousel(),
                      ),
                      if (_showHomeSpecialZoneBar)
                        const SliverToBoxAdapter(
                          child: Material(
                            color: Colors.white,
                            elevation: 1,
                            shadowColor: Colors.black26,
                            child: HomeSpecialZoneBar(),
                          ),
                        ),
                      SliverOverlapAbsorber(
                        handle: NestedScrollView.sliverOverlapAbsorberHandleFor(context),
                        sliver: SliverPersistentHeader(
                          pinned: true,
                          delegate: _PinnedMarketTabBarDelegate(
                            height: _marketTabBarHeight,
                            tabBarBuilder: _buildMarketTabBarLine,
                          ),
                        ),
                      ),
                    ];
                  },
                  body: TabBarView(
                    controller: _tabController,
                    physics: const BouncingScrollPhysics(),
                    children: [
                      MysteryDealPageView(
                        useHomeNestedScroll: true,
                        homeMarketTabController: _tabController,
                        homeMarketTabIndex: 0,
                      ),
                      DealGridView(
                        useHomeNestedScroll: true,
                        homeMarketTabController: _tabController,
                        homeMarketTabIndex: 1,
                      ),
                    ],
                  ),
                ),
                offlineChild: Container(),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _PinnedMarketTabBarDelegate extends SliverPersistentHeaderDelegate {
  _PinnedMarketTabBarDelegate({
    required this.height,
    required this.tabBarBuilder,
  });

  final double height;
  final Widget Function(BuildContext) tabBarBuilder;

  @override
  double get minExtent => height;

  @override
  double get maxExtent => height;

  @override
  Widget build(
      BuildContext context,
      double shrinkOffset,
      bool overlapsContent,
      ) {
    return Material(
      color: Colors.white,
      elevation: overlapsContent ? 2 : 1,
      shadowColor: Colors.black26,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: tabBarBuilder(context),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant _PinnedMarketTabBarDelegate oldDelegate) {
    return height != oldDelegate.height;
  }
}
