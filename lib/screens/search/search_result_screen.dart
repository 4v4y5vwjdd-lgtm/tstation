import 'package:deal/screens/home/widgets/deal_item.dart';
import 'package:deal/screens/order/view_order_screen.dart';
import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import 'package:deal/enums/sorting_order.dart';
import 'package:deal/services/location.dart';

import '../../config/definition.dart';
import '../../models/optional.dart';
import '../../models/order.dart';
import '../../models/search_query.dart';
import '../../services/api.dart';
import '../../utils/toast.dart' as toast;

import 'enums/sporting_option.dart';
import 'widgets/sorting_button_group.dart';

class SearchResultScreen extends StatefulWidget {
  const SearchResultScreen({
    super.key,
    required this.query,
    this.onQueryChanged,
  });

  final SearchQuery query;
  final void Function(SortingOption option, SortingOrder ordering)? onQueryChanged;

  @override
  State<SearchResultScreen> createState() => _SearchResultScreenState();
}

class _SearchResultScreenState extends State<SearchResultScreen> {
  List<Order> _orders = [];
  late SearchQuery _query;

  int _filterCount() {
    var count = 0;
    if (_query.keyword != null && _query.keyword!.isNotEmpty) count += 1;
    if (_query.placeId != null && _query.placeId!.isNotEmpty) count += 1;
    if (_query.radius != null && _query.radius! > 0) count += 1;
    if (_query.priceRange != null) count += 1;
    if (_query.categories != null && _query.categories!.isNotEmpty) count += 1;
    return count;
  }

  Future<List<Order>> _search(SearchQuery query) async {
    context.loaderOverlay.show();
    List<Order> orders = [];

    try {
      if (query.sortingOptions![SortingOption.distance] != SortingOrder.none) {
        query = query.copyWith(position: Optional(await getCurrentPosition()));
      }

      var res = await Api().get(path: '/api/order', queries: query.toQuery());

      orders = [for (var order in res.data!['deals']) Order.fromJson(order, null)];
    } catch (e, s) {
      GetIt.instance.get<Logger>().e('Failed to search.', error: e, stackTrace: s);
      toast.warn('未能搜尋');
    } finally {
      context.loaderOverlay.hide();
    }
    return orders;
  }

  @override
  void initState() {
    _query = widget.query;
    _search(_query).then((orders) => setState(() => _orders = orders));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_outlined, color: Colors.white),
          onPressed: Navigator.of(context).pop,
        ),
        title: const Text(
          '任務搜尋結果',
          style: TextStyle(fontSize: 18.0, color: Colors.white),
        ),
      ),
      body: _orders.isEmpty
          ? const Center(
              child: Text('沒有符合條件的任務'),
            )
          : Column(
              children: [
                const SizedBox(
                  height: 10,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const SizedBox(
                      width: 3,
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.2,
                      child: OutlinedButton(
                        style: const ButtonStyle(
                          side: MaterialStatePropertyAll(
                            BorderSide(
                              color: AppColor.primary,
                              width: 1.0,
                              style: BorderStyle.solid,
                            ),
                          ),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        child: Text('篩選 ${_filterCount()}'),
                      ),
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.65,
                      child: SortingToggleButton(
                        values: _query.sortingOptions!,
                        onChanged: (option, ordering) {
                          widget.onQueryChanged?.call(option, ordering);

                          setState(() {
                            for (SortingOption key in _query.sortingOptions!.keys) {
                              _query.sortingOptions![key] = option == key ? ordering : SortingOrder.none;
                            }
                          });

                          _search(_query).then((orders) {
                            setState(() => _orders = orders);
                          });
                        },
                      ),
                    ),
                    const SizedBox(
                      width: 3,
                    ),
                  ],
                ),
                const Divider(
                  thickness: 1.1,
                ),
                Expanded(
                  child: Scrollbar(
                    interactive: true,
                    child: ListView.builder(
                      itemCount: _orders.length,
                      itemBuilder: (context, index) {
                        // return Column(
                        //   crossAxisAlignment: CrossAxisAlignment.start,
                        //   children: [
                        //     SearchResultTile(order: _orders[index]),
                        //     const Divider(height: 4.0),
                        //   ],
                        // );
                        return DealItem(
                          order: _orders[index],
                          isLast: index == _orders.length - 1,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => ViewOrderScreen(
                                  order: _orders[index],
                                  floatingButtonLabel: '提出申請',
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
