import 'package:flutter/material.dart';

import '../../../../enums/supported_locale.dart';
import '../../../../models/category.dart';
import '../../../config/definition.dart';
import '../../../enums/category_type.dart';
import '../category_selection_screen.dart';

import 'category_option.dart';
import 'category_selection_display.dart';

class CategoryFormField extends StatefulWidget {
  const CategoryFormField({
    super.key,
    required this.capacity,
    this.boxWidth,
    this.boxHeight,
    this.onChanged,
    this.initialValues,
    this.validator,
    this.onSaved,
    this.onDeleted,
  });

  final double? boxWidth;
  final double? boxHeight;
  final void Function(List<CategoryOption> categories)? onChanged;
  final void Function(CategoryOption category)? onDeleted;
  final List<Category>? initialValues;
  final int capacity;
  final String? Function(List<CategoryOption>? categories)? validator;
  final void Function(List<CategoryOption>?)? onSaved;

  @override
  State<CategoryFormField> createState() => _CategoryFormFieldState();
}

class _CategoryFormFieldState extends State<CategoryFormField> {
  late final Map<String, dynamic> categories;
  List<CategorySelectionDisplay> _categoryBoxes = [];

  void _onSelectCategory(FormFieldState<List<CategoryOption>> state) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (BuildContext context) => CategorySelectionScreen(
        max: widget.capacity,
        initialOptions: _categoryBoxes.map((e) => e.option).toList(),
        onChanged: (selectedOptions) {
          setState(() {
            _categoryBoxes = selectedOptions
                .map(
                  (e) => CategorySelectionDisplay(
                    width: widget.boxWidth,
                    height: widget.boxHeight,
                    option: e,
                    onDeleted: (box) {
                      setState(() {
                        _categoryBoxes.remove(box);
                        state.didChange(_getCategories());
                        widget.onChanged?.call(_getCategories());
                        widget.onDeleted?.call(box.option);
                      });
                    },
                    child: Container(
                      alignment: Alignment.center,
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      child: Text(
                        e.name.get(AppLocalization.currentLocale ?? SupportedLocale.en),
                      ),
                    ),
                  ),
                )
                .toList();

            state.didChange(_getCategories());
            widget.onChanged?.call(_getCategories());
          });
        },
      ),
    ));
  }

  List<CategoryOption> _getCategories() {
    return _categoryBoxes.map((e) => e.option).toList();
  }

  @override
  void initState() {
    if (widget.initialValues != null) {
      for (var category in widget.initialValues!) {
        _categoryBoxes.add(
          CategorySelectionDisplay(
            width: widget.boxWidth,
            height: widget.boxHeight,
            onDeleted: (box) {
              setState(() {
                _categoryBoxes.remove(box);
                widget.onDeleted?.call(box.option);
              });
            },
            option: category.type == CategoryType.mainCategory
                ? CategoryOption.fromCategory(category as MainCategory)
                : CategoryOption.fromSubcategory(category as SubCategory),
            child: Container(
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 18.0),
              child: Text(
                category.name.get(AppLocalization.currentLocale ?? SupportedLocale.en),
              ),
            ),
          ),
        );
      }
      widget.onChanged?.call(_getCategories());
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FormField(
      validator: widget.validator,
      onSaved: widget.onSaved,
      builder: (FormFieldState<List<CategoryOption>> state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width,
              child: Wrap(
                runSpacing: 5,
                spacing: 5,
                children: [
                  ..._categoryBoxes.map((categoryBox) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [categoryBox],
                    );
                  }).toList(),
                  if (_categoryBoxes.length < widget.capacity)
                    Container(
                      width: widget.boxWidth,
                      height: widget.boxHeight,
                      decoration: BoxDecoration(
                        shape: BoxShape.rectangle,
                        border: Border.all(
                          color: Colors.grey,
                          width: 1.0,
                        ),
                        borderRadius: const BorderRadius.all(Radius.circular(8.0)),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.add, size: 14.0),
                        onPressed: () => _onSelectCategory(state),
                      ),
                    ),
                ],
              ),
            ),
            if (state.hasError)
              Text(
                state.errorText!,
                style: TextStyle(color: Colors.redAccent.shade700, fontSize: 13),
              )
          ],
        );
      },
    );
  }
}
