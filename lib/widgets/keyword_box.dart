import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/tag.dart';
import '../styles/color.dart';
import '../utils/tag.dart';
import '../utils/toast.dart';

/// Search text field with auto complete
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
    this.prefix,
    this.integratedBar = false,
  });

  /// The min height of the autocomplete suggestion list.
  final double minListHeight;

  /// The max height of the autocomplete suggestion list.
  final double? maxListHeight;
  final TextEditingController? textEditingController;
  final FocusNode? focusNode;
  final Color? backgroundColor;
  final Function(Tag tag)? onSelected;
  final Function(String value)? onChanged;
  final Function(String value)? onSubmitted;

  /// Can be used to identify whether it is used in homepage or not
  final bool canClear;
  final String? hintText;
  final dynamic initialValue;

  /// 与 [integratedBar] 搭配：置于搜索条内最左侧（如买卖时间下拉）。
  final Widget? prefix;

  /// 首页样式：单一边框圆角条，左侧 [prefix]、中间输入、右侧搜寻按钮。
  final bool integratedBar;

  final VoidCallback? onCleared;

  static const double _homeBarHeight = 40.0;
  static const double _homeBarRadius = 20.0;
  String _getDisplayString(Tag tag) {
    return tag.text;
  }

  @override
  Widget build(BuildContext context) {
    // LayoutBuilder is needed to make RawAutocomplete's autocomplete list to respect the parent width raints.
    // See: https://stackoverflow.com/a/76134055
    return LayoutBuilder(
      builder: (context, raints) {
        return RawAutocomplete<Tag>(
          optionsBuilder: (TextEditingValue textEditingValue) {
            return tagAutoComplete(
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
              if (initialValue is Tag) {
                textEditingController.text = _getDisplayString(initialValue);
                onSelected?.call(initialValue);
              } else if (initialValue is String) {
                textEditingController.text = initialValue;
              }
            }
            if (integratedBar && !canClear) {
              return _buildIntegratedSearchBar(
                context,
                textEditingController: textEditingController,
                focusNode: focusNode,
              );
            }

            return Container(
              color: backgroundColor ?? Colors.white,
              height: _homeBarHeight,
              child: TextFormField(
                controller: textEditingController,
                focusNode: focusNode,
                style: const TextStyle(
                  fontSize: 14,
                ),
                onChanged: (value) => onChanged?.call(value),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 6.0,
                    horizontal: 15.0,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: canClear ? BorderRadius.circular(5.0) : BorderRadius.circular(_homeBarRadius),
                  ),
                  suffixIcon: Container(
                    margin: canClear ? null : const EdgeInsets.all(5),
                    child: _buildSearchActionButton(context, textEditingController),
                  ),
                  hintText: '${hintText ?? L10n.of(context)!.keyword}...',
                  hintStyle: const TextStyle(
                    fontSize: 14,
                  ),
                ),
                onFieldSubmitted: (String value) => _onFieldSubmitted(context, textEditingController),
              ),
            );
          },
          optionsViewBuilder: (BuildContext context, AutocompleteOnSelected<Tag> onSelected, Iterable<Tag> options) {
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
                      final Tag option = options.elementAt(index);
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

  Widget _buildSearchActionButton(
      BuildContext context,
      TextEditingController textEditingController,
      ) {
    return TextButton(
      onPressed: () {
        if (canClear) {
          textEditingController.clear();
          onCleared?.call();
        } else if (textEditingController.text.trim().isNotEmpty) {
          onSubmitted?.call(textEditingController.text.trim());
        } else {
          AppToast.info(L10n.of(context)!.keywordEmpty);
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
          borderRadius: BorderRadius.circular(_homeBarRadius),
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
    );
  }

  void _onFieldSubmitted(BuildContext context, TextEditingController textEditingController) {
    if (canClear) return;
    if (textEditingController.text.trim().isNotEmpty) {
      onSubmitted?.call(textEditingController.text.trim());
    } else {
      AppToast.info(L10n.of(context)!.keywordEmpty);
    }
  }

  Widget _buildIntegratedSearchBar(
      BuildContext context, {
        required TextEditingController textEditingController,
        required FocusNode focusNode,
      }) {
    const inset = 4.0;

    return SizedBox(
      height: _homeBarHeight,
      child: ListenableBuilder(
        listenable: focusNode,
        builder: (context, _) {
          final focused = focusNode.hasFocus;
          return AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            height: _homeBarHeight,
            decoration: BoxDecoration(
              color: backgroundColor ?? Colors.white,
              borderRadius: BorderRadius.circular(_homeBarRadius),
              border: Border.all(
                color: focused
                    ? AppColor.primary
                    : AppColor.paragraph.withOpacity(0.35),
                width: focused ? 2 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (prefix != null) prefix!,
                Expanded(
                  child: TextField(
                    controller: textEditingController,
                    focusNode: focusNode,
                    style: const TextStyle(fontSize: 14),
                    onChanged: (value) => onChanged?.call(value),
                    decoration: InputDecoration(
                      isDense: true,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 8,
                        horizontal: 8,
                      ),
                      hintText: '${hintText ?? L10n.of(context)!.keyword}...',
                      hintStyle: const TextStyle(fontSize: 14),
                    ),
                    onSubmitted: (_) =>
                        _onFieldSubmitted(context, textEditingController),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(inset),
                  child: _buildSearchActionButton(
                    context,
                    textEditingController,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
