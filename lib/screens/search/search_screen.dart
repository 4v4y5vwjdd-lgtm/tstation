import 'package:flutter/material.dart';

import 'package:geolocator/geolocator.dart';
import 'package:loader_overlay/loader_overlay.dart';

import 'package:deal/enums/sorting_order.dart';
import 'package:deal/screens/order/widgets/titled_form_field.dart';
import 'package:deal/services/location.dart';

import '../../../models/map_address.dart';
import '../../../widgets/category/components/category_form_field.dart';
import '../../config/definition.dart';
import '../../models/search_query.dart';
import '../../screens/search/widgets/titled_range_slider.dart';
import '../../styles/input_decorations.dart';
import '../../styles/text.dart';
import '../../widgets/category/components/category_option.dart';
import '../../widgets/place_search_box.dart';
import '../../widgets/preset_address/preset_province_dropdown.dart';
import '../../widgets/toggle_formfield.dart';

import 'enums/sporting_option.dart';
import 'search_result_screen.dart';
import 'widgets/sorting_button_group.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _keywordContoller = TextEditingController();

  late SearchQuery _query;

  void _updateSortingOption(SortingOption option, SortingOrder ordering) {
    for (SortingOption key in _query.sortingOptions!.keys) {
      _query.sortingOptions![key] =
          option == key ? ordering : SortingOrder.none;
    }
  }

  @override
  void initState() {
    _query = SearchQuery(
      radius: 0,
      sortingOptions: Map.fromIterable(SortingOption.values,
          value: (e) => SortingOrder.none),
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
      padding: const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SortingToggleButton(
            values: _query.sortingOptions!,
            onChanged: (option, ordering) {
              setState(() {
                _updateSortingOption(option, ordering);

                // if (_query.sortingOptions![SortingOption.distance] != null &&
                //     _query.sortingOptions![SortingOption.distance] !=
                //         SortingOrder.none) {
                //   context.loaderOverlay.show();
                //   getCurrentPosition().then((position) {
                //     _query = _query.copyWith(position: position);
                //     context.loaderOverlay.hide();
                //   });
                // }
              });
            },
          ),
          const Divider(),
          // SizedBox(
          //   height: 60.0,
          //   // width: MediaQuery.of(context).size.width,
          //   child: PresetProvinceDropdown(
          //     max: 3,
          //     exitOnMax: false,
          //     showCount: true,
          //     forgetOnExit: false,
          //     onChanged: (address) {
          //       setState(() {
          //         _addressFilter = address;
          //       });
          //     },
          //   ),
          // ),
          TitledTextFormField.nopad(
            title: const Text('區域：'),
            field: SizedBox(
              height: 50.0,
              width: MediaQuery.of(context).size.width,
              child: PlaceSearchBox(
                minListHeight: 250.0,
                onSelected: (address) =>
                    _query = _query.copyWith(placeId: address.placeId),
              ),
            ),
          ),
          const Divider(),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ToggleFormField(
                title: const Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(text: '指定範圍'),
                      TextSpan(
                        text: '\n任務地點要在範圍內才可申請',
                        style: TextStyle(color: AppColor.hint, fontSize: 11),
                      ),
                    ],
                  ),
                ),
                initialValue: _query.radius! > 0,
                onChanged: (value) => _query.copyWith(radius: value! ? 800 : 0),
              ),
            ],
          ),
          const Divider(),
          TitledTextFormField.nopad(
            title: const Text('分類'),
            field: CategoryFormField(
              capacity: 5,
              boxHeight: 38,
              onChanged: (categories) =>
                  _query = _query.copyWith(categories: categories),
            ),
          ),
          const Divider(),
          TitledRangeSlider(
            const RangeValues(0.0, 1000.0),
            title: '任務費 ',
            upperCap: 1000.0,
            onChanged: (range) => _query.copyWith(priceRange: range),
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: Text('關鍵字'),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextFormField(
              controller: _keywordContoller,
              decoration: const OlDealInputDecoration(
                isDense: true,
                contentPadding: EdgeInsets.symmetric(
                  vertical: 13.0,
                  horizontal: 10.0,
                ),
              ),
            ),
          ),
          Container(
            height: 50.0,
            width: double.infinity,
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: () async {
                Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) {
                    _query = _query.copyWith(keyword: _keywordContoller.text);
                    return SearchResultScreen(
                      query: _query,
                      onQueryChanged: (option, ordering) {
                        setState(() {
                          _updateSortingOption(option, ordering);
                        });
                      },
                    );
                  },
                ));
              },
              child: const WhiteText('搜尋'),
            ),
          ),
        ],
      ),
    );
  }
}
