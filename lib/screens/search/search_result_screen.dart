import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../config/definition.dart';
import '../../enums/sorting_order.dart';
import '../../models/optional.dart';
import '../../models/order.dart';
import '../../models/paginated_data.dart';
import '../../models/search_query.dart';
import '../../services/location.dart';
import '../../utils/toast.dart' as toast;
import '../home/widgets/deal_item.dart';
import '../order/view_order_screen.dart';

import 'enums/sporting_option.dart';
import 'widgets/sorting_button_group.dart';

class SearchResultScreen extends StatefulWidget {
  const SearchResultScreen({
    super.key,
    required this.query,
    this.onQueryChanged,
  });

  final SearchQuery query;
  final void Function(SortingOption option, SortingOrder ordering)?
      onQueryChanged;

  @override
  State<SearchResultScreen> createState() => _SearchResultScreenState();
}

class _SearchResultScreenState extends State<SearchResultScreen> {
  final _scrollController = ScrollController();

  int _page = 1;
  List<Order> _orders = [];
  PaginatedData<List<Order>>? _response;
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

  Future<PaginatedData<List<Order>>?> _search({int? page}) async {
    context.loaderOverlay.show();
    PaginatedData<List<Order>>? response;

    try {
      if (_query.sortingOptions![SortingOption.distance] != SortingOrder.none) {
        _query =
            _query.copyWith(position: Optional(await getCurrentPosition()));
      }

      response = await Order.search(
          query: _query.toQuery()
            ..addAll({'limit': '5', 'page': (page ?? _page).toString()}));
    } catch (e, s) {
      GetIt.instance
          .get<Logger>()
          .e('Failed to search.', error: e, stackTrace: s);
      toast.warn('未能搜尋');
    } finally {
      if (mounted) context.loaderOverlay.hide();
    }

    return response;
  }

  Future<PaginatedData<List<Order>>?> _searchNextPage() {
    _page++;
    return _search();
  }

  Future<PaginatedData<List<Order>>?> _searchFirstPage() {
    _page = 1;
    return _search();
  }

  @override
  void initState() {
    _query = widget.query;
    _searchFirstPage().then((response) => setState(() {
          _response = response;

          if (_response != null) _orders = response!.data;
        }));

    _scrollController.addListener(() {
      if (_response == null ||
          (_response != null && !_response!.hasNextPage())) {
        return;
      }

      if (_scrollController.position.maxScrollExtent ==
          _scrollController.offset) {
        _searchNextPage().then((response) {
          if (!mounted) return;
          setState(() {
            _response = response;

            if (_response != null) _orders.addAll(_response!.data);
          });
        });
      }
    });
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
                          for (SortingOption key
                              in _query.sortingOptions!.keys) {
                            _query.sortingOptions![key] =
                                option == key ? ordering : SortingOrder.none;
                          }

                          _searchFirstPage().then((response) {
                            _response = response;

                            if (!mounted) return;
                            if (_response == null) return;
                            setState(() {
                              _scrollController.jumpTo(
                                  _scrollController.position.minScrollExtent);
                              _orders = _response!.data;
                            });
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
                    controller: _scrollController,
                    interactive: true,
                    child: ListView.builder(
                      controller: _scrollController,
                      itemCount: _orders.length,
                      itemBuilder: (context, index) {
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
