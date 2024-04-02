import 'dart:async';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';

import '../../enums/network_status.dart';
import '../../exceptions/no_internet_exception.dart';
import '../../l10n/l10n.dart';

import '../../models/tag.dart';
import '../../models/user.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/dialog.dart';
import '../../utils/network.dart';
import '../../utils/toast.dart';
import '../navigation.dart';
import '../network_aware.dart';
import 'component/tag_option_button.dart';
import 'component/tag_selection_display.dart';

class TagSelectionScreen extends StatefulWidget {
  const TagSelectionScreen({
    super.key,
    this.initialOptions,
    this.onSubmitted,
    required this.capacity,
    this.canCreate = true,
    this.title,
    this.description,
    this.canSkip = false,
  });

  /// Maximum amount of selection
  final int capacity;
  final List<Tag>? initialOptions;
  final String? title;
  final String? description;
  final void Function(List<Tag> selectedOptions)? onSubmitted;
  final bool canCreate;
  final bool canSkip;

  @override
  State<TagSelectionScreen> createState() => _TagSelectionScreenState();
}

class _TagSelectionScreenState extends State<TagSelectionScreen> {
  final GlobalKey _formKey = GlobalKey<FormState>();

  List<Tag>? _currentOptions;
  List<Tag>? _defaultOptions;
  final List<Tag> _selectedOptions = [];

  String? errorMsg;
  final _searchTagController = TextEditingController();

  String query = '';
  Timer? _debounce;
  final int _debouncetime = 500;

  bool _selectable(Tag selected) {
    return _selectedOptions.length < widget.capacity && !_selectedOptions.contains(selected);
  }

  void _onPressed(Tag value) {
    setState(() {
      if (!_selectedOptions.contains(value)) {
        _searchTagController.clear();
        _selectedOptions.add(value);
      } else {
        _selectedOptions.remove(value);
      }
    });
  }

