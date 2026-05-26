import 'dart:io';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';

import '../../config/definition.dart';
import '../../enums/order_status.dart';
import '../../enums/sorting_order.dart';
import '../../l10n/l10n.dart';
import '../../models/address.dart';
import '../../models/zone_category.dart';
import '../../models/optional.dart';
import '../../models/search_query.dart';
import '../../models/tag.dart';
import '../../services/local_storage.dart';
import '../../screens/search/widgets/titled_range_slider.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/dialog.dart';
import '../../utils/market_search_history.dart';
import '../../utils/misc.dart';
import '../../utils/toast.dart';
import '../../widgets/keyword_box.dart';
import '../../widgets/zone_category_picker_sheet.dart';
import '../../widgets/place_search_box.dart';
import '../../widgets/tag/component/tag_form_field.dart';
import '../../widgets/toggle_formfield.dart';
import '../order/apis/mystery_api.dart';
import '../order/widgets/titled_form_field.dart';

import 'enums/distance_filter_option.dart';
import 'enums/sorting_option.dart';
import 'search_result_screen.dart';
import 'widgets/sorting_button_group.dart';

/// 接任務、買服務、玩盲盒、極速變現任務
enum SearchType { all, deal, service, mystery, speed, user }

class SearchScreen extends StatefulWidget {
  // Initial values
  final List<Tag>? tags;
  final Address? address;
  final double? radius;
  final dynamic keyword;
  final Map<SortingOption, SortingOrder>? sortingOptions;
  final SearchType? type;

  /// 打开搜索页时预选的专区（`categories.id`），与 [SearchQuery.dealCategoryId] 一致。
  final int? initialDealCategoryId;

  /// 再次进入筛选时恢复：价格区间（与 [SearchQuery.priceRange] 一致）。
  final RangeValues? initialPriceRange;

  /// 再次进入筛选时恢复：发单人性别 `title_id`（1 男 2 女）。
  final int? initialPublisherTitleId;

  /// 再次进入筛选时恢复：发单人年龄区间（与 [SearchQuery.publisherAgeRange] 一致）。
  final RangeValues? initialPublisherAgeRange;

  const SearchScreen(
      {super.key,
        this.tags,
        this.address,
        this.radius,
        this.keyword,
        this.sortingOptions,
        this.type,
        this.initialDealCategoryId,
        this.initialPriceRange,
        this.initialPublisherTitleId,
        this.initialPublisherAgeRange});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  /// 各大表单项之间的统一留白（较宽松）
  static const double _blockGap = 28;

  /// 区块标题与其下方控件之间的统一留白
  static const double _labelGap = 12;

  /// 范围滑块：标题行与轨道之间
  static const double _sliderTitleGap = 6;

  /// [RangeSlider] 自带底部触控留白，其后衔接下一区用较小间隙，避免「上窄下宽」
  static const double _afterSliderGap = 16;

  final TextEditingController _keywordContoller = TextEditingController();
  final FocusNode _keywordFocusNode = FocusNode();

  SearchType _selectedType = SearchType.deal; // 默认接任务；首页进入为 SearchType.all
  Map<SortingOption, SortingOrder> get _priceTimeSortingOptions {
    return Map.fromEntries(
      _query.sortingOptions!.entries
          .where((e) => e.key != SortingOption.distance),
    );
  }

  bool get _showsDealCategoryFilter =>
      _selectedType == SearchType.deal ||
          _selectedType == SearchType.service ||
          _selectedType == SearchType.all;

  bool get _showsSpeedFilter =>
      _selectedType == SearchType.deal || _selectedType == SearchType.all;

  final List<Tag> _tags = [];
  bool covered = false;
  final bodyKey = GlobalKey();
  final floatingButtonKey = GlobalKey();
  late SearchQuery _query;
  int? _publisherTitleId;
  RangeValues _publisherAgeRange = const RangeValues(0, 100);
  List<ZoneCategory> _zoneCategories = [];
  int? _dealCategoryFilter;
  bool _speedOnly = false;
  DistanceFilterOption _distanceFilter = DistanceFilterOption.none;

  bool get _showsDistanceFilter =>
      _selectedType == SearchType.deal ||
          _selectedType == SearchType.all ||
          _selectedType == SearchType.speed;

