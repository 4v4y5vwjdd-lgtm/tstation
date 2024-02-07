import 'dart:math';

import '../models/category.dart';
import 'package:flutter/material.dart';

import '../config/definition.dart';
import '../l10n/l10n.dart';
import '../styles/color.dart';
import '../utils/category.dart';
import '../utils/toast.dart';

class KeywordBox extends StatelessWidget {
  const KeywordBox({
    super.key,
    required this.minListHeight,
    this.maxListHeight,
    this.textEditingController,
    this.focusNode,
    this.backgroundColor,
    this.onSelected,
    this.onCleared,
    this.onChanged,
    this.onSubmitted,
    this.canClear = false,
    this.hintText,
    this.initialValue,
  });

  /// The min height of the autocomplete suggestion list.
  final double minListHeight;

  /// The max height of the autocomplete suggestion list.
  final double? maxListHeight;
  final TextEditingController? textEditingController;
  final FocusNode? focusNode;
  final Color? backgroundColor;
  final Function(Category category)? onSelected;
  final Function(String value)? onChanged;
  final Function(String value)? onSubmitted;

  /// Can be used to identify whether it is used in homepage or not
  final bool canClear;
  final String? hintText;
  final dynamic initialValue;

  final VoidCallback? onCleared;
  String _getDisplayString(Category category) {
    return category.name.get(AppLocalization.currentLocale!);
  }

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder is needed to make RawAutocomplete's autocomplete list to respect the parent width raints.
    // See: https://stackoverflow.com/a/76134055
    return LayoutBuilder(
      builder: (context, raints) {
        return RawAutocomplete<Category>(
          optionsBuilder: (TextEditingValue textEditingValue) {
            return categorySearchAutoComplete(
              context,
              textEditingValue.text,
            );
          },
          textEditingController: textEditingController,
          focusNode: focusNode,
          onSelected: (option) => onSelected?.call(option),
          displayStringForOption: _getDisplayString,
          fieldViewBuilder: (
            BuildContext context,
            TextEditingController textEditingController,
            FocusNode focusNode,
            VoidCallback onFieldSubmitted,
          ) {
            if (initialValue != null) {
              if (initialValue is Category) {
                textEditingController.text = _getDisplayString(initialValue);
                onSelected?.call(initialValue);
              } else if (initialValue is String) {
                textEditingController.text = initialValue;
              }
            }
            return Container(
              color: backgroundColor ?? Colors.white,
              height: 35.0,
              child: TextFormField(
                controller: textEditingController,
                focusNode: focusNode,
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.white,
                ),
                cursorColor: Colors.white.withOpacity(0.9),
                onChanged: (value) => onChanged?.call(value),
                decoration: InputDecoration(
                  enabledBorder: canClear
                      ? null
                      : OutlineInputBorder(
                          borderSide: const BorderSide(color: Colors.transparent),
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                  focusedBorder: canClear
                      ? null
                      : OutlineInputBorder(
                          borderSide: BorderSide(color: AppColor.paragraph.withOpacity(0.7)),
                          borderRadius: BorderRadius.circular(20.0),
                        ),
                  filled: !canClear,
                  fillColor: !canClear ? AppColor.paragraph.withOpacity(0.4) : Colors.white,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 6.0,
                    horizontal: 15.0,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: canClear ? BorderRadius.circular(5.0) : BorderRadius.circular(20.0),
                  ),
                  suffixIcon: Container(
                    margin: canClear ? null : const EdgeInsets.all(5),
                    child: TextButton(
                      onPressed: () {
                        if (canClear) {
                          textEditingController.clear();
                          onCleared?.call();
                        } else {
                          if (textEditingController.text.trim().isNotEmpty) {
                            onSubmitted?.call(textEditingController.text.trim());
                          } else {
                            AppToast.info(L10n.of(context)!.keywordEmpty);
                          }
                        }
                      },
                      style: TextButton.styleFrom(
                        splashFactory: NoSplash.splashFactory,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        padding: EdgeInsets.zero,
                        minimumSize: canClear ? const Size(0, 0) : const Size(60, 0),
                        backgroundColor: canClear ? Colors.transparent : AppColor.primary,
                        shape: canClear
                            ? null
                            : RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(20),
                              ),
                      ),
                      child: canClear
                          ? Icon(
                              Icons.close,
                              color: AppColor.paragraph,
                            )
                          : Text(
                              L10n.of(context)!.search,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                              ),
                            ),
                    ),
                  ),
                  hintText: '${hintText ?? L10n.of(context)!.keyword}...',
                  hintStyle: TextStyle(
                    fontSize: 14,
                    color: canClear ? AppColor.hint : Colors.white,
                  ),
                ),
                onFieldSubmitted: (String value) {
                  if (canClear) {
                    // pass
                  } else {
                    if (textEditingController.text.trim().isNotEmpty) {
                      onSubmitted?.call(textEditingController.text.trim());
                    } else {
                      AppToast.info(L10n.of(context)!.keywordEmpty);
                    }
                  }
                },
              ),
            );
          },
          optionsViewBuilder:
              (BuildContext context, AutocompleteOnSelected<Category> onSelected, Iterable<Category> options) {
            return Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: raints.maxWidth,
                  maxHeight: min(
                    options.length * minListHeight,
                    maxListHeight ?? MediaQuery.of(context).size.height,
                  ),
                ),
                child: Material(
                  elevation: 4.0,
                  borderRadius: BorderRadius.circular(5.0),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(2.0),
                    itemCount: options.length,
                    itemBuilder: (BuildContext context, int index) {
                      final Category option = options.elementAt(index);
                      return GestureDetector(
                        onTap: () => onSelected(option),
                        child: ListTile(
                          dense: true,
                          visualDensity: const VisualDensity(horizontal: 0, vertical: -2.5),
                          title: Text(
                            _getDisplayString(option),
                            style: const TextStyle(fontSize: 12.0),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
