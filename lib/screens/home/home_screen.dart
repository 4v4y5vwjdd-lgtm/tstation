import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:logger/logger.dart';
import 'package:provider/provider.dart';

import '../../config/definition.dart';
import '../../enums/network_status.dart';
import '../../enums/order_status.dart';
import '../../enums/sorting_order.dart';
import '../../l10n/l10n.dart';
import '../../models/optional.dart';
import '../../models/search_query.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/network.dart';
import '../../widgets/navigation.dart';
import '../../widgets/network_aware.dart';
import '../../widgets/tag/tag_selection_screen.dart';
import '../search/enums/sorting_option.dart';
import '../search/search_result_screen.dart';

import 'search_area_screen.dart';
import 'widgets/deal_grid_view.dart';
import 'widgets/mystery_deal_page_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin{

  late final TabController _tabController = TabController(length: 2, vsync: this);

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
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
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const DealAppLayout(
                        index: 1,
                        lastIndex: 0,
                      ),
                    ),
                    (route) => false,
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
                    const SizedBox(
                      width: 3,
                    ),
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
                                query: query,
                                onFilter: (type) {
                                  Navigator.of(context).pushAndRemoveUntil(
                                    MaterialPageRoute(
                                      builder: (context) => DealAppLayout(
                                        index: 1,
                                        lastIndex: 0,
                                        tags: selectedOptions,
                                        type: type,
                                      ),
                                    ),
                                    (route) => false,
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
                    const SizedBox(
                      width: 3,
                    ),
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
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const SearchAreaScreen(),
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
                      'assets/images/btn/area.png',
                      height: 15,
                    ),
                    const SizedBox(
                      width: 3,
                    ),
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

        /// Deals display
        // 包含了tab
        Expanded(
                  child: ScrollConfiguration(
                      behavior: DisableScrollGlow(),
                      child: Column(
                        children: [
                          Container(
                            width: MediaQuery.of(context).size.width,
                            height: 40,
                            alignment: Alignment.center,
                            color: Colors.grey.shade100,
                            child: Theme(
                              data: ThemeData(
                                textTheme: GoogleFonts.getTextTheme(
                                        Global.settings['google_font_family'])
                                    .merge(
                                  const TextTheme(
                                    bodySmall: TextStyle(letterSpacing: -0.3),
                                    bodyMedium: TextStyle(letterSpacing: -0.3),
                                    bodyLarge: TextStyle(letterSpacing: -0.3),
                                  ),
                                ),
                              ),
                              child: TabBar(
                                tabAlignment: TabAlignment.fill,
                                indicatorSize: TabBarIndicatorSize.tab,
                                labelPadding: EdgeInsets.zero,
                                controller: _tabController,
                                indicatorColor: AppColor.secondary,
                                labelColor: AppColor.secondary,
                                unselectedLabelColor: AppColor.paragraph,
                                tabs: [
                                  //  tab文本
                                  Tab(
                                    child: Text(
                                      L10n.of(context)!.buyService,
                                      style: TextStyle(
                                        fontSize: 12,

                                      ),
                                      softWrap: false,
                                      overflow: TextOverflow.fade,
                                    ),
                                  ),
                                  Tab(
                                    child: Text(
                                      L10n.of(context)!.apply,
                                      style: TextStyle(
                                        fontSize: 12,
                                      ),
                                      softWrap: false,
                                      overflow: TextOverflow.fade,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Expanded(
                            child: StreamProvider<NetworkStatus>(
                              create: (context) =>
                                  NetworkStatusService.instance.networkStream,
                              initialData: NetworkStatus.online,
                              child: NetworkAware(
                                /*action: () {
                                  // Call initState again -> refresh the page to fetch the data again when connected
                                  Navigator.of(context).pushAndRemoveUntil(
                                    MaterialPageRoute(
                                      builder: (context) =>
                                          const DealAppLayout(index: 0),
                                    ),
                                    (route) => false,
                                  );
                                },*/
                                onlineChild: TabBarView(
                                    controller: _tabController,
                                    physics: const BouncingScrollPhysics(),
                                    children: const [
                                      // 玩盲盒页面
                                      MysteryDealPageView(),
                                      DealGridView(),

                                    ]),
                                offlineChild: Container(),
                              ),
                            ),
                          )
                        ],
                      )),
                ),
        // 不包含tab
        /*Expanded(
          child: ScrollConfiguration(
              behavior: DisableScrollGlow(),
              child: StreamProvider<NetworkStatus>(
                create: (context) =>
                NetworkStatusService.instance.networkStream,
                initialData: NetworkStatus.online,
                child: NetworkAware(
                  action: () {
                    // Call initState again -> refresh the page to fetch the data again when connected
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) =>
                        const DealAppLayout(index: 0),
                      ),
                          (route) => false,
                    );
                  },
                  onlineChild: TabBarView(
                      controller: _tabController,
                      physics: const BouncingScrollPhysics(),
                      children: const [
                        // 接任务页面
                        DealGridView(),
                        // 玩盲盒页面
                        MysteryDealPageView(),


                      ]),
                  offlineChild: Container(),
                ),
              )),
        ),*/
      ],
    );
  }
}