  bool get _isDefaultPublisherAgeRange =>
      _publisherAgeRange.start.round() == 0 &&
          _publisherAgeRange.end.round() == 100;

  void _updateSortingOption(SortingOption option, SortingOrder ordering) {
    for (SortingOption key in _query.sortingOptions!.keys) {
      _query.sortingOptions![key] =
      option == key ? ordering : SortingOrder.none;
    }
  }

  void _onSortChanged(SortingOption option, SortingOrder ordering) {
    setState(() {
      _updateSortingOption(option, ordering);
      if (ordering != SortingOrder.none) {
        _distanceFilter = DistanceFilterOption.none;
      }
    });
  }

  Future<void> _onDistanceFilterTap(DistanceFilterOption option) async {
    if (!(await _ensureLocationPermission())) return;
    setState(() {
      if (_distanceFilter == option) {
        _distanceFilter = DistanceFilterOption.none;
      } else {
        _distanceFilter = option;
        for (final key in _query.sortingOptions!.keys) {
          _query.sortingOptions![key] = SortingOrder.none;
        }
      }
    });
  }

  Future<bool> _ensureLocationPermission() async {
    if (Platform.isIOS) {
      if (!(await Geolocator.isLocationServiceEnabled())) {
        if (!mounted) return false;
        locationServiceDisabledDialog(context);
        return false;
      }
    }
    switch (await Geolocator.requestPermission()) {
      case LocationPermission.denied:
      case LocationPermission.deniedForever:
        if (mounted) AppToast.alert(L10n.of(context)!.locationDenied);
        return false;
      default:
        if (!(await Geolocator.isLocationServiceEnabled())) {
          if (!mounted) return false;
          locationServiceDisabledDialog(context);
          return false;
        }
    }
    return true;
  }

