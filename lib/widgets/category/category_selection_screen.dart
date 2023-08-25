import 'package:flutter/material.dart';

import '../../config/definition.dart';
import '../../models/category.dart';

import 'components/category_option.dart';
import 'components/category_option_button.dart';

class CategorySelectionScreen extends StatefulWidget {
  const CategorySelectionScreen(
      {super.key,
      required this.max,
      required this.initialOptions,
      this.onChanged,
      this.onClosed});

  /// Maximum amount of selection
  final int max;
  final List<CategoryOption> initialOptions;
  final void Function(List<CategoryOption> selectedOptions)? onChanged;
  final void Function(List<CategoryOption> selectedOptions)? onClosed;

  @override
  State<CategorySelectionScreen> createState() =>
      _CategorySelectionScreenState();
}

class _CategorySelectionScreenState extends State<CategorySelectionScreen> {
  late final List<CategoryOption> _selectedOptions;

  bool _isOptionSelectable(bool isSelected) =>
      isSelected || _selectedOptions.length < widget.max;

  void _optionOnPressed(bool isSelected, CategoryOption option) {
    if (isSelected) {
      _selectedOptions.add(option);
    } else {
      _selectedOptions.remove(option);
    }

    widget.onChanged?.call(_selectedOptions);
  }

  @override
  void initState() {
    _selectedOptions = widget.initialOptions;
    super.initState();
  }

  @override
  void dispose() {
    widget.onClosed?.call(_selectedOptions);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: AppColor.primary),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: const Text(
          '選擇分類',
          style: TextStyle(fontSize: 16.0, color: AppColor.hint),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: FutureBuilder(
          future: MainCategory.fetch(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.done) {
              if (snapshot.hasError) {
                return Text('Error: ${snapshot.error}');
              }

              // return snapshot.data!;
              return Stack(
                children: [
                  ListView(
                    padding: const EdgeInsets.only(
                      bottom: 55.0,
                    ), // spacing for the floating button
                    children: [
                      Text(
                        '可選最多${widget.max}個類別',
                        style: const TextStyle(color: AppColor.hint),
                      ),
                      for (MainCategory category in snapshot.data ?? [])
                        Wrap(
                          children: [
                            SizedBox(
                              height: 35.0,
                              child: CategoryOptionButton(
                                option: CategoryOption.fromCategory(category),
                                canSelect: _isOptionSelectable,
                                onPressed: _optionOnPressed,
                                isSelected: _selectedOptions
                                    .where((e) => e.type == category.type)
                                    .where((e) => e.id == category.id)
                                    .isNotEmpty,
                              ),
                            ),
                            for (SubCategory subcategory
                                in category.subcategories ?? [])
                              SizedBox(
                                height: 35.0,
                                child: CategoryOptionButton(
                                  option: CategoryOption.fromSubcategory(
                                      subcategory),
                                  canSelect: _isOptionSelectable,
                                  onPressed: _optionOnPressed,
                                  isSelected: _selectedOptions
                                      .where((e) => e.type == subcategory.type)
                                      .where((e) => e.id == subcategory.id)
                                      .isNotEmpty,
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                  Align(
                    alignment: Alignment.bottomCenter,
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width * 0.8,
                      child: ElevatedButton(
                        style: ButtonStyle(
                          backgroundColor: MaterialStatePropertyAll(
                            AppColor.primary.withAlpha(168),
                          ),
                        ),
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text(
                          '繼續',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  )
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
