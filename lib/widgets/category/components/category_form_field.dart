import 'package:flutter/material.dart';

import '../../../../enums/supported_locale.dart';
import '../../../../models/category.dart';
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
    print(widget.boxHeight);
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
                child: Container(
                    alignment: Alignment.center,
                    padding: const EdgeInsets.symmetric(horizontal: 13.0),
                    child: Text(
                      e.name.get(SupportedLocale.zhHk),
                    ))))
            .toList();

        state.didChange(_getCategories());
        widget.onChanged?.call(_getCategories());
      });
    }

    Navigator.of(context).push(MaterialPageRoute(
      builder: (BuildContext context) => CategorySelectionScreen(
        max: widget.capacity,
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
                          width: 1.0,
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
