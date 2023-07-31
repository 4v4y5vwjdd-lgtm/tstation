import 'package:flutter/material.dart';

import 'package:deal/screens/search/widgets/price_range_slider.dart';
import 'package:deal/screens/search/widgets/sorting_option_button.dart';

import '../../../models/map_address.dart';
import '../../../widgets/category/components/category_form_field.dart';
import '../../config/definition.dart';
import '../../styles/input_decorations.dart';
import '../../utils/toast.dart' as toast;
import '../../widgets/toggle_formfield.dart';

import 'widgets/filter_button.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  PresetAddress? _addressFilter;
  final TextEditingController _keywordContoller = TextEditingController();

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
              ExpandedFilterButton(
                  child: Text('距離', style: TextStyle(color: AppColor.primary))),
              ExpandedFilterButton(
                  child: Text('價格', style: TextStyle(color: AppColor.primary))),
              ExpandedFilterButton(
                  child: Text('最新', style: TextStyle(color: AppColor.primary))),
              ExpandedFilterButton(
                  child: Text('距離', style: TextStyle(color: AppColor.primary))),
            ],
          ),
          const Divider(),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // ExpandedFilterButton(
              //     child: Text('香港', style: TextStyle(color: AppColor.primary))),
              SortingOptionButton(text: '香港'),
            ],
          ),
          // Row(
          //   mainAxisAlignment: MainAxisAlignment.spaceBetween,
          //   children: [
          //     Expanded(
          //       child: PresetAddressSelection(
          //         onSelected: (address) {
          //           setState(() {
          //             _addressFilter = address;
          //           });
          //         },
          //       ),
          //     ),
          //   ],
          // ),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                const Text('區域：'),
                if (_addressFilter?.name != null) Text(_addressFilter!.name),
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
              boxHeight: 46,
              onChanged: (categories) {},
            ),
          ),
          const Divider(),
          PriceRangeSlider(range: RangeValues(0.0, 1000.0)),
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
          Container(
            height: 60.0,
            alignment: Alignment.center,
            child: const ExpandedFilterButton(child: Text('搜尋')),
          ),
        ],
      ),
    );
  }
}
