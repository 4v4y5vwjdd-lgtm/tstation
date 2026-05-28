import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:geolocator/geolocator.dart';

import '../../../config/definition.dart';
import '../../../enums/order_status.dart';
import '../../../enums/sorting_order.dart';
import '../../../l10n/l10n.dart';
import '../../../models/address.dart';
import '../../../models/optional.dart';
import '../../../models/search_query.dart';
import '../../../models/tag.dart';
import '../../../models/zone_category.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/dialog.dart';
import '../../../utils/toast.dart';
import '../../../widgets/place_search_box.dart';
import '../../../widgets/zone_category_picker_sheet.dart';
import '../../../widgets/tag/component/tag_form_field.dart';
import '../../order/apis/mystery_api.dart';
import '../enums/distance_filter_option.dart';
import '../enums/sorting_option.dart';
import '../enums/search_type.dart';
import 'search_distance_filter_section.dart';
import 'sorting_button_group.dart';
import 'titled_range_slider.dart';

class _FilterSection {
  const _FilterSection({
    required this.title,
    required this.child,
    this.hideContentTitle = false,
    this.hasSelection = false,
  });

  final String title;
  final Widget child;
  final bool hideContentTitle;
  /// 该分类下是否有非默认筛选（侧栏名称右侧红点）。
  final bool hasSelection;
}

class _RangePreset {
  const _RangePreset({required this.label, this.range});

  final String label;
  final RangeValues? range;
}

class SearchFilterPanel extends StatefulWidget {
  const SearchFilterPanel({
    super.key,
    required this.query,
    required this.searchType,
    this.initialTags,
    this.initialAddress,
    required this.onQueryChanged,
    this.onCollapse,
  });

  final SearchQuery query;
  final SearchType searchType;
  final List<Tag>? initialTags;
  final Address? initialAddress;
  final ValueChanged<SearchQuery> onQueryChanged;
  final VoidCallback? onCollapse;

  @override
  State<SearchFilterPanel> createState() => SearchFilterPanelState();
}

class SearchFilterPanelState extends State<SearchFilterPanel> {
  static const double _blockGap = 32;
  static const double _labelGap = 10;
  static const double _sliderTitleGap = 6;
  static const double _sidebarWidth = 92;
  static const double _panelHeightFactor = 0.58;
  static const Color _chipSelectedBg = Color(0xFFFFEBF0);
  static const Color _chipUnselectedBg = Color(0xFFF5F5F5);

  late SearchQuery _query;
  final List<Tag> _tags = [];
  int? _publisherTitleId;
  RangeValues _publisherAgeRange = const RangeValues(0, 100);
  List<ZoneCategory> _zoneCategories = [];
  int? _dealCategoryFilter;
  bool _speedOnly = false;
  DistanceFilterOption _distanceFilter = DistanceFilterOption.none;

  final ScrollController _contentScrollController = ScrollController();

  bool get _showsDistanceFilter =>
      widget.searchType == SearchType.deal ||
          widget.searchType == SearchType.all ||
          widget.searchType == SearchType.speed;

  final GlobalKey _scrollViewKey = GlobalKey();
  final List<GlobalKey> _sectionKeys = [];
  SearchType? _sectionKeysSearchType;
  int _activeSectionIndex = 0;
  bool _suppressScrollSync = false;

  /// 排序区仅价格、最新；距离在独立区块。
  Map<SortingOption, SortingOrder> get _priceTimeSortingOptions {
    return Map.fromEntries(
      _query.sortingOptions!.entries
          .where((e) => e.key != SortingOption.distance),
    );
  }

  bool get _isDefaultPublisherAgeRange =>
      _publisherAgeRange.start.round() == 0 &&
          _publisherAgeRange.end.round() == 100;

  static const Color _sectionActiveDot = Color(0xFFE53935);

  bool get _hasSortingSelection =>
      _priceTimeSortingOptions.values.any((o) => o != SortingOrder.none);