  /// Fetch suggestions when user finish typing
  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(Duration(milliseconds: _debouncetime), () async {
      if (_searchTagController.text != '') {
        _currentOptions = await Tag.search(_searchTagController.text);
      } else {
        _currentOptions = _defaultOptions;
      }
      setState(() {});
    });
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      _defaultOptions = await Tag.fetchDefault();
      _currentOptions = _defaultOptions;
      setState(() {});
      if (mounted) context.loaderOverlay.hide();
    });
    _searchTagController.addListener(_onSearchChanged);
    if (widget.initialOptions != null) {
      _selectedOptions.addAll(widget.initialOptions!);
    }

    super.initState();
  }

  @override
  void dispose() {
    _searchTagController.removeListener(_onSearchChanged);
    _searchTagController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      onWillPop: () async => !widget.canSkip,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primary,
          elevation: 0.0,
          leading: IconButton(
            icon: Icon(
              Icons.arrow_back_ios,
              color: !widget.canSkip ? Colors.white : Colors.transparent,
            ),
            onPressed: !widget.canSkip ? () => Navigator.of(context).pop() : null,
            style: const ButtonStyle(
              splashFactory: NoSplash.splashFactory,
            ),
          ),
          title: Text(
            widget.title ?? L10n.of(context)!.selectTagOrCategory,
            style: const TextStyle(fontSize: 18.0, color: Colors.white),
          ),
          centerTitle: true,
          actions: [
            if (widget.canSkip)
              TextButton(
                onPressed: () async {
                  await GetIt.instance.get<User>().fetchUserData(context).then((_) {
                    Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(
                        builder: (context) {
                          return const DealAppLayout(index: 4);
                        },
                      ),
                      (route) => false,
                    );
                  });
                },
                child: Text(
                  L10n.of(context)!.skip,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
          ],
        ),
        body: Stack(
          children: [
            ScrollConfiguration(
              behavior: DisableScrollGlow(),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    StreamProvider<NetworkStatus>(
                      create: (context) => NetworkStatusService.instance.networkStream,
                      initialData: NetworkStatus.online,
                      child: NetworkAware(
                        onlineChild: Padding(
                          padding: const EdgeInsets.all(12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                widget.description ?? L10n.of(context)!.maxTags(widget.capacity),
                                style: TextStyle(
                                  color: AppColor.title,
                                  fontSize: 13,
                                ),
                              ),
                              const SizedBox(
                                height: 10,
                              ),
                              Form(
                                key: _formKey,
                                child: TextFormField(
                                  maxLength: 10,
                                  controller: _searchTagController,
                                  onChanged: (value) {
                                    setState(() {
                                      errorMsg = null;
                                    });
                                  },
                                  validator: (value) {
                                    if (value!.contains(
                                      RegExp(
                                          r'(\u00a9|\u00ae|[\u2000-\u3300]|\ud83c[\ud000-\udfff]|\ud83d[\ud000-\udfff]|\ud83e[\ud000-\udfff])'),
                                    )) {
                                      return L10n.of(context)!.tagNoEmoji;
                                    }
                                    return null;
                                  },
                                  inputFormatters: [
                                    FilteringTextInputFormatter.allow(
                                      RegExp(r'^[\p{L}\p{N}]+$', unicode: true),
                                      replacementString: _searchTagController.text,
                                    ),
                                  ],
                                  decoration: InputDecoration(
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    contentPadding: const EdgeInsets.only(
                                      left: 12,
                                    ),
                                    errorText: errorMsg,
                                    hintText: L10n.of(context)!.searchTag,
                                    hintStyle: TextStyle(
                                      color: AppColor.paragraph,
                                    ),
                                    counterText: '${_searchTagController.text.length} / 10',
                                    counterStyle: TextStyle(
                                      color: AppColor.paragraph,
                                    ),
                                    suffixIcon: !(_currentOptions?.length == 1 &&
                                                _searchTagController.text == _currentOptions?.first.text) &&
                                            widget.canCreate &&
                                            _searchTagController.text.isNotEmpty &&
                                            _searchTagController.text.length > 1 &&
                                            _selectedOptions.where((e) => e.text == _searchTagController.text).isEmpty
                                        ? Container(
                                            margin: const EdgeInsets.all(10),
                                            child: TextButton(
                                              onPressed: () async {
                                                if (!(_formKey.currentState as FormState).validate()) {
                                                  return;
                                                }
                                                if (_selectedOptions.length >= widget.capacity) {
                                                  AppToast.warn(L10n.of(context)!.maxTagsException);
                                                  return;
                                                }
                                                try {
                                                  var res = await Api().post(
                                                    path: '/api/tag',
                                                    payload: {
                                                      'tag': _searchTagController.text,
                                                    },
                                                  );
                                                  if (!(res?.success ?? false)) {
                                                    setState(() {
                                                      errorMsg = res?.message;
                                                    });
                                                  } else {
                                                    setState(() {
                                                      _selectedOptions.add(
                                                        Tag(
                                                          text: _searchTagController.text,
                                                        ),
                                                      );
                                                    });
                                                    _searchTagController.clear();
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
                              if (_selectedOptions.isNotEmpty) ...[
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 5.0),
                                  child: Text(
                                    '${L10n.of(context)!.selectedTags} ${_selectedOptions.length}/${widget.capacity}',
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColor.title,
                                    ),
                                  ),
                                ),
                                Wrap(
                                  children: _selectedOptions.map(
                                    (Tag tag) {
                                      return TagSelectionDisplay(
                                        tag: tag,
                                        onPressed: (tag) {
                                          setState(() {
                                            _selectedOptions.remove(tag);
                                          });
                                        },
                                      );
                                    },
                                  ).toList(),
                                ),
                                const SizedBox(
                                  height: 10,
                                ),
                              ],
                              if (_selectedOptions.length < (_currentOptions?.length ?? 0))
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 5.0),
                                  child: Text(
                                    L10n.of(context)!.tags,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColor.title,
                                    ),
                                  ),
                                ),
                              if (_currentOptions != null && _currentOptions!.isNotEmpty)
                                Wrap(
                                  children: [
                                    for (var option in _currentOptions!)
                                      if (!_selectedOptions.whereType<Tag>().map((e) => e.text).contains(option.text))
                                        Container(
                                          margin: const EdgeInsets.only(right: 5),
                                          height: 35.0,
                                          child: TagOptionButton(
                                            option: option,
                                            canSelect: _selectable,
                                            onPressed: _onPressed,
                                          ),
                                        ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                        offlineChild: Container(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                width: MediaQuery.of(context).size.width * 0.8,
                margin: const EdgeInsets.only(bottom: 12),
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
    );
  }
}
