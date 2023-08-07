import 'package:flutter/material.dart';

import '../../config/definition.dart';
import '../../models/category.dart';
import '../../models/subcategory.dart';

import 'components/category_option.dart';
import 'components/category_option_button.dart';

class CategorySelectionScreen extends StatefulWidget {
  const CategorySelectionScreen(
      {super.key,
      required this.max,
      this.initialOptions,
      this.onChanged,
      this.onClosed});

  final int max;
  final List<CategoryOption>? initialOptions;
  final void Function(List<CategoryOption> selectedOptions)? onChanged;
  final void Function(List<CategoryOption> selectedOptions)? onClosed;

  @override
  State<CategorySelectionScreen> createState() =>
      _CategorySelectionScreenState();
}

class _CategorySelectionScreenState extends State<CategorySelectionScreen> {
  late final List<CategoryOption> _selectedOptions;

  // Future<Widget> _categoryOptions() async {
  //   var categories = await Category.fetch();

  //   bool canSelect(bool isSelected) =>
  //       isSelected || _selectedOptions.length < widget.max;

  //   void onPressed(bool isSelected, CategoryOption option) {
  //     if (isSelected) {
  //       _selectedOptions.add(option);
  //     } else {
  //       _selectedOptions.remove(option);
  //     }
  //   }

  //   return Column(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       Text(
  //         '可選最多${widget.max}個類別',
  //         style: const TextStyle(color: AppColor.hint),
  //       ),
  //       for (Category category in categories)
  //         SizedBox(
  //           height: 35.0,
  //           child: Row(
  //             // scrollDirection: Axis.horizontal,
  //             // shrinkWrap: true,
  //             children: [
  //               CategoryOptionButton(
  //                 option: CategoryOption.fromCategory(category),
  //                 canSelect: canSelect,
  //                 onPressed: onPressed,
  //                 isSelected: _selectedOptions
  //                     .where((e) => e.type == category.type)
  //                     .where((e) => e.id == category.id)
  //                     .isNotEmpty,
  //               ),
  //               for (Subcategory subcategory in category.subcategories ?? [])
  //                 CategoryOptionButton(
  //                   option: CategoryOption.fromSubcategory(subcategory),
  //                   canSelect: canSelect,
  //                   onPressed: onPressed,
  //                   isSelected: _selectedOptions
  //                       .where((e) => e.type == subcategory.type)
  //                       .where((e) => e.id == subcategory.id)
  //                       .isNotEmpty,
  //                 ),
  //             ],
  //           ),
  //         )
  //     ],
  //   );
  // }

  Future<Widget> _categoryOptions() async {
    var categories = await Category.fetch();

    bool canSelect(bool isSelected) =>
        isSelected || _selectedOptions.length < widget.max;

    void onPressed(bool isSelected, CategoryOption option) {
      if (isSelected) {
        _selectedOptions.add(option);
      } else {
        _selectedOptions.remove(option);
      }

      widget.onChanged?.call(_selectedOptions);
    }

    return ListView(
      children: [
        Text(
          '可選最多${widget.max}個類別',
          style: const TextStyle(color: AppColor.hint),
        ),
        for (Category category in categories)
          Wrap(
            children: [
              SizedBox(
                height: 35.0,
                child: CategoryOptionButton(
                  option: CategoryOption.fromCategory(category),
                  canSelect: canSelect,
                  onPressed: onPressed,
                  isSelected: _selectedOptions
                      .where((e) => e.type == category.type)
                      .where((e) => e.id == category.id)
                      .isNotEmpty,
                ),
              ),
              for (Subcategory subcategory in category.subcategories ?? [])
                SizedBox(
                  height: 35.0,
                  child: CategoryOptionButton(
                    option: CategoryOption.fromSubcategory(subcategory),
                    canSelect: canSelect,
                    onPressed: onPressed,
                    isSelected: _selectedOptions
                        .where((e) => e.type == subcategory.type)
                        .where((e) => e.id == subcategory.id)
                        .isNotEmpty,
                  ),
                ),
            ],
          )
      ],
    );
  }

  @override
  void initState() {
    _selectedOptions = widget.initialOptions ?? [];
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColor.primary),
          onPressed: () {
            Navigator.of(context).pop();
            widget.onClosed?.call(_selectedOptions);
          },
        ),
        title: const Text(
          '選擇分類',
          style: TextStyle(fontSize: 16.0, color: AppColor.hint),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: FutureBuilder(
          future: _categoryOptions(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              if (snapshot.hasError) {
                return Text('Error: ${snapshot.error}');
              }
              return Column(
                children: [
                  Expanded(child: snapshot.data!),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {},
                      style:
                          TextButton.styleFrom(foregroundColor: Colors.black),
                      child: const Text(
                        '繼續',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ),
                ],
              );
            } else {
              return Container(
                height: MediaQuery.sizeOf(context).height,
                alignment: Alignment.center,
                child: const CircularProgressIndicator(),
              );
            }
          },
        ),
      ),
    );
  }
}