  bool get _hasZoneSelection => _dealCategoryFilter != null;

  bool get _hasTagsSelection => _tags.isNotEmpty;

  bool get _hasDistanceSelection =>
      _distanceFilter != DistanceFilterOption.none;

  bool get _hasAreaSelection =>
      _query.address != null && _query.address!.isNotEmpty;

  bool get _hasRangeSelection => (_query.radius ?? 0) > 0;

  bool get _hasPriceSelection => _query.priceRange != null;

  bool get _hasGenderSelection => _publisherTitleId != null;

  bool get _hasAgeSelection => !_isDefaultPublisherAgeRange;

  bool get _hasSpeedSelection => _speedOnly;

  /// 極速變現：全部/接任務可筛；王牌 Tab 在 promote 基础上可再收窄为极速单。
  bool get _showsSpeedFilter =>
      widget.searchType == SearchType.deal ||
          widget.searchType == SearchType.all ||
          widget.searchType == SearchType.speed;

  bool get _showsZoneSection =>
      widget.searchType == SearchType.deal ||
          widget.searchType == SearchType.service ||
          widget.searchType == SearchType.all ||
          widget.searchType == SearchType.speed;

  bool get _showsDealAreaAndRange =>
      widget.searchType == SearchType.deal ||
          widget.searchType == SearchType.speed ||
          widget.searchType == SearchType.all;

  /// 与 [_buildSections] 左侧顺序一致。
  int _expectedSectionCount() {
    var count = 1; // 排序
    if (_showsZoneSection) count++;
    if (widget.searchType != SearchType.mystery) count++; // 類別/標簽
    if (_showsDistanceFilter) count++;
    if (_showsDealAreaAndRange) count += 2; // 區域、任務範圍
    count += 3; // 價錢、性別、年齡
    if (_showsSpeedFilter) count++; // 極速變現
    return count;
  }

  void _rebuildSectionKeys() {
    final count = _expectedSectionCount();
    if (_sectionKeysSearchType == widget.searchType &&
        _sectionKeys.length == count) {
      return;
    }
    _sectionKeysSearchType = widget.searchType;
    _sectionKeys
      ..clear()
      ..addAll(
        List.generate(count, (_) => GlobalKey()),
      );
    if (_activeSectionIndex >= count) {
      _activeSectionIndex = count > 0 ? count - 1 : 0;
    }
  }

  @override
  void initState() {
    super.initState();
    _rebuildSectionKeys();
    _syncFromWidget();
    _contentScrollController.addListener(_onContentScrolled);
    MysteryApi.listCategories().then((list) {
      if (!mounted) return;
      setState(() => _zoneCategories = list);
    });
  }

  @override
  void dispose() {
    _contentScrollController.removeListener(_onContentScrolled);
    _contentScrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(SearchFilterPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.query != widget.query ||
        oldWidget.searchType != widget.searchType) {
      _syncFromWidget();
    }
    if (oldWidget.searchType != widget.searchType) {
      _rebuildSectionKeys();
    }
  }

  void _syncFromWidget() {
    _query = SearchQuery(
      sortingOptions: widget.query.sortingOptions != null
          ? Map<SortingOption, SortingOrder>.from(widget.query.sortingOptions!)
          : Map<SortingOption, SortingOrder>.fromIterable(
        SortingOption.values,
        value: (_) => SortingOrder.none,
      ),
      tags: widget.query.tags,
      priceRange: widget.query.priceRange,
      radius: widget.query.radius,
      keyword: widget.query.keyword,
      position: widget.query.position,
      status: widget.query.status,
      address: widget.query.address,
      publisherTitleId: widget.query.publisherTitleId,
      publisherAgeRange: widget.query.publisherAgeRange,
      dealCategoryId: widget.query.dealCategoryId,
      speedOnly: widget.query.speedOnly,
      distanceFilter: widget.query.distanceFilter,
    );
    _publisherTitleId = widget.query.publisherTitleId;
    _publisherAgeRange =
        widget.query.publisherAgeRange ?? const RangeValues(0, 100);
    _dealCategoryFilter = widget.query.dealCategoryId;
    _speedOnly = widget.query.speedOnly;
    _distanceFilter = widget.query.distanceFilter;
    if (_distanceFilter == DistanceFilterOption.none &&
        (widget.query.sortingOptions?[SortingOption.distance] ?? SortingOrder.none) !=
            SortingOrder.none) {
      _distanceFilter = DistanceFilterOption.nearest;
    }
    _tags
      ..clear()
      ..addAll(widget.initialTags ?? widget.query.tags ?? []);
  }

