import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/tag.dart';
import '../styles/color.dart';
import '../utils/tag.dart';
import '../utils/toast.dart';

/// Search text field with auto complete
class KeywordBox extends StatefulWidget {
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
  final Function(Tag tag)? onSelected;
  final Function(String value)? onChanged;
  final Function(String value)? onSubmitted;

  /// Can be used to identify whether it is used in homepage or not
  final bool canClear;
  final String? hintText;
  final dynamic initialValue;

  final VoidCallback? onCleared;

  @override
  State<KeywordBox> createState() => _KeywordBoxState();
}

class _KeywordBoxState extends State<KeywordBox> {
  FocusNode? _ownedFocusNode;
  TextEditingController? _ownedController;

  @override
  void initState() {
    super.initState();
    // RawAutocomplete requires controller and focusNode both null or both set.
    if (widget.textEditingController != null && widget.focusNode == null) {
      _ownedFocusNode = FocusNode();
    } else if (widget.focusNode != null && widget.textEditingController == null) {
      _ownedController = TextEditingController();
    }
  }

  @override
  void dispose() {
    _ownedFocusNode?.dispose();
    _ownedController?.dispose();
    super.dispose();
  }

  TextEditingController? get _autocompleteController =>
      widget.textEditingController ?? _ownedController;

  FocusNode? get _autocompleteFocus => widget.focusNode ?? _ownedFocusNode;

  String _getDisplayString(Tag tag) => tag.text;

  @override
  Widget build(BuildContext context) {
    final controller = _autocompleteController;
    final focus = _autocompleteFocus;
    assert(
    (controller == null) == (focus == null),
    'KeywordBox: controller and focusNode must be provided together',
    );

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
          textEditingController: controller,
          focusNode: focus,
          onSelected: (option) => widget.onSelected?.call(option),
          displayStringForOption: _getDisplayString,
          fieldViewBuilder: (
              BuildContext context,
              TextEditingController textEditingController,
              FocusNode focusNode,
              VoidCallback onFieldSubmitted,
              ) {
            if (widget.initialValue != null) {
              if (widget.initialValue is Tag) {
                textEditingController.text =
                    _getDisplayString(widget.initialValue as Tag);
                widget.onSelected?.call(widget.initialValue as Tag);
              } else if (widget.initialValue is String) {
                textEditingController.text = widget.initialValue as String;
              }
            }
            final borderRadius = BorderRadius.circular(
              widget.canClear ? 5.0 : 20.0,
            );
            return ClipRRect(
              borderRadius: borderRadius,
              child: Container(
                color: widget.backgroundColor ?? Colors.white,
                height: 35.0,
                child: TextFormField(
                  controller: textEditingController,
                  focusNode: focusNode,
                  style: const TextStyle(
                    fontSize: 14,
                  ),
                  onChanged: (value) => widget.onChanged?.call(value),
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 6.0,
                      horizontal: 15.0,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: borderRadius,
                    ),
                    suffixIcon: Container(
                      margin: widget.canClear ? null : const EdgeInsets.all(5),
                      child: TextButton(
                        onPressed: () {
                          if (widget.canClear) {
                            textEditingController.clear();
                            widget.onCleared?.call();
                          } else {
                            if (textEditingController.text.trim().isNotEmpty) {
                              widget.onSubmitted
                                  ?.call(textEditingController.text.trim());
                            } else {
                              AppToast.info(L10n.of(context)!.keywordEmpty);
                            }
                          }
                        },
                        style: TextButton.styleFrom(
                          splashFactory: NoSplash.splashFactory,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                          padding: EdgeInsets.zero,
                          minimumSize: widget.canClear
                              ? const Size(0, 0)
                              : const Size(60, 0),
                          backgroundColor: widget.canClear
                              ? Colors.transparent
                              : AppColor.primary,
                          shape: widget.canClear
                              ? null
                              : RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                        child: widget.canClear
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
                    hintText: '${widget.hintText ?? L10n.of(context)!.keyword}...',
                    hintStyle: const TextStyle(
                      fontSize: 14,
                    ),
                  ),
                  onFieldSubmitted: (String value) {
                    if (widget.canClear) {
                      // pass
                    } else {
                      if (textEditingController.text.trim().isNotEmpty) {
                        widget.onSubmitted
                            ?.call(textEditingController.text.trim());
                      } else {
                        AppToast.info(L10n.of(context)!.keywordEmpty);
                      }
                    }
                  },
                ),
              ),
            );
          },
          optionsViewBuilder: (
              BuildContext context,
              AutocompleteOnSelected<Tag> onSelected,
              Iterable<Tag> options,
              ) {
            return Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: raints.maxWidth,
                  maxHeight: min(
                    options.length * widget.minListHeight,
                    widget.maxListHeight ?? MediaQuery.of(context).size.height,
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
                          visualDensity: const VisualDensity(
                            horizontal: 0,
                            vertical: -2.5,
                          ),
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
