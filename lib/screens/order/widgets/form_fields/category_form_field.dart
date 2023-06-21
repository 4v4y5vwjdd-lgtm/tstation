import 'package:flutter/material.dart';

import '../../../../enums/supported_locale.dart';
import '../../../../models/category.dart';
import '../../category_selection_screen.dart';
import '../../models/category_option.dart';
import 'category_selection_display.dart';

class CategoryFormField extends StatefulWidget {
  const CategoryFormField({
    super.key,
    this.boxWidth,
    this.boxHeight,
    this.onChanged,
    this.initialValues,
    this.capacity = 5,
    this.validator,
    this.onSaved,
  });

  final double? boxWidth;
  final double? boxHeight;
  final void Function(List<CategoryOption> categories)? onChanged;
  final List<Category>? initialValues;
  final int capacity;
  final String? Function(List<CategoryOption>? categories)? validator;
  final void Function(List<CategoryOption>?)? onSaved;

  @override
  State<CategoryFormField> createState() => _CategoryFormFieldState();
}

class _CategoryFormFieldState extends State<CategoryFormField> {
  late final Map<String, dynamic> categoris;
  List<CategorySelectionDisplay> _categoryBoxes = [];

  void _selectCategory(FormFieldState<List<CategoryOption>> state) {
    void onChanged(List<CategoryOption> selectedOptions) {
      setState(() {
        _categoryBoxes = selectedOptions
            .map((e) => CategorySelectionDisplay(
                width: widget.boxWidth,
                height: widget.boxHeight,
                option: e,
                onDeleted: (box) {
                  setState(() {
                    _categoryBoxes.remove(box);
                    state.didChange(_getCategories());
                    widget.onChanged?.call(_getCategories());
                  });
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 18.0,
                    horizontal: 12.0,
                  ),
                  child: Text(e.description.text(SupportedLocale.zhHk)),
                )))
            .toList();

        state.didChange(_getCategories());
        widget.onChanged?.call(_getCategories());
      });
    }

    Navigator.of(context).push(MaterialPageRoute(
      builder: (BuildContext context) => CategorySelectionScreen(
        max: 5,
        initialOptions: _categoryBoxes.map((e) => e.option).toList(),
        onChanged: onChanged,
        onClosed: onChanged,
      ),
    ));
  }

  List<CategoryOption> _getCategories() {
    return _categoryBoxes.map((e) => e.option).toList();
  }

  @override
  void initState() {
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
              height: widget.boxHeight,
              child: ListView(
                shrinkWrap: true,
                scrollDirection: Axis.horizontal,
                children: [
                  for (var categoryBox in _categoryBoxes)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 2.0),
                      child: categoryBox,
                    ),
                  if (_categoryBoxes.length < widget.capacity)
                    Container(
                      width: widget.boxWidth,
                      height: widget.boxHeight,
                      decoration: BoxDecoration(
                        shape: BoxShape.rectangle,
                        border: Border.all(
                          color: Colors.grey,
                          width: 2.0,
                        ),
                        borderRadius:
                            const BorderRadius.all(Radius.circular(8.0)),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.add, size: 14.0),
                        onPressed: () => _selectCategory(state),
                      ),
                    ),
                ],
              ),
            ),
            if (state.hasError)
              Text(
                state.errorText!,
                style:
                    TextStyle(color: Colors.redAccent.shade700, fontSize: 13),
              )
          ],
        );
      },
    );
  }
}
