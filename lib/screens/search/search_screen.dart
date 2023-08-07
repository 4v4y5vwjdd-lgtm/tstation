import 'package:flutter/material.dart';

import 'package:deal/screens/order/models/preset_address_option.dart';
import 'package:deal/screens/search/widgets/titled_range_slider.dart';
import 'package:deal/widgets/sorting_option_button.dart';

import '../../../models/map_address.dart';
import '../../../widgets/category/components/category_form_field.dart';
import '../../config/definition.dart';
import '../../styles/input_decorations.dart';
import '../../utils/toast.dart' as toast;
import '../../widgets/preset_address/preset_province_dropdown.dart';
import '../../widgets/toggle_formfield.dart';
import '../order/widgets/order_map/place_search_box.dart';

import 'widgets/filter_button.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _keywordContoller = TextEditingController();
  List<PresetAddressOption> _addressFilter = [];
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
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(6.0),
                  child: SortingOptionButton(text: '距離'),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(6.0),
                  child: SortingOptionButton(text: '價格'),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: EdgeInsets.all(6.0),
                  child: SortingOptionButton(text: '最新'),
                ),
              ),
            ],
          ),
          const Divider(),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // ExpandedFilterButton(
              //     child: Text('香港', style: TextStyle(color: AppColor.primary))),
            ],
          ),
          SizedBox(
            height: 60.0,
            // width: MediaQuery.of(context).size.width,
            child: PresetProvinceDropdown(
              exitOnMax: false,
              selectionCount: true,
              onChanged: (address) {
                setState(() {
                  _addressFilter = address;
                });
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('區域：'),
                SizedBox(
                  height: 50.0,
                  width: MediaQuery.of(context).size.width - 60.0,
                  child: PlaceSearchBox(
                    minListHeight: 250.0,
                  ),
                )
              ],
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
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: CategoryFormField(
              capacity: 5,
              boxHeight: 38,
              onChanged: (categories) {},
            ),
          ),
          const Divider(),
          TitledRangeSlider(
            _priceFilter,
            title: '任務費 ',
            upperCap: 1000.0,
            onChanged: (range) => _priceFilter = range,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 8.0),
            child: Text('關鍵字'),
          ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextFormField(
              controller: _keywordContoller,
              decoration: const OlDealtInputDecoration(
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
          // Container(
          //   height: 60.0,
          //   alignment: Alignment.center,
          //   child: const ExpandedFilterButton(child: Text('搜尋')),
          // ),
        ],
      ),
    );
  }
}