  void resetFilters() {
    setState(() {
      _query = SearchQuery(
        sortingOptions: Map<SortingOption, SortingOrder>.fromIterable(
          SortingOption.values,
          value: (_) => SortingOrder.none,
        ),
        keyword: _query.keyword,
        status: OrderStatus.dealerApply,
      );
      _tags.clear();
      _publisherTitleId = null;
      _publisherAgeRange = const RangeValues(0, 100);
      _dealCategoryFilter = null;
      _speedOnly = false;
      _distanceFilter = DistanceFilterOption.none;
      _activeSectionIndex = 0;
    });
    _emit();
    if (_contentScrollController.hasClients) {
      _contentScrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    }
  }

  void _updateSortingOption(SortingOption option, SortingOrder ordering) {
    for (final key in _query.sortingOptions!.keys) {
      _query.sortingOptions![key] =
      option == key ? ordering : SortingOrder.none;
    }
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

  void _onSortChanged(SortingOption option, SortingOrder ordering) {
    setState(() {
      _updateSortingOption(option, ordering);
      if (ordering != SortingOrder.none) {
        _distanceFilter = DistanceFilterOption.none;
      }
    });
    _emit();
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
    _emit();
  }

  /// 将面板内筛选条件写回父级（确定、切换 Tab 时调用）。
  void commitToParent() => _emit();

  /// 父级 Tab 切换时同步本地状态并写回（如离开「全部」需清除極速變現）。
  void onSearchTypeChanged(SearchType type) {
    if (type == SearchType.service || type == SearchType.mystery) {
      _speedOnly = false;
    }
    _emitForSearchType(type);
  }

  void _emit() => _emitForSearchType(widget.searchType);

  void _emitForSearchType(SearchType type) {
    final showsZone = type == SearchType.deal ||
        type == SearchType.service ||
        type == SearchType.all ||
        type == SearchType.speed;
    widget.onQueryChanged(
      _query.copyWith(
        sortingOptions: Optional(
          Map<SortingOption, SortingOrder>.from(_query.sortingOptions!),
        ),
        priceRange: Optional(_query.priceRange),
        radius: Optional(
          type == SearchType.deal ||
              type == SearchType.all ||
              type == SearchType.speed
              ? _query.radius
              : 0,
        ),
        address: Optional(_query.address),
        tags: Optional(List<Tag>.from(_tags)),
        publisherTitleId: Optional(_publisherTitleId),
        publisherAgeRange: Optional(
          _isDefaultPublisherAgeRange ? null : _publisherAgeRange,
        ),
        dealCategoryId: Optional(showsZone ? _dealCategoryFilter : null),
        speedOnly: Optional(_showsSpeedFilter && _speedOnly),
        promoteOnly: type == SearchType.speed
            ? Optional(true)
            : (type == SearchType.service || type == SearchType.mystery
            ? Optional(false)
            : null),
        distanceFilter: Optional(
          type == SearchType.deal ||
              type == SearchType.all ||
              type == SearchType.speed
              ? _distanceFilter
              : DistanceFilterOption.none,
        ),
      ),
    );
  }

  List<_FilterSection> _buildSections(L10n l10n) {
    final sections = <_FilterSection>[
      _FilterSection(
        title: l10n.sorting,
        hasSelection: _hasSortingSelection,
        child: _sortingSection(),
      ),
    ];

    if (_showsZoneSection) {
      sections.add(
        _FilterSection(
          title: l10n.searchDealCategoryFilter,
          hasSelection: _hasZoneSelection,
          child: _zoneCategorySection(),
        ),
      );
    }

    if (widget.searchType != SearchType.mystery) {
      sections.add(
        _FilterSection(
          title: l10n.categoryAndTags,
          hasSelection: _hasTagsSelection,
          child: TagFormField(
            initialValues: _tags,
            canCreate: false,
            capacity:
            int.tryParse(Global.settings['tag_capacity']) ?? 10,
            boxHeight: 30,
            onChanged: (value) {
              setState(() {
                _tags
                  ..clear()
                  ..addAll(value);
              });
              _emit();
            },
            onDeleted: (value) {
              setState(() => _tags.removeWhere((e) => e == value));
              _emit();
            },
          ),
        ),
      );
    }

    if (_showsDistanceFilter) {
      sections.add(
        _FilterSection(
          title: l10n.distance,
          hasSelection: _hasDistanceSelection,
          child: SearchDistanceFilterSection(
            selected: _distanceFilter,
            onTap: _onDistanceFilterTap,
          ),
        ),
      );
    }

    if (_showsDealAreaAndRange) {
      sections.add(
        _FilterSection(
          title: l10n.area,
          hasSelection: _hasAreaSelection,
          child: _dealAreaSection(l10n),
        ),
      );
      sections.add(
        _FilterSection(
          title: l10n.filterRange,
          hideContentTitle: true,
          hasSelection: _hasRangeSelection,
          child: _dealRangeFilterSection(l10n),
        ),
      );
    }

    sections.add(
      _FilterSection(
        title: l10n.price,
        hasSelection: _hasPriceSelection,
        child: _priceSection(l10n),
      ),
    );

    sections.add(
      _FilterSection(
        title: l10n.gender,
        hasSelection: _hasGenderSelection,
        child: _genderChips(l10n),
      ),
    );

    sections.add(
      _FilterSection(
        title: l10n.ageTitle,
        hasSelection: _hasAgeSelection,
        child: _ageSection(l10n),
      ),
    );

    if (_showsSpeedFilter) {
      sections.add(
        _FilterSection(
          title: l10n.instantCash,
          hideContentTitle: true,
          hasSelection: _hasSpeedSelection,
          child: _speedFilterSection(l10n),
        ),
      );
    }

    return sections;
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
    _emit();
  }

  Widget _zoneCategorySection() {
    final l10n = L10n.of(context)!;
    if (_zoneCategories.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.symmetric(vertical: 12),
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ),
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: ZoneCategoryPickerButton(
        label: _dealCategoryFilterButtonLabel(l10n),
        hasZoneSelected: _dealCategoryFilter != null,
        onTap: _openDealCategoryPicker,
      ),
    );
  }

