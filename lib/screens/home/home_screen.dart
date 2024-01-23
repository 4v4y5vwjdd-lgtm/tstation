import 'package:flutter/material.dart';

import 'package:provider/provider.dart';

import '../../enums/network_status.dart';
import '../../enums/order_status.dart';
import '../../enums/sorting_order.dart';
import '../../l10n/l10n.dart';
import '../../models/optional.dart';
import '../../models/search_query.dart';
import '../../styles/color.dart';
import '../../utils/network.dart';
import '../../widgets/category/category_selection_screen.dart';
import '../../widgets/navigation.dart';
import '../../widgets/network_aware.dart';

import '../search/enums/sorting_option.dart';
import '../search/search_result_screen.dart';
import 'search_area_screen.dart';
import 'widgets/deal_grid_view.dart';
import 'widgets/deal_list_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool listView = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        SizedBox(
          height: 90,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              Container(
                height: 50,
                color: AppColor.primary.withOpacity(0.8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton(
                      onPressed: () {
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) => DealAppLayout(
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
                            builder: (context) => CategorySelectionScreen(
                              max: 5,
                              title: L10n.of(context)!.searchCategory,
                              onSubmitted: (selectedOptions) {
                                SearchQuery query = SearchQuery(
                                  sortingOptions: Map.fromIterable(
                                    SortingOption.values,
                                    value: (e) => SortingOrder.none,
                                  ),
                                );
                                query = query.copyWith(
                                  categories: Optional(selectedOptions),
                                  searchCategory: Optional(true),
                                  status: Optional(OrderStatus.dealerApply),
                                );
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => SearchResultScreen(query: query),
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
              Container(
                color: Colors.grey.shade100,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(0, 8, 12, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () {
                          setState(() {
                            listView = !listView;
                          });
                        },
                        style: TextButton.styleFrom(
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          minimumSize: const Size(0, 0),
                          padding: EdgeInsets.zero,
                          splashFactory: NoSplash.splashFactory,
                        ),
                        child: Icon(
                          listView ? Icons.grid_view_outlined : Icons.format_list_bulleted,
                          color: AppColor.paragraph.withOpacity(0.8),
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: StreamProvider<NetworkStatus>(
            create: (context) => NetworkStatusService.instance.networkStream,
            initialData: NetworkStatus.online,
            child: NetworkAware(
              action: () {
                // Call initState again -> refresh the page to fetch the data again when connected
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(
                    builder: (context) => DealAppLayout(index: 0),
                  ),
                  (route) => false,
                );
              },
              onlineChild: listView ? const DealListView() : const DealGridView(),
              offlineChild: Container(),
            ),
          ),
        )
      ],
    );
  }
}
