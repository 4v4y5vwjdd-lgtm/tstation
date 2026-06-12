import 'dart:math';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../l10n/l10n.dart';
import '../models/tag.dart';
import '../services/local_storage.dart';
import '../styles/color.dart';
import '../utils/market_search_history.dart';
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
    this.enableRecentSearch = false,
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

  /// 为 true 时：空输入展示最近搜索，输入时与 tag 联想合并；提交时写入本地记录。
  final bool enableRecentSearch;

  @override
  State<KeywordBox> createState() => _KeywordBoxState();
}

class _KeywordBoxState extends State<KeywordBox> with WidgetsBindingObserver {
  FocusNode? _ownedFocusNode;
  TextEditingController? _ownedController;
  final LocalStorage _storage = GetIt.instance.get<LocalStorage>();
  List<String> _recentKeywords = [];
  double _lastKeyboardInset = 0;
  /// 用於丟棄清空後仍返回的舊 optionsBuilder 結果。
  int _optionsRequestId = 0;
  bool _initialValueApplied = false;

  @override
  void didUpdateWidget(KeywordBox oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialValue != widget.initialValue) {
      _initialValueApplied = false;
    }
  }

  void _applyInitialValueIfNeeded(TextEditingController controller) {
    if (widget.initialValue == null || _initialValueApplied) return;
    if (widget.initialValue is Tag) {
      final text = _getDisplayString(widget.initialValue as Tag);
      if (controller.text != text) {
        controller.text = text;
      }
    } else if (widget.initialValue is String) {
      if (controller.text != widget.initialValue) {
        controller.text = widget.initialValue as String;
      }
    }
    _initialValueApplied = true;
  }

  @override
  void initState() {
    super.initState();
    // RawAutocomplete requires controller and focusNode both null or both set.
    if (widget.enableRecentSearch) {
      WidgetsBinding.instance.addObserver(this);
      if (widget.focusNode == null) {
        _ownedFocusNode = FocusNode();
      }
      if (widget.textEditingController == null) {
        _ownedController = TextEditingController();
      }
      _reloadRecent();
      _autocompleteFocus?.addListener(_onFocusChanged);
    } else if (widget.textEditingController != null && widget.focusNode == null) {
      _ownedFocusNode = FocusNode();
    } else if (widget.focusNode != null && widget.textEditingController == null) {
      _ownedController = TextEditingController();
    }
  }

  @override
  void dispose() {
    if (widget.enableRecentSearch) {
      WidgetsBinding.instance.removeObserver(this);
    }
    _autocompleteFocus?.removeListener(_onFocusChanged);
    _ownedFocusNode?.dispose();
    _ownedController?.dispose();
    super.dispose();
  }

  @override
  void didChangeMetrics() {
    if (!widget.enableRecentSearch) return;
    final bottom =
        WidgetsBinding.instance.platformDispatcher.views.first.viewInsets.bottom;
    if (_lastKeyboardInset > 0 && bottom == 0) {
      _autocompleteFocus?.unfocus();
    }
    _lastKeyboardInset = bottom;
  }

  void _onFocusChanged() {
    if (_autocompleteFocus?.hasFocus ?? false) {
      _refreshRecentSuggestions();
    }
  }

  Future<void> _reloadRecent() async {
    if (!widget.enableRecentSearch) return;
    final list = await MarketSearchHistory.loadRecent(_storage);
    if (!mounted) return;
    setState(() => _recentKeywords = list);
  }

  /// RawAutocomplete 僅在輸入變化時觸發 optionsBuilder；文字未變時需人為觸發一次。
  ///
  /// IME 組字期間（筆畫、手寫等）不可改寫 controller.value，否則 composing
  /// 範圍被清掉，筆畫符號會直接落入輸入框。
  void _forceRefreshAutocompleteOptions() {
    final c = _autocompleteController;
    if (c == null) return;
    final current = c.value;
    if (current.composing.isValid) return;

    final text = current.text;
    final selection = current.selection;
    if (text.isEmpty) {
      c.value = const TextEditingValue(text: '\u200b');
      c.value = const TextEditingValue(text: '');
      return;
    }
    c.value = TextEditingValue(
      text: '$text\u200b',
      selection: TextSelection.collapsed(offset: text.length),
    );
    c.value = TextEditingValue(text: text, selection: selection);
  }

  Future<void> _refreshRecentSuggestions() async {
    await _reloadRecent();
    if (!mounted) return;
    _forceRefreshAutocompleteOptions();
  }

  Future<void> _recordRecent(String keyword) async {
    if (!widget.enableRecentSearch) return;
    await MarketSearchHistory.addRecent(_storage, keyword);
    await _reloadRecent();
  }

  Future<void> _clearRecent() async {
    await MarketSearchHistory.clearRecent(_storage);
    if (!mounted) return;
    setState(() => _recentKeywords = []);
    _optionsRequestId++;
    _forceRefreshAutocompleteOptions();
  }

  Future<Iterable<Tag>> _buildOptions(TextEditingValue textEditingValue) async {
    final requestId = _optionsRequestId;
    final seen = <String>{};
    final merged = <Tag>[];

    if (widget.enableRecentSearch) {
      for (final keyword in MarketSearchHistory.filter(
        _recentKeywords,
        textEditingValue.text,
      )) {
        if (seen.add(keyword)) {
          merged.add(Tag(text: keyword));
        }
      }
    }

    final trimmed = textEditingValue.text.trim();
    if (trimmed.isNotEmpty) {
      final tags = await tagAutoComplete(context, textEditingValue.text);
      for (final tag in tags) {
        if (seen.add(tag.text)) {
          merged.add(tag);
        }
      }
    }

    if (!mounted || requestId != _optionsRequestId) {
      return const Iterable<Tag>.empty();
    }
    return merged;
  }

  Future<void> _handleSubmit(String value) async {
    final q = value.trim();
    if (q.isEmpty) {
      AppToast.info(L10n.of(context)!.keywordEmpty);
      return;
    }
    if (widget.enableRecentSearch) {
      await MarketSearchHistory.addRecent(_storage, q);
      if (mounted) {
        await _reloadRecent();
      }
    }
    if (!mounted) return;
    widget.onSubmitted?.call(q);
  }

  Future<void> _handleSelected(Tag option) async {
    if (widget.enableRecentSearch) {
      await MarketSearchHistory.addRecent(_storage, option.text);
      if (mounted) {
        await _reloadRecent();
      }
    }
    if (!mounted) return;
    widget.onSelected?.call(option);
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
          optionsBuilder: _buildOptions,
          textEditingController: controller,
          focusNode: focus,
          onSelected: (option) async {
            if (widget.canClear) {
              await _handleSelected(option);
            } else if (widget.onSubmitted != null) {
              await _handleSubmit(option.text);
            } else {
              await _handleSelected(option);
            }
          },
          displayStringForOption: _getDisplayString,
          fieldViewBuilder: (
              BuildContext context,
              TextEditingController textEditingController,
              FocusNode focusNode,
              VoidCallback onFieldSubmitted,
              ) {
            _applyInitialValueIfNeeded(textEditingController);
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
                  onTap: widget.enableRecentSearch
                      ? () => _refreshRecentSuggestions()
                      : null,
                  onChanged: (value) {
                    widget.onChanged?.call(value);
                    if (widget.enableRecentSearch) {
                      _forceRefreshAutocompleteOptions();
                    }
                  },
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
                            _handleSubmit(textEditingController.text);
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
                      _handleSubmit(textEditingController.text);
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
            if (options.isEmpty) {
              return const SizedBox.shrink();
            }
            final optionList = options.toList();
            final showRecentHeader = widget.enableRecentSearch &&
                optionList.any((t) => _recentKeywords.contains(t.text));
            final itemCount =
                optionList.length + (showRecentHeader ? 1 : 0);
            return Align(
              alignment: Alignment.topLeft,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: raints.maxWidth,
                  maxHeight: min(
                    itemCount * widget.minListHeight,
                    widget.maxListHeight ?? MediaQuery.of(context).size.height,
                  ),
                ),
                child: Material(
                  elevation: 4.0,
                  borderRadius: BorderRadius.circular(5.0),
                  child: ListView.builder(
                    padding: const EdgeInsets.all(2.0),
                    itemCount: itemCount,
                    itemBuilder: (BuildContext context, int index) {
                      if (showRecentHeader && index == 0) {
                        return Padding(
                          padding: const EdgeInsets.fromLTRB(12, 6, 4, 2),
                          child: Row(
                            children: [
                              Expanded(
                                child: Text(
                                  L10n.of(context)!.idleMarketRecentSearch,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColor.paragraph,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: _clearRecent,
                                style: TextButton.styleFrom(
                                  foregroundColor: AppColor.paragraph,
                                  padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                  MaterialTapTargetSize.shrinkWrap,
                                ),
                                child: Text(
                                  L10n.of(context)!.idleMarketClearRecent,
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                        );
                      }
                      final int optionIndex =
                          index - (showRecentHeader ? 1 : 0);
                      final Tag option = optionList[optionIndex];
                      final isRecent = widget.enableRecentSearch &&
                          _recentKeywords.contains(option.text);
                      return GestureDetector(
                        onTap: () => onSelected(option),
                        child: ListTile(
                          dense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 0,
                          ),
                          minLeadingWidth: 18,
                          horizontalTitleGap: 8,
                          visualDensity: const VisualDensity(
                            horizontal: 0,
                            vertical: -2.5,
                          ),
                          leading: isRecent
                              ? Icon(
                            Icons.history,
                            size: 16,
                            color: AppColor.paragraph,
                          )
                              : null,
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