  /// 不展示「不限」chip；[SearchQuery.priceRange] 为 null 即不限。再次点击已选 chip 可取消。
  List<_RangePreset> _pricePresets() => [
    const _RangePreset(label: '100-300', range: RangeValues(100, 300)),
    const _RangePreset(label: '300-500', range: RangeValues(300, 500)),
    const _RangePreset(label: '500-1000', range: RangeValues(500, 1000)),
    const _RangePreset(label: '1000+', range: RangeValues(1000, 1000)),
  ];

  List<_RangePreset> _agePresets() => [
    const _RangePreset(label: '18-27', range: RangeValues(18, 27)),
    const _RangePreset(label: '28-37', range: RangeValues(28, 37)),
    const _RangePreset(label: '38-47', range: RangeValues(38, 47)),
    const _RangePreset(label: '48-57', range: RangeValues(48, 57)),
    const _RangePreset(label: '58-65', range: RangeValues(58, 65)),
    const _RangePreset(label: '65+', range: RangeValues(65, 100)),
  ];

  bool _rangesEqual(RangeValues? a, RangeValues? b) {
    if (a == null && b == null) return true;
    if (a == null || b == null) return false;
    return a.start.round() == b.start.round() &&
        a.end.round() == b.end.round();
  }

  bool _isRangePresetSelected(_RangePreset preset, RangeValues? current) {
    if (preset.range == null) return current == null;
    return _rangesEqual(preset.range, current);
  }

