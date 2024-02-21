import 'dart:async';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../exceptions/no_internet_exception.dart';
import '../../l10n/l10n.dart';

import '../../models/tag.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/dialog.dart';
import '../../utils/toast.dart';
import 'component/tag_option_button.dart';

class TagSelectionScreen extends StatefulWidget {
  const TagSelectionScreen({
    super.key,
    required this.max,
    this.initialOptions,
    this.onSubmitted,
  });

  /// Maximum amount of selection
  final int max;
  final List<Tag>? initialOptions;
  final void Function(List<Tag> selectedOptions)? onSubmitted;

  @override
  State<TagSelectionScreen> createState() => _TagSelectionScreenState();
}

class _TagSelectionScreenState extends State<TagSelectionScreen> {
  late final List<Tag> _selectedOptions;
  List<Tag>? _options;
  List<Tag>? _defaults;
  final GlobalKey _formKey = GlobalKey<FormState>();
  bool _isOptionSelectable(Tag selected) =>
      _selectedOptions.length < widget.max && !_selectedOptions.contains(selected);
  String? errorMsg;
  void _optionOnPressed(Tag option) {
    setState(() {
      if (!_selectedOptions.contains(option)) {
        _selectedOptions.add(option);
      }
    });
  }

  final _searchQueryController = TextEditingController();
  Timer? _debounce;
  String query = '';
  final int _debouncetime = 500;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      _defaults = await Tag.fetchDefault();
      _options = _defaults;
      setState(() {});
      if (context.mounted) context.loaderOverlay.hide();
    });
    _searchQueryController.addListener(_onSearchChanged);
    if (widget.initialOptions != null) {
      _selectedOptions = widget.initialOptions!;
    } else {
      _selectedOptions = [];
    }
    super.initState();
  }

  @override
  void dispose() {
    _searchQueryController.removeListener(_onSearchChanged);
    _searchQueryController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(Duration(milliseconds: _debouncetime), () async {
      if (_searchQueryController.text != '') {
        _options = await Tag.search(_searchQueryController.text);
      } else {
        _options = _defaults;
      }
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      onWillPop: () async {
        widget.onSubmitted?.call(_selectedOptions);
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primary,
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
            onPressed: () => Navigator.of(context).pop(),
          ),
          title: Text(
            L10n.of(context)!.selectTags,
            style: const TextStyle(fontSize: 18.0, color: Colors.white),
          ),
          centerTitle: true,
        ),
        body: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Stack(
            children: [
              ScrollConfiguration(
                behavior: DisableScrollGlow(),
                child: Padding(
                  padding: const EdgeInsets.only(
                    bottom: 55.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        L10n.of(context)!.maxTags(widget.max),
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      Form(
                        key: _formKey,
                        child: TextFormField(
                          controller: _searchQueryController,
                          onChanged: (value) {
                            setState(() {
                              errorMsg = null;
                            });
                          },
                          decoration: InputDecoration(
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(5),
                            ),
                            contentPadding: const EdgeInsets.only(
                              left: 12,
                            ),
                            errorText: errorMsg,
                            hintText: L10n.of(context)!.searchOrCreateTag,
                            hintStyle: TextStyle(
                              color: AppColor.paragraph,
                            ),
                            suffixIcon: _options != null && _options!.isEmpty
                                ? Container(
                                    margin: const EdgeInsets.all(10),
                                    child: TextButton(
                                      onPressed: () async {
                                        if (!(_formKey.currentState as FormState).validate()) {
                                          return;
                                        }
                                        try {
                                          var res = await Api().post(
                                            path: '/api/tag',
                                            payload: {
                                              'tag': _searchQueryController.text,
                                            },
                                          );
                                          if (!(res?.success ?? false)) {
                                            setState(() {
                                              errorMsg = res?.message;
                                            });
                                          } else {
                                            AppToast.success(res!.message);
                                            setState(() {
                                              _selectedOptions.add(
                                                Tag(text: _searchQueryController.text),
                                              );
                                            });
                                          }
                                        } on InternetConnectionException catch (_) {
                                          if (context.mounted) {
                                            showNoInternetDialog(context: context);
                                          }
                                        }
                                      },
                                      style: TextButton.styleFrom(
                                        splashFactory: NoSplash.splashFactory,
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        padding: EdgeInsets.zero,
                                        minimumSize: const Size(0, 0),
                                        backgroundColor: AppColor.primary,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(5),
                                        ),
                                      ),
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            const Icon(
                                              Icons.add,
                                              color: Colors.white,
                                              size: 14,
                                            ),
                                            Text(
                                              L10n.of(context)!.createNewTag,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontSize: 14,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  )
                                : null,
                          ),
                          style: const TextStyle(fontSize: 15.0),
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      if (_selectedOptions.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 5.0),
                          child: Text(
                            '${L10n.of(context)!.selectedTags} ${_selectedOptions.length}/${widget.max}',
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      Wrap(
                        children: _selectedOptions.map(
                          (Tag tag) {
                            return Container(
                              height: 30.0,
                              decoration: BoxDecoration(
                                borderRadius: const BorderRadius.all(
                                  Radius.circular(5.0),
                                ),
                                color: AppColor.primary,
                              ),
                              margin: const EdgeInsets.only(left: 5.0, bottom: 5),
                              child: OutlinedButton(
                                onPressed: () {
                                  setState(() {
                                    _selectedOptions.remove(tag);
                                  });
                                },
                                style: ButtonStyle(
                                  side: MaterialStateProperty.all(
                                    BorderSide(color: AppColor.primary, width: 1.0, style: BorderStyle.solid),
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      tag.text,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 15,
                                      ),
                                    ),
                                    const SizedBox(width: 4.0),
                                    const Icon(
                                      Icons.cancel,
                                      size: 14.0,
                                      color: Colors.white,
                                    )
                                  ],
                                ),
                              ),
                            );
                          },
                        ).toList(),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      if (_selectedOptions.length < (_options?.length ?? 0))
                        Padding(
                          padding: const EdgeInsets.only(bottom: 5.0),
                          child: Text(
                            L10n.of(context)!.tags,
                            style: const TextStyle(fontSize: 14),
                          ),
                        ),
                      if (_options != null && _options!.isNotEmpty)
                        Wrap(
                          children: [
                            for (var option in _options!)
                              if (!_selectedOptions.map((e) => e.text).contains(option.text))
                                SizedBox(
                                  height: 35.0,
                                  child: TagOptionButton(
                                    option: option,
                                    canSelect: _isOptionSelectable,
                                    onPressed: _optionOnPressed,
                                  ),
                                ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: SizedBox(
                  width: MediaQuery.of(context).size.width * 0.8,
                  child: FloatingActionButton.extended(
                    heroTag: null,
                    elevation: 0,
                    highlightElevation: 0,
                    backgroundColor: AppColor.primary.withOpacity(0.7),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                    onPressed: () {
                      if (widget.onSubmitted != null) {
                        widget.onSubmitted?.call(_selectedOptions);
                      }
                      Navigator.of(context).pop();
                    },
                    label: Text(
                      L10n.of(context)!.proceed,
                      style: const TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
