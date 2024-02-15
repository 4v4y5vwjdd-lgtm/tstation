import 'package:flutter/material.dart';

import '../../../widgets/category/components/category_form_field.dart';
import '../../enums/category_type.dart';
import '../../enums/order_status.dart';
import '../../enums/sorting_order.dart';
import '../../l10n/l10n.dart';
import '../../models/address.dart';
import '../../models/category.dart';
import '../../models/optional.dart';
import '../../models/search_query.dart';
import '../../screens/search/widgets/titled_range_slider.dart';
import '../../styles/color.dart';
import '../../widgets/category/components/category_option.dart';
import '../../widgets/keyword_box.dart';
import '../../widgets/place_search_box.dart';
import '../../widgets/toggle_formfield.dart';
import '../order/widgets/titled_form_field.dart';

import 'enums/sorting_option.dart';
import 'search_result_screen.dart';
import 'widgets/sorting_button_group.dart';

class SearchScreen extends StatefulWidget {
  // Initial values
  final List<Category>? categories;
  final Address? address;
  final double? radius;
  final dynamic keyword;
  const SearchScreen({
    super.key,
    this.categories,
    this.address,
    this.radius,
    this.keyword,
  });

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _keywordContoller = TextEditingController();
  final List<CategoryOption> _categories = [];
  int? _index;
  bool searchCategory = false;

  late SearchQuery _query;

  void _updateSortingOption(SortingOption option, SortingOrder ordering) {
    for (SortingOption key in _query.sortingOptions!.keys) {
      _query.sortingOptions![key] = option == key ? ordering : SortingOrder.none;
    }
  }

  @override
  void initState() {
    _query = SearchQuery(
      radius: 0,
      sortingOptions: Map.fromIterable(SortingOption.values, value: (e) => SortingOrder.none),
    );
    super.initState();
  }

  @override
  void dispose() {
    _keywordContoller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            L10n.of(context)!.sorting,
            style: const TextStyle(
              fontSize: 15,
            ),
          ),
          const SizedBox(
            height: 5,
          ),
          SortingToggleButton(
            values: _query.sortingOptions!,
            onChanged: (option, ordering) {
              setState(() {
                _updateSortingOption(option, ordering);
              });
            },
          ),
          const Divider(
            thickness: 1.1,
            height: 28,
          ),
          TitledTextFormField.nopad(
            title: Text(
              L10n.of(context)!.keyword,
              style: const TextStyle(
                fontSize: 15,
              ),
            ),
            field: SizedBox(
              height: 40.0,
              width: MediaQuery.of(context).size.width,
              child: KeywordBox(
                canClear: true,
                initialValue: widget.keyword,
                minListHeight: 40.0,
                maxListHeight: 160,
                focusNode: FocusNode(),
                textEditingController: _keywordContoller,
                onSelected: (category) {
                  _categories.add(
                    category.type == CategoryType.mainCategory
                        ? CategoryOption.fromCategory(category as MainCategory)
                        : CategoryOption.fromSubcategory(category as SubCategory),
                  );
                  _index = _categories.length - 1;
                },
                onChanged: (value) {
                  if (_index != null && _categories.contains(_categories[_index!])) {
                    _categories.removeAt(_index!);
                  }
                },
                onCleared: () {
                  if (_index != null && _categories.contains(_categories[_index!])) {
                    _categories.removeAt(_index!);
                  }
                },
              ),
            ),
          ),
          const Divider(
            thickness: 1.1,
            height: 28,
          ),
          TitledTextFormField.nopad(
            title: Text(
              L10n.of(context)!.category,
              style: const TextStyle(
                fontSize: 15,
              ),
            ),
            field: CategoryFormField(
              capacity: 5,
              boxHeight: 38,
              initialValues: widget.categories,
              onChanged: (categories) {
                _categories.addAll(categories);
                searchCategory = true;
              },
              onDeleted: (category) {
                _categories.removeWhere((e) => e == category);
                if (_categories.isEmpty) {
                  setState(() {
                    searchCategory = false;
                  });
                }
              },
            ),
          ),
          const Divider(
            thickness: 1.1,
            height: 28,
          ),
          TitledRangeSlider(
            const RangeValues(0.0, 1000.0),
            title: '${L10n.of(context)!.taskFee} ',
            upperCap: 1000.0,
            onChanged: (range) => _query = _query.copyWith(priceRange: Optional(range)),
          ),
          const Divider(
            thickness: 1.1,
            height: 28,
          ),
          TitledTextFormField.nopad(
            title: Text(
              L10n.of(context)!.area,
              style: const TextStyle(
                fontSize: 15,
              ),
            ),
            field: SizedBox(
              height: 40.0,
              width: MediaQuery.of(context).size.width,
              child: PlaceSearchBox(
                minListHeight: 40.0,
                maxListHeight: 160,
                initialValue: widget.address,
                type: PresetAddress,
                onSelected: (address) {
                  _query = _query.copyWith(
                    address: Optional(
                      (address as PresetAddress).toJson()..removeWhere((k, v) => v == null),
                    ),
                  );
                },
                onCleared: () {
                  _query = _query.copyWith(address: Optional(null));
                },
              ),
            ),
          ),
          const Divider(
            thickness: 1.1,
            height: 28,
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ToggleFormField(
                title: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: L10n.of(context)!.specifyRange,
                        style: const TextStyle(
                          fontSize: 15,
                        ),
                      ),
                      TextSpan(
                        text: '\n${L10n.of(context)!.mapRangeSearch}',
                        style: TextStyle(
                          color: AppColor.hint,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                initialValue: _query.radius! > 0 || (widget.radius ?? 0) > 0,
                onChanged: (value) {
                  _query = _query.copyWith(radius: Optional(value! ? 800.0 : 0.0));
                },
              ),
            ],
          ),
          const SizedBox(
            height: 20,
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width,
            child: FloatingActionButton.extended(
              heroTag: null,
              elevation: 0,
              highlightElevation: 0,
              backgroundColor: AppColor.primary.withOpacity(0.7),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
              onPressed: () async {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) {
                      _query = _query.copyWith(
                        categories: Optional(_categories.toSet().toList()),
                        keyword: Optional(_keywordContoller.text),
                        status: Optional(OrderStatus.dealerApply),
                        searchCategory: Optional(searchCategory),
                      );

                      return SearchResultScreen(
                        query: _query,
                        onQueryChanged: (option, ordering) {
                          setState(() {
                            _updateSortingOption(option, ordering);
                          });
                        },
                      );
                    },
                  ),
                );
              },
              label: Text(
                L10n.of(context)!.search,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