  bool _isAgePresetSelected(_RangePreset preset) =>
      _rangesEqual(preset.range, _publisherAgeRange);

  Widget _rangePresetChips({
    required List<_RangePreset> presets,
    required bool Function(_RangePreset preset) isSelected,
    required ValueChanged<RangeValues?> onSelected,
    int columns = 3,
    /// 再次点击已选 chip 时传 null，用于年龄等「不选即不限」场景。
    bool toggleOffWhenReselected = false,
  }) {
    return _chipGrid(
      columns: columns,
      children: [
        for (final preset in presets)
          _chipButton(
            label: preset.label,
            selected: isSelected(preset),
            onTap: () {
              if (toggleOffWhenReselected && isSelected(preset)) {
                onSelected(null);
              } else {
                onSelected(preset.range);
              }
            },
            compact: true,
          ),
      ],
    );
  }

  Widget _priceSection(L10n l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _rangePresetChips(
          presets: _pricePresets(),
          columns: 2,
          toggleOffWhenReselected: true,
          isSelected: (p) => _isRangePresetSelected(p, _query.priceRange),
          onSelected: (range) {
            setState(() {
              _query = _query.copyWith(priceRange: Optional(range));
            });
            _emit();
          },
        ),
        const SizedBox(height: 12),
        TitledRangeSlider(
          const RangeValues(0.0, 1000.0),
          selectedValues: _query.priceRange,
          title: null,
          upperCap: 1000.0,
          gapAfterTitle: _sliderTitleGap,
          onChanged: (range) {
            setState(() {
              _query = _query.copyWith(priceRange: Optional(range));
            });
            _emit();
          },
        ),
      ],
    );
  }

  Widget _ageSection(L10n l10n) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _rangePresetChips(
          presets: _agePresets(),
          isSelected: _isAgePresetSelected,
          toggleOffWhenReselected: true,
          onSelected: (range) {
            setState(() {
              _publisherAgeRange =
                  range ?? const RangeValues(0, 100);
            });
            _emit();
          },
        ),
        const SizedBox(height: 12),
        TitledRangeSlider(
          const RangeValues(0, 100),
          selectedValues:
          _isDefaultPublisherAgeRange ? null : _publisherAgeRange,
          title: null,
          upperCap: 100,
          gapAfterTitle: _sliderTitleGap,
          onChanged: (range) {
            setState(() => _publisherAgeRange = range);
            _emit();
          },
        ),
      ],
    );
  }

  Widget _sortingSection() {
    return Align(
      alignment: Alignment.centerLeft,
      child: SortingToggleButton(
        values: _priceTimeSortingOptions,
        onChanged: _onSortChanged,
      ),
    );
  }

  Widget _speedFilterSection(L10n l10n) {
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
            _emit();
          },
        ),
      ],
    );
  }

  Widget _genderChips(L10n l10n) {
    return _chipGrid(
      children: [
        _chipButton(
          label: l10n.male,
          selected: _publisherTitleId == 1,
          onTap: () {
            setState(() {
              _publisherTitleId = _publisherTitleId == 1 ? null : 1;
            });
            _emit();
          },
        ),
        _chipButton(
          label: l10n.female,
          selected: _publisherTitleId == 2,
          onTap: () {
            setState(() {
              _publisherTitleId = _publisherTitleId == 2 ? null : 2;
            });
            _emit();
          },
        ),
      ],
    );
  }

  Widget _dealAreaSection(L10n l10n) {
    return SizedBox(
      height: 40,
      width: double.infinity,
      child: PlaceSearchBox(
        minListHeight: 40,
        maxListHeight: 160,
        initialValue: widget.initialAddress,
        type: PresetAddress,
        onSelected: (address) {
          setState(() {
            _query = _query.copyWith(
              address: Optional(
                (address as PresetAddress).toJson()
                  ..removeWhere((k, v) => v == null),
              ),
            );
          });
          _emit();
        },
        onCleared: () {
          setState(() {
            _query = _query.copyWith(address: Optional(null));
          });
          _emit();
        },
      ),
    );
  }

  /// 仅展示开启了 800 米指定接单范围的任务单（address.radius > 0）。
  Widget _dealRangeFilterSection(L10n l10n) {
    final enabled = (_query.radius ?? 0) > 0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                l10n.filterRange,
                style: _sectionTitleStyle,
              ),
              Text(
                l10n.mapRangeSearch,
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
          value: enabled,
          activeColor: AppColor.primary,
          onChanged: (value) {
            setState(() {
              _query = _query.copyWith(
                radius: Optional(value ? 800.0 : 0.0),
              );
            });
            _emit();
          },
        ),
      ],
    );
  }

  /// 将对应区块标题滚到右侧可视区顶部；底部区块靠列表末尾留白留出可滚空间。
  void _scrollToSection(int index) {
    if (index < 0 || index >= _sectionKeys.length) return;
    setState(() => _activeSectionIndex = index);
    _suppressScrollSync = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_contentScrollController.hasClients) {
        _suppressScrollSync = false;
        return;
      }
      final renderObject = _sectionKeys[index].currentContext?.findRenderObject();
      if (renderObject == null || !renderObject.attached) {
        _suppressScrollSync = false;
        return;
      }
      final viewport = RenderAbstractViewport.of(renderObject);
      final target = viewport
          .getOffsetToReveal(renderObject, 0.0)
          .offset
          .clamp(0.0, _contentScrollController.position.maxScrollExtent);
      _contentScrollController
          .animateTo(
        target,
        duration: const Duration(milliseconds: 280),
        curve: Curves.easeOutCubic,
      )
          .whenComplete(() {
        Future<void>.delayed(const Duration(milliseconds: 100), () {
          if (mounted) _suppressScrollSync = false;
        });
      });
    });
  }

  void _onContentScrolled() {
    if (_suppressScrollSync || !_contentScrollController.hasClients) return;

    final viewportBox =
    _scrollViewKey.currentContext?.findRenderObject() as RenderBox?;
    if (viewportBox == null) return;

    final viewportTop = viewportBox.localToGlobal(Offset.zero).dy + 8;
    var active = 0;
    for (var i = 0; i < _sectionKeys.length; i++) {
      final box =
      _sectionKeys[i].currentContext?.findRenderObject() as RenderBox?;
      if (box == null) continue;
      final sectionTop = box.localToGlobal(Offset.zero).dy;
      if (sectionTop <= viewportTop + 4) {
        active = i;
      }
    }

    if (active != _activeSectionIndex) {
      setState(() => _activeSectionIndex = active);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;
    final sections = _buildSections(l10n);

    return Material(
      color: Colors.white,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.sizeOf(context).height * _panelHeightFactor,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildSidebar(sections),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      // 底部留白 = 可视高度，最后几项才能把标题滚到顶部（否则顶到 maxScrollExtent 就停住）
                      final bottomSpacer = constraints.maxHeight;
                      return ScrollConfiguration(
                        behavior: DisableScrollGlow(),
                        child: SingleChildScrollView(
                          key: _scrollViewKey,
                          controller: _contentScrollController,
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              for (var i = 0; i < sections.length; i++) ...[
                                if (i > 0) const SizedBox(height: _blockGap),
                                _buildContentSection(
                                  index: i,
                                  title: sections[i].title,
                                  hideContentTitle:
                                  sections[i].hideContentTitle,
                                  child: sections[i].child,
                                ),
                              ],
                              SizedBox(height: bottomSpacer),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          _buildBottomBar(l10n),
        ],
      ),
    );
  }

  Widget _buildSidebar(List<_FilterSection> sections) {
    return ColoredBox(
      color: const Color(0xFFF5F5F5),
      child: SizedBox(
        width: _sidebarWidth,
        child: ScrollConfiguration(
          behavior: DisableScrollGlow(),
          child: ListView.builder(
            padding: const EdgeInsets.only(bottom: 4),
            itemCount: sections.length,
            itemBuilder: (context, index) {
              final selected = _activeSectionIndex == index;
              return Material(
                color: selected ? Colors.white : Colors.transparent,
                child: InkWell(
                  onTap: () => _scrollToSection(index),
                  child: Container(
                    decoration: selected
                        ? BoxDecoration(
                      border: Border(
                        left: BorderSide(
                          color: AppColor.secondary,
                          width: 3,
                        ),
                      ),
                    )
                        : null,
                    padding: EdgeInsets.fromLTRB(
                      10,
                      index == 0 ? 12 : 14,
                      8,
                      14,
                    ),
                    alignment: Alignment.centerLeft,
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            sections[index].title,
                            style: TextStyle(
                              fontSize: 13,
                              height: 1.25,
                              fontWeight: selected
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              color: selected
                                  ? AppColor.title
                                  : AppColor.paragraph,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        if (sections[index].hasSelection)
                          Padding(
                            padding: const EdgeInsets.only(left: 2),
                            child: Container(
                              width: 6,
                              height: 6,
                              decoration: const BoxDecoration(
                                color: _sectionActiveDot,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildContentSection({
    required int index,
    required String title,
    required Widget child,
    bool hideContentTitle = false,
  }) {
    final sectionKey =
    index < _sectionKeys.length ? _sectionKeys[index] : null;
    return Column(
      key: sectionKey,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (!hideContentTitle) ...[
          _sectionTitle(title),
          const SizedBox(height: _labelGap),
        ],
        child,
      ],
    );
  }

  Widget _buildBottomBar(L10n l10n) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: resetFilters,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColor.paragraph,
                padding: const EdgeInsets.symmetric(vertical: 12),
                side: const BorderSide(color: Color(0xFFDDDDDD)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
              child: Text(l10n.searchFilterReset),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: FilledButton(
              onPressed: () {
                commitToParent();
                widget.onCollapse?.call();
              },
              style: FilledButton.styleFrom(
                backgroundColor: AppColor.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(22),
                ),
              ),
              child: Text(l10n.confirm),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) =>
      Text(text, style: _sectionTitleStyle);

  TextStyle get _sectionTitleStyle => TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColor.title,
  );

  Widget _chipGrid({
    required List<Widget> children,
    int columns = 3,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 8.0;
        final cellWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final child in children)
              SizedBox(width: cellWidth, child: child),
          ],
        );
      },
    );
  }

  Widget _chipButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    bool compact = false,
  }) {
    final textStyle = TextStyle(
      fontSize: compact ? 12 : 13,
      height: 1.1,
      color: selected ? AppColor.title : AppColor.paragraph,
      fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
    );
    return Material(
      color: selected ? _chipSelectedBg : _chipUnselectedBg,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: double.infinity,
          height: compact ? 36 : null,
          alignment: Alignment.center,
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 4 : 8,
            vertical: compact ? 0 : 10,
          ),
          child: compact
              ? FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              softWrap: false,
              style: textStyle,
            ),
          )
              : Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: textStyle,
          ),
        ),
      ),
    );
  }

}
