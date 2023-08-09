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
import '../../widgets/sorting_option_button.dart';
import '../../widgets/toggle_formfield.dart';

import 'search_result_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _keywordContoller = TextEditingController();
  final List<PresetAddress> _addressFilter = [];
  final Map<String, SortingOrder> _sortingOptions = {
    'distance': SortingOrder.none,
    'price': SortingOrder.none,
    'time': SortingOrder.none,
  };

  List<CategoryOption>? _categories;
  MapAddress? _mapAddreddFilter;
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: SortingOptionButton(
                    text: '距離',
                    onChanged: (val) => _sortingOptions['distance'] = val,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: SortingOptionButton(
                    text: '價格',
                    onChanged: (val) => _sortingOptions['price'] = val,
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: SortingOptionButton(
                    text: '最新',
                    onChanged: (val) => _sortingOptions['time'] = val,
                  ),
                ),
              ),
            ],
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

                Api().get(
                  path: '/api/order',
                  queries: {
                    'current_position[latitude]': position?.latitude.toString(),
                    'current_position[longitude]':
                        position?.longitude.toString(),
                    'price_range[from]': _priceFilter.start.toString(),
                    'price_range[to]': _priceFilter.end.toString(),
                  },
                ).then((res) async {
                  List<Order> orders = [
                    for (var order in res.data!['deals']) Order.fromJson(order)
                  ];

                  context.loaderOverlay.hide();
                  Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) {
                      return SearchResultScreen(orders: orders);
                    },
                  ));
                }).onError((error, stackTrace) {
                  print(error);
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
