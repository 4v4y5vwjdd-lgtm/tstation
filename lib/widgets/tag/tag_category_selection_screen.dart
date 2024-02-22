import 'dart:async';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';

import '../../config/definition.dart';
import '../../enums/network_status.dart';
import '../../exceptions/no_internet_exception.dart';
import '../../l10n/l10n.dart';

import '../../models/category.dart';
import '../../models/tag.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/dialog.dart';
import '../../utils/network.dart';
import '../../utils/toast.dart';
import '../category/components/category_option.dart';
import '../category/components/category_option_button.dart';
import '../network_aware.dart';
import 'component/tag_option_button.dart';
import 'component/tag_selection_display.dart';

class TagCategorySelectionScreen extends StatefulWidget {
  const TagCategorySelectionScreen({
    super.key,
    this.initialOptions,
    this.onSubmitted,
    required this.tabIndex,
    required this.maxTags,
    required this.maxCategories,
  });

  /// Maximum amount of selection
  final int maxTags;
  final int maxCategories;
  final int tabIndex;
  final List<Object>? initialOptions;
  final void Function(List<Object> selectedOptions)? onSubmitted;

  @override
  State<TagCategorySelectionScreen> createState() => _TagCategorySelectionScreenState();
}

class _TagCategorySelectionScreenState extends State<TagCategorySelectionScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 2,
    vsync: this,
    initialIndex: widget.tabIndex,
  );
  late final PageController _pageController = PageController(
    initialPage: widget.tabIndex,
  );
  late int _currentPage = widget.tabIndex;
  final List<Object> _selectedOptions = [];
  List<MainCategory>? _categoryOptions;

  List<Tag>? _tagOptions;
  final GlobalKey _formKey = GlobalKey<FormState>();
  String? errorMsg;
  final _searchQueryController = TextEditingController();
  Timer? _debounce;
  String query = '';
  final int _debouncetime = 500;
  bool _selectable(Object selected, Type type) {
    if (type == CategoryOption) {
      return _selectedOptions.whereType<CategoryOption>().length < widget.maxCategories ||
          _selectedOptions.contains(selected);
    } else if (type == Tag) {
      return _selectedOptions.whereType<Tag>().length < widget.maxTags && !_selectedOptions.contains(selected);
    }
    return false;
  }

  void _onPressed(Object value) {
    setState(() {
      if (!_selectedOptions.contains(value)) {
        _selectedOptions.add(value);
      } else {
        _selectedOptions.remove(value);
      }
    });
  }

  void _onSearchChanged() {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(Duration(milliseconds: _debouncetime), () async {
      if (_searchQueryController.text != '') {
        _tagOptions = await Tag.search(_searchQueryController.text);
      } else {
        _tagOptions = _tagOptions;
      }
      setState(() {});
    });
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      _categoryOptions = await MainCategory.fetch(context);
      _tagOptions = await Tag.fetchDefault();
      setState(() {});
      if (context.mounted) context.loaderOverlay.hide();
    });
    _searchQueryController.addListener(_onSearchChanged);
    _tabController.addListener(() {
      if (_tabController.index != _currentPage) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 300),
          curve: Curves.ease,
        );
      }
    });
    _pageController.addListener(() {
      if (_pageController.page != _currentPage) {
        _tabController.animateTo(
          _currentPage,
          duration: const Duration(milliseconds: 300),
          curve: Curves.ease,
        );
      }
    });
    if (widget.initialOptions != null) {
      _selectedOptions.addAll(widget.initialOptions!);
    }

    super.initState();
  }

  @override
  void dispose() {
    _searchQueryController.removeListener(_onSearchChanged);
    _searchQueryController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      onWillPop: () async {
        // widget.onSubmitted?.call(_selectedTags);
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
          title: const Text(
            '選擇類別及標籤',
            style: TextStyle(fontSize: 18.0, color: Colors.white),
          ),
          centerTitle: true,
        ),
        body: Stack(
          children: [
            ScrollConfiguration(
              behavior: DisableScrollGlow(),
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    Container(
                      width: MediaQuery.of(context).size.width,
                      height: 40,
                      alignment: Alignment.center,
                      color: Colors.grey.shade100,
                      child: Theme(
                        data: ThemeData(
                          textTheme: Global.customTextTheme?.merge(
                            const TextTheme(
                              bodySmall: TextStyle(letterSpacing: -0.3),
                              bodyMedium: TextStyle(letterSpacing: -0.3),
                              bodyLarge: TextStyle(letterSpacing: -0.3),
                            ),
                          ),
                        ),
                        child: TabBar(
                          tabAlignment: TabAlignment.fill,
                          indicatorSize: TabBarIndicatorSize.tab,
                          labelPadding: EdgeInsets.zero,
                          onTap: (value) async {
                            setState(() {
                              _currentPage = value;
                              _pageController.animateToPage(
                                _currentPage,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.ease,
                              );
                            });
                          },
                          controller: _tabController,
                          indicatorColor: AppColor.secondary,
                          tabs: [
                            Tab(
                              child: Text(
                                L10n.of(context)!.category,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.paragraph,
                                ),
                                softWrap: false,
                                overflow: TextOverflow.fade,
                              ),
                            ),
                            Tab(
                              child: Text(
                                L10n.of(context)!.tags,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.paragraph,
                                ),
                                softWrap: false,
                                overflow: TextOverflow.fade,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    StreamProvider<NetworkStatus>(
                      create: (context) => NetworkStatusService.instance.networkStream,
                      initialData: NetworkStatus.online,
                      child: NetworkAware(
                        onlineChild: ExpandablePageView(
                          pageSnapping: true,
                          onPageChanged: (value) {
                            // For page snapping -> avoid animate to 2 tabs away from current page on 1 swipe
                            setState(() {
                              _currentPage = value;
                              _tabController.animateTo(
                                _currentPage,
                                duration: const Duration(
                                  milliseconds: 300,
                                ),
                              );
                            });
                          },
                          scrollBehavior: DisableScrollGlow(),
                          controller: _pageController,
                          children: [
                            Container(
                              height: MediaQuery.of(context).size.height * 0.9 - 45,
                              width: MediaQuery.of(context).size.width,
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: ListView(
                                padding: const EdgeInsets.only(
                                  bottom: 50.0,
                                ), // spacing for the floating button
                                children: [
                                  const SizedBox(
                                    height: 12,
                                  ),
                                  Text(
                                    L10n.of(context)!.maxCategory(widget.maxCategories),
                                    style: const TextStyle(
                                      color: Colors.black,
                                      fontSize: 13,
                                    ),
                                  ),
                                  for (MainCategory category in _categoryOptions ?? [])
                                    Wrap(
                                      children: [
                                        SizedBox(
                                          height: 35.0,
                                          child: CategoryOptionButton(
                                            option: CategoryOption.fromCategory(category),
                                            canSelect: _selectable,
                                            onPressed: _onPressed,
                                            isSelected: _selectedOptions
                                                .whereType<CategoryOption>()
                                                .where((e) => e.type == category.type)
                                                .where((e) => e.id == category.id)
                                                .isNotEmpty,
                                          ),
                                        ),
                                        for (SubCategory subcategory in category.subcategories ?? [])
                                          SizedBox(
                                            height: 35.0,
                                            child: CategoryOptionButton(
                                              option: CategoryOption.fromSubcategory(subcategory),
                                              canSelect: _selectable,
                                              onPressed: _onPressed,
                                              isSelected: _selectedOptions
                                                  .whereType<CategoryOption>()
                                                  .where((e) => e.type == subcategory.type)
                                                  .where((e) => e.id == subcategory.id)
                                                  .isNotEmpty,
                                            ),
                                          ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                            SizedBox(
                              height: MediaQuery.of(context).size.height * 0.9 - 45,
                              width: MediaQuery.of(context).size.width,
                              child: Padding(
                                padding: const EdgeInsets.all(12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      L10n.of(context)!.maxTags(widget.maxTags),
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
                                          hintText: L10n.of(context)!.searchTag,
                                          hintStyle: TextStyle(
                                            color: AppColor.paragraph,
                                          ),
                                          suffixIcon: _tagOptions != null && _tagOptions!.isEmpty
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
                                    if (_selectedOptions.isNotEmpty) ...[
                                      Padding(
                                        padding: const EdgeInsets.only(bottom: 5.0),
                                        child: Text(
                                          '${L10n.of(context)!.selectedTags} ${_selectedOptions.whereType<Tag>().length}/${widget.maxTags}',
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                      ),
                                      Wrap(
                                        children: _selectedOptions.whereType<Tag>().map(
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
                                    if (_selectedOptions.whereType<Tag>().length < (_tagOptions?.length ?? 0))
                                      Padding(
                                        padding: const EdgeInsets.only(bottom: 5.0),
                                        child: Text(
                                          L10n.of(context)!.tags,
                                          style: const TextStyle(fontSize: 14),
                                        ),
                                      ),
                                    if (_tagOptions != null && _tagOptions!.isNotEmpty)
                                      Wrap(
                                        children: [
                                          for (var option in _tagOptions!)
                                            if (!_selectedOptions
                                                .whereType<Tag>()
                                                .map((e) => e.text)
                                                .contains(option.text))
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
                            ),
                          ],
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
    );
  }
}
