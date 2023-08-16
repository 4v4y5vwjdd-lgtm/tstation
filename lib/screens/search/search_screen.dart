import 'package:flutter/material.dart';

import 'package:loader_overlay/loader_overlay.dart';

import 'package:deal/enums/sorting_order.dart';
import 'package:deal/screens/order/widgets/titled_form_field.dart';
import 'package:deal/services/location.dart';

import '../../../models/map_address.dart';
import '../../../widgets/category/components/category_form_field.dart';
import '../../config/definition.dart';
import '../../models/order.dart';
import '../../screens/search/widgets/titled_range_slider.dart';
import '../../services/api.dart';
import '../../styles/input_decorations.dart';
import '../../styles/text.dart';
import '../../utils/toast.dart' as toast;
import '../../widgets/category/components/category_option.dart';
import '../../widgets/place_search_box.dart';
import '../../widgets/preset_address/preset_province_dropdown.dart';
import '../../widgets/toggle_formfield.dart';

import 'search_result_screen.dart';
import 'widgets/sorting_button_group.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _keywordContoller = TextEditingController();
  final List<PresetAddress> _addressFilter = [];
  final Map<String, SortingOrder> _sortingOptions = {};

  List<CategoryOption> _categories = [];
  MapAddress? _mapAddreddFilter;
  bool _isArea = false;
  RangeValues _priceFilter = const RangeValues(0.0, 1000.0);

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
          SortingButtonGroup(
            onChanged: (option, value) {
              _sortingOptions.clear();
              _sortingOptions[option] = value;
            },
            onCleared: () => _sortingOptions.clear(),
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
                onSelected: (address) => _mapAddreddFilter = address,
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
                initialValue: _isArea,
                onChanged: (value) => _isArea = value ?? false,
              ),
            ],
          ),
          const Divider(),
          TitledTextFormField.nopad(
            title: const Text('分類'),
            field: CategoryFormField(
              capacity: 5,
              boxHeight: 38,
              onChanged: (categories) => _categories = categories,
            ),
          ),
          const Divider(),
          TitledRangeSlider(
            const RangeValues(0.0, 1000.0),
            title: '任務費 ',
            upperCap: 1000.0,
            onChanged: (range) => _priceFilter = range,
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
              validator: (String? value) {
                if (value == null || value.trim().length < 5) {
                  return '最少5個字';
                }
                return null;
              },
            ),
          ),
          Container(
            height: 50.0,
            width: double.infinity,
            padding: const EdgeInsets.all(8.0),
            child: ElevatedButton(
              onPressed: () async {
                context.loaderOverlay.show();
                var position = await getCurrentPosition();

                Api()
                    .get(
                  path: '/api/order',
                  queries: {
                    'pos_lat': position?.latitude.toString(),
                    'pos_lng': position?.longitude.toString(),
                    'place_id': _mapAddreddFilter?.placeId,
                    'sort_price': _sortingOptions['price']?.queryText,
                    'sort_distance': _sortingOptions['distance']?.queryText,
                    'sort_time': _sortingOptions['time']?.queryText,
                    'radius': _isArea ? '800' : '0',
                    'prange_from': _priceFilter.start.toString(),
                    'prange_to': _priceFilter.end.toString(),
                    'keywords': _keywordContoller.text
                  }
                    ..addEntries({
                      for (var e in _categories)
                        'categories[]': '${e.type.queryText},${e.id}'
                    }.entries)
                    ..removeWhere(
                        (key, value) => value == null || value.isEmpty),
                )
                    .then((res) async {
                  context.loaderOverlay.hide();
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) {
                      return SearchResultScreen(
                        orders: [
                          for (var order in res.data!['deals'])
                            Order.fromJson(order)
                        ],
                      );
                    },
                  ));
                }).onError((error, stackTrace) {
                  toast.alert(error.toString());
                  context.loaderOverlay.hide();
                });
              },
              child: const WhiteText('搜尋'),
            ),
          ),
        ],
      ),
    );
  }
}
