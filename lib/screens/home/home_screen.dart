import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import 'package:provider/provider.dart';

import '../../enums/category_type.dart';
import '../../enums/network_status.dart';
import '../../enums/order_status.dart';
import '../../enums/sorting_order.dart';
import '../../l10n/l10n.dart';
import '../../models/category.dart';
import '../../models/optional.dart';
import '../../models/search_query.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/network.dart';
import '../../widgets/category/category_selection_screen.dart';
import '../../widgets/navigation.dart';
import '../../widgets/network_aware.dart';

import '../search/enums/sorting_option.dart';
import '../search/search_result_screen.dart';
import 'search_area_screen.dart';
import 'widgets/deal_grid_view.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    return Column(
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
                  GetIt.instance.get<Logger>().i(GetIt.instance.get<User>().token);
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
                              builder: (context) => SearchResultScreen(
                                query: query,
                                onFilter: () {
                                  Navigator.of(context).pushAndRemoveUntil(
                                    MaterialPageRoute(
                                      builder: (context) => DealAppLayout(
                                        index: 1,
                                        lastIndex: 0,
                                        categories: selectedOptions
                                            .map((e) => e.type == CategoryType.mainCategory
                                                ? MainCategory(id: e.id, name: e.name)
                                                : SubCategory(id: e.id, name: e.name))
                                            .toList(),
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
        Expanded(
          child: ScrollConfiguration(
            behavior: DisableScrollGlow(),
            child: SingleChildScrollView(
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
                  onlineChild: SizedBox(
                    height: MediaQuery.of(context).size.height * 0.9 - 110,
                    child: const DealGridView(),
                  ),
                  offlineChild: Container(),
                ),
              ),
            ),
          ),
        )
      ],
    );
  }
}
