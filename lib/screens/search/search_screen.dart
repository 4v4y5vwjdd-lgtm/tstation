import 'package:flutter/material.dart';

import 'package:deal/widgets/category/category_selection_screen.dart';
import 'package:deal/widgets/category/components/category_form_field.dart';

import '../../config/definition.dart';
import '../../widgets/toggle_formfield.dart';

import 'widgets/filter_button.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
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
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ExpandedFilterButton(
                  child: Text('香港', style: TextStyle(color: AppColor.primary))),
            ],
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              ExpandedFilterButton(
                  child: Text('港島', style: TextStyle(color: AppColor.primary))),
              ExpandedFilterButton(
                  child: Text('九龍', style: TextStyle(color: AppColor.primary))),
              ExpandedFilterButton(
                  child: Text('新界', style: TextStyle(color: AppColor.primary))),
              ExpandedFilterButton(
                  child: Text('離島', style: TextStyle(color: AppColor.primary))),
            ],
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
              capacity: 3,
              boxHeight: 56,
              onChanged: (categories) {},
            ),
          )
        ],
      ),
    );
  }
}