  @override
  void initState() {
    if (widget.type != null) _selectedType = widget.type!;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(Duration.zero, () {
        setState(() {
          covered = checkWidgetOverlap(bodyKey, floatingButtonKey);
        });
      });
    });
    Map<String, dynamic>? addressJson;
    final addr = widget.address;
    if (addr is PresetAddress) {
      addressJson = addr.toJson()..removeWhere((k, v) => v == null);
    }
    _publisherTitleId = widget.initialPublisherTitleId;
    _publisherAgeRange = widget.initialPublisherAgeRange ??
        const RangeValues(0, 100);
    final sorting = widget.sortingOptions != null
        ? Map<SortingOption, SortingOrder>.from(widget.sortingOptions!)
        : Map<SortingOption, SortingOrder>.fromIterable(
      SortingOption.values,
      value: (_) => SortingOrder.none,
    );
    _distanceFilter = DistanceFilterOption.none;
    if ((sorting[SortingOption.distance] ?? SortingOrder.none) !=
        SortingOrder.none) {
      _distanceFilter = DistanceFilterOption.nearest;
      sorting[SortingOption.distance] = SortingOrder.none;
    }
    _query = SearchQuery(
      radius: widget.radius ?? 0,
      sortingOptions: sorting,
      distanceFilter: _distanceFilter,
      priceRange: widget.initialPriceRange,
      publisherTitleId: widget.initialPublisherTitleId,
      publisherAgeRange: widget.initialPublisherAgeRange,
      address: addressJson,
    );
    _dealCategoryFilter = widget.initialDealCategoryId;
    MysteryApi.listCategories().then((list) {
      if (!mounted) return;
      setState(() => _zoneCategories = list);
    });
    super.initState();
  }

  @override
  void dispose() {
    _keywordContoller.dispose();
    _keywordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        elevation: 2,
        backgroundColor: AppColor.primary,
        foregroundColor: Colors.white,
        iconTheme: const IconThemeData(color: Colors.white),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, size: 20),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          L10n.of(context)!.search,
          style: const TextStyle(color: Colors.white, fontSize: 18),
        ),
        centerTitle: true,
      ),
      body:SafeArea(child:  Material(
        color: Theme.of(context).scaffoldBackgroundColor,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              key: bodyKey,
              child: ScrollConfiguration(
                behavior: DisableScrollGlow(),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(15, 15, 15, covered ? 100 : 15),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildSectionTitle(L10n.of(context)!.searchType),
                      SizedBox(height: _labelGap),
                      _buildTypeSelector(),
                      SizedBox(height: _blockGap),
                      const Divider(thickness: 1.1, height: 1),
                      SizedBox(height: _blockGap),
                      _buildSectionTitle(L10n.of(context)!.sorting),
                      SizedBox(height: _labelGap),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: SortingToggleButton(
                          values: _priceTimeSortingOptions,
                          onChanged: _onSortChanged,
                        ),
                      ),
                      if (_showsDistanceFilter) ...[
                        SizedBox(height: _blockGap),
                        _buildSectionTitle(L10n.of(context)!.distance),
                        SizedBox(height: _labelGap),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          alignment: WrapAlignment.start,
                          children: [
                            for (final option in const [
                              DistanceFilterOption.nearest,
                              DistanceFilterOption.m500,
                              DistanceFilterOption.m800,
                              DistanceFilterOption.km1,
                            ])
                              _publisherGenderButton(
                                label: option.label(context),
                                selected: _distanceFilter == option,
                                onTap: () => _onDistanceFilterTap(option),
                              ),
                          ],
                        ),
                      ],
                      SizedBox(height: _blockGap),
                      TitledTextFormField.nopad(
                        spacing: _labelGap,
                        title: Text(
                          L10n.of(context)!.keyword,
                          style: _sectionTitleStyle,
                        ),
                        field: SizedBox(
                          height: 40.0,
                          width: MediaQuery.of(context).size.width,
                          child: KeywordBox(
                            canClear: true,
                            initialValue: widget.keyword,
                            minListHeight: 40.0,
                            maxListHeight: 160,
                            focusNode: _keywordFocusNode,
                            textEditingController: _keywordContoller,
                            enableRecentSearch: true,
                            onSelected: (tag) =>
                            _keywordContoller.text = tag.text,
                          ),
                        ),
                      ),
                      SizedBox(height: _blockGap),
                      if (_showsSpeedFilter) ...[
                        _buildSpeedFilterSection(context),
                        SizedBox(height: _blockGap),
                      ],
                      if (_showsDealCategoryFilter) ...[
                        _buildSectionTitle(
                            L10n.of(context)!.searchDealCategoryFilter),
                        SizedBox(height: _labelGap),
                        _buildDealCategoryFilterField(),
                        SizedBox(height: _blockGap),
                      ],
                      if (!(_selectedType == SearchType.mystery)) ...[
                        TitledTextFormField.nopad(
                          spacing: _labelGap,
                          title: Text(
                            L10n.of(context)!.category,
                            style: _sectionTitleStyle,
                          ),
                          field: TagFormField(
                            initialValues: widget.tags,
                            canCreate: false,
                            capacity:
                            int.tryParse(Global.settings['tag_capacity']) ??
                                10,
                            boxHeight: 30,
                            onChanged: (value) {
                              setState(() {
                                _tags
                                  ..clear()
                                  ..addAll(value);
                              });
                            },
                            onDeleted: (value) {
                              setState(() {
                                _tags.removeWhere((e) => e == value);
                              });
                            },
                          ),
                        ),
                        SizedBox(height: _blockGap),
                      ],
                      TitledRangeSlider(
                        const RangeValues(0.0, 1000.0),
                        selectedValues: widget.initialPriceRange,
                        title: _selectedType == SearchType.deal
                            ? L10n.of(context)!.orderAmount
                            : L10n.of(context)!.price,
                        upperCap: 1000.0,
                        gapAfterTitle: _sliderTitleGap,
                        onChanged: (range) => _query =
                            _query.copyWith(priceRange: Optional(range)),
                      ),
                      SizedBox(height: _afterSliderGap),
                      _buildSectionTitle(L10n.of(context)!.gender),
                      SizedBox(height: _labelGap),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          _publisherGenderButton(
                            label: L10n.of(context)!.male,
                            selected: _publisherTitleId == 1,
                            onTap: () => setState(() {
                              _publisherTitleId =
                              _publisherTitleId == 1 ? null : 1;
                            }),
                          ),
                          _publisherGenderButton(
                            label: L10n.of(context)!.female,
                            selected: _publisherTitleId == 2,
                            onTap: () => setState(() {
                              _publisherTitleId =
                              _publisherTitleId == 2 ? null : 2;
                            }),
                          ),
                        ],
                      ),
                      SizedBox(height: _blockGap),
                      TitledRangeSlider(
                        const RangeValues(0, 100),
                        selectedValues: widget.initialPublisherAgeRange,
                        title: L10n.of(context)!.ageTitle,
                        upperCap: 100,
                        division: 100,
                        gapAfterTitle: _sliderTitleGap,
                        onChanged: (range) {
                          setState(() => _publisherAgeRange = range);
                        },
                      ),
                      if (_selectedType == SearchType.deal ||
                          _selectedType == SearchType.all) ...[
                        SizedBox(height: _afterSliderGap),
                        TitledTextFormField.nopad(
                          spacing: _labelGap,
                          title: Text(
                            L10n.of(context)!.area,
                            style: _sectionTitleStyle,
                          ),
                          field: SizedBox(
                            height: 40.0,
                            width: MediaQuery.of(context).size.width,
                            child: PlaceSearchBox(
                              minListHeight: 40.0,
                              maxListHeight: 160,
                              initialValue: widget.address,
                              type: PresetAddress,
                              onSelected: (address) {
                                _query = _query.copyWith(
                                  address: Optional(
                                    (address as PresetAddress).toJson()
                                      ..removeWhere((k, v) => v == null),
                                  ),
                                );
                              },
                              onCleared: () {
                                _query =
                                    _query.copyWith(address: Optional(null));
                              },
                            ),
                          ),
                        ),
                        SizedBox(height: _blockGap),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ToggleFormField(
                              title: Text.rich(
                                TextSpan(
                                  children: [
                                    TextSpan(
                                      text: L10n.of(context)!.specifyRange,
                                      style: _sectionTitleStyle,
                                    ),
                                    TextSpan(
                                      text:
                                      '\n${L10n.of(context)!.mapRangeSearch}',
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              initialValue: _query.radius! > 0 ||
                                  (widget.radius ?? 0) > 0,
                              onChanged: (value) {
                                _query = _query.copyWith(
                                    radius: Optional(value! ? 800.0 : 0.0));
                              },
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
            Positioned(
              key: floatingButtonKey,
              bottom: 35,
              child: SizedBox(
                width: MediaQuery.of(context).size.width * 0.9,
                child: FloatingActionButton.extended(
                  heroTag: null,
                  elevation: 0,
                  highlightElevation: 0,
                  backgroundColor: AppColor.primary.withOpacity(0.7),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(5)),
                  onPressed: () async {
                    if (_distanceFilter.requiresLocation &&
                        !(await Geolocator.isLocationServiceEnabled())) {
                      if (!context.mounted) return;
                      locationServiceDisabledDialog(context);
                      return;
                    }
                    if (!context.mounted) return;
                    final keyword = _keywordContoller.text.trim();
                    if (keyword.isNotEmpty) {
                      await MarketSearchHistory.addRecent(
                        GetIt.instance.get<LocalStorage>(),
                        keyword,
                      );
                    }
                    if (!context.mounted) return;
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) {
                          _query = _query.copyWith(
                            tags: Optional(_tags),
                            keyword: Optional(_keywordContoller.text),
                            status: Optional(OrderStatus.dealerApply),
                            publisherTitleId: Optional(_publisherTitleId),
                            publisherAgeRange: Optional(
                              _isDefaultPublisherAgeRange
                                  ? null
                                  : _publisherAgeRange,
                            ),
                            dealCategoryId: Optional(
                              _showsDealCategoryFilter
                                  ? _dealCategoryFilter
                                  : null,
                            ),
                            speedOnly: Optional(
                              _showsSpeedFilter && _speedOnly,
                            ),
                            distanceFilter: Optional(_distanceFilter),
                          );

                          return SearchResultScreen(
                            type: _selectedType,
                            query: _query,
                            onQueryChanged: (option, ordering) {
                              setState(() {
                                _updateSortingOption(option, ordering);
                              });
                            },
                            onTypeChanged: (newType) {
                              setState(() {
                                _selectedType = newType;
                              });
                            },
                          );
                        },
                      ),
                    );
                  },
                  label: Text(
                    L10n.of(context)!.search,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      )),
    );
  }

  Widget _buildTypeSelector() {
    final l10n = L10n.of(context)!;
    return Row(
      children: [
        _typeButton(SearchType.all, l10n.all),
        const SizedBox(width: 8),
        _typeButton(SearchType.deal, l10n.searchTypeAcceptTime),
        const SizedBox(width: 8),
        _typeButton(SearchType.service, l10n.searchTypeBuyTime),
        const SizedBox(width: 8),
        _typeButton(SearchType.mystery, l10n.playMystery),
      ],
    );
  }

  Widget _typeButton(SearchType type, String label) {
    bool isSelected = _selectedType == type;
    return Expanded(
      child: InkWell(
        onTap: () {
          if (isSelected) return;
          setState(() {
            _selectedType = type;

            if (type == SearchType.mystery) {
              _dealCategoryFilter = null;
            }

            if (!_showsDistanceFilter) {
              _distanceFilter = DistanceFilterOption.none;
            }
            if (_selectedType != SearchType.deal &&
                _selectedType != SearchType.all &&
                _selectedType != SearchType.speed) {
              _query.sortingOptions
                  ?.updateAll((key, value) => SortingOrder.none);
            }
            if (_selectedType == SearchType.service ||
                _selectedType == SearchType.mystery ||
                !_showsSpeedFilter) {
              _speedOnly = false;
            }
          });
        },
        child: Container(
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? AppColor.primary
                : AppColor.paragraph.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(5),
            border: Border.all(
              color: isSelected ? AppColor.primary : AppColor.paragraph,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColor.paragraph,
              fontSize: 13,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _publisherGenderButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return OutlinedButton(
      onPressed: onTap,
      style: ButtonStyle(
        side: WidgetStatePropertyAll(
          BorderSide(
              color: AppColor.primary, width: 1, style: BorderStyle.solid),
        ),
        backgroundColor: selected
            ? WidgetStatePropertyAll(AppColor.primary)
            : const WidgetStatePropertyAll(null),
        foregroundColor: selected
            ? const WidgetStatePropertyAll(Colors.white)
            : WidgetStatePropertyAll(AppColor.primary),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: const WidgetStatePropertyAll(Size(65, 35)),
        padding: WidgetStateProperty.all(EdgeInsets.zero),
      ),
      child: Text(label, style: const TextStyle(fontSize: 14)),
    );
  }

  String _dealCategoryFilterButtonLabel(L10n l10n) {
    if (_dealCategoryFilter == null) return l10n.haveNo;
    for (final c in _zoneCategories) {
      if (c.id == _dealCategoryFilter) return c.name;
    }
    return l10n.haveNo;
  }

  Future<void> _openDealCategoryPicker() async {
    if (_zoneCategories.isEmpty) return;
    final result = await showZoneCategoryPickerSheet(
      context: context,
      categories: _zoneCategories,
      selectedCategoryId: _dealCategoryFilter,
    );
    if (!mounted || result == null) return;
    if (result.categoryId == _dealCategoryFilter) return;
    setState(() => _dealCategoryFilter = result.categoryId);
  }

  Widget _buildSpeedFilterSection(BuildContext context) {
    final l10n = L10n.of(context)!;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.instantCash,
                style: _sectionTitleStyle,
              ),
              Text(
                l10n.homeFeatureInstantCashSubtitle,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.3,
                  color: AppColor.paragraph,
                ),
              ),
            ],
          ),
        ),
        Switch(
          value: _speedOnly,
          activeColor: AppColor.primary,
          onChanged: (value) {
            setState(() => _speedOnly = value);
          },
        ),
      ],
    );
  }

  Widget _buildDealCategoryFilterField() {
    final l10n = L10n.of(context)!;
    if (_zoneCategories.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Center(
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    return ZoneCategoryPickerButton(
      label: _dealCategoryFilterButtonLabel(l10n),
      hasZoneSelected: _dealCategoryFilter != null,
      onTap: _openDealCategoryPicker,
    );
  }

  TextStyle get _sectionTitleStyle => TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: AppColor.title,
    height: 1.25,
  );

  Widget _buildSectionTitle(String text) =>
      Text(text, style: _sectionTitleStyle);
}
