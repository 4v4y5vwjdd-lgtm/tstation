import 'package:flutter/material.dart';

import '../../../config/definition.dart';
import '../../../enums/category_type.dart';
import '../../../enums/supported_locale.dart';
import '../../../models/category.dart';
import '../../../models/tag.dart';
import '../../category/components/category_option.dart';
import '../../category/components/category_selection_display.dart';
import '../tag_category_selection_screen.dart';
import 'tag_selection_display.dart';

class TagCategoryFormField extends StatefulWidget {
  const TagCategoryFormField({
    super.key,
    required this.categoriesCapacity,
    required this.tagsCapacity,
    this.boxWidth,
    this.boxHeight,
    this.onChanged,
    required this.initialValues,
    this.onDeleted,
  });

  final double? boxWidth;
  final double? boxHeight;
  final void Function(List<Object> categories)? onChanged;
  final void Function(Object value)? onDeleted;
  final List<Object?> initialValues;
  final int categoriesCapacity;
  final int tagsCapacity;

  @override
  State<TagCategoryFormField> createState() => _TagCategoryFormFieldState();
}

class _TagCategoryFormFieldState extends State<TagCategoryFormField> {
  List<TagSelectionDisplay> _tagBoxes = [];
  List<CategorySelectionDisplay> _categoryBoxes = [];

  void _onSelectTag(FormFieldState<List<Object>> state) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (BuildContext context) => TagCategorySelectionScreen(
        tabIndex: 0,
        maxCategories: widget.categoriesCapacity,
        maxTags: widget.tagsCapacity,
        initialOptions: _getSelected(),
        onSubmitted: (selectedOptions) {
          setState(() {
            _tagBoxes = selectedOptions
                .whereType<Tag>()
                .map(
                  (e) => TagSelectionDisplay(
                    width: widget.boxWidth,
                    height: widget.boxHeight,
                    tag: e,
                    onDeleted: (box) {
                      setState(() {
                        _tagBoxes.remove(box);
                        widget.onChanged?.call(_getSelected());
                        widget.onDeleted?.call(box.tag);
                      });
                    },
                  ),
                )
                .toList();
            _categoryBoxes = selectedOptions
                .whereType<CategoryOption>()
                .map(
                  (e) => CategorySelectionDisplay(
                    width: widget.boxWidth,
                    height: widget.boxHeight,
                    option: e,
                    onDeleted: (box) {
                      setState(() {
                        _categoryBoxes.remove(box);
                        widget.onChanged?.call(_getSelected());
                        widget.onDeleted?.call(box.option);
                      });
                    },
                    child: Container(
                      alignment: Alignment.center,
                      child: Text(
                        e.name.get(AppLocalization.currentLocale ?? SupportedLocale.en),
                      ),
                    ),
                  ),
                )
                .toList();
          });
          state.didChange(_getSelected());
          widget.onChanged?.call(_getSelected());
        },
      ),
    ));
  }

  List<Object> _getSelected() {
    return _tagBoxes.map<Object>((e) => e.tag).toList() + _categoryBoxes.map<Object>((e) => e.option).toList();
  }

  @override
  void initState() {
    if (widget.initialValues.isNotEmpty) {
      for (var value in widget.initialValues) {
        if (value is Tag) {
          _tagBoxes.add(
            TagSelectionDisplay(
              width: widget.boxWidth,
              height: widget.boxHeight,
              onDeleted: (box) {
                setState(() {
                  _tagBoxes.remove(box);
                  widget.onDeleted?.call(box.tag);
                });
              },
              tag: value,
            ),
          );
        } else if (value is Category) {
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
              option: value.type == CategoryType.mainCategory
                  ? CategoryOption.fromCategory(value as MainCategory)
                  : CategoryOption.fromSubcategory(value as SubCategory),
              child: Container(
                alignment: Alignment.center,
                child: Text(
                  value.name.get(AppLocalization.currentLocale ?? SupportedLocale.en),
                ),
              ),
            ),
          );
        }
      }
      widget.onChanged?.call(_getSelected());
    }
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return FormField(
      builder: (FormFieldState<List<Object>> state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: MediaQuery.of(context).size.width,
              child: Wrap(
                runSpacing: 5,
                children: [
                  ..._categoryBoxes.map((box) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [box],
                    );
                  }),
                  ..._tagBoxes.map((box) {
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [box],
                    );
                  }),
                  if (_tagBoxes.length < widget.categoriesCapacity)
                    Container(
                      width: widget.boxWidth,
                      height: widget.boxHeight,
                      decoration: BoxDecoration(
                        shape: BoxShape.rectangle,
                        border: Border.all(
                          color: Colors.grey,
                          width: 1.0,
                        ),
                        borderRadius: const BorderRadius.all(Radius.circular(5.0)),
                      ),
                      child: IconButton(
                        icon: const Icon(Icons.add, size: 14.0),
                        onPressed: () => _onSelectTag(state),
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
