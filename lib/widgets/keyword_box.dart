import 'dart:math';

import '../models/category.dart';
import 'package:flutter/material.dart';

import '../config/definition.dart';
import '../l10n/l10n.dart';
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
    this.decoration,
    this.onSelected,
    this.onCleared,
    this.onChanged,
    this.onSubmitted,
    this.canClear = true,
    this.hintText,
  });

  /// The min height of the autocomplete suggestion list.
  final double minListHeight;

  /// The max height of the autocomplete suggestion list.
  final double? maxListHeight;
  final TextEditingController? textEditingController;
  final FocusNode? focusNode;
  final Color? backgroundColor;
  final InputDecoration? decoration;
  final Function(Category category)? onSelected;
  final Function(String value)? onChanged;
  final Function(String value)? onSubmitted;
  final bool canClear;
  final String? hintText;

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
            return Container(
              color: backgroundColor ?? Colors.white,
              height: 35.0,
              child: TextFormField(
                controller: textEditingController,
                focusNode: focusNode,
                style: const TextStyle(fontSize: 14),
                onChanged: (value) => onChanged?.call(value),
                decoration: decoration ??
                    InputDecoration(
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 6.0,
                        horizontal: 15.0,
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(5.0)),
                      suffixIcon: IconButton(
                        icon: Icon(canClear ? Icons.close : Icons.search),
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
                        splashColor: Colors.transparent,
                        highlightColor: Colors.transparent,
                      ),
                      hintText: '${hintText ?? L10n.of(context)!.keyword}...',
                      hintStyle: const TextStyle(
                        fontSize: 14,
                      ),
                    ),
                onFieldSubmitted: (String value) {
                  if (canClear) {
                    onFieldSubmitted();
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
                            style: const TextStyle(fontSize: 13.0),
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
