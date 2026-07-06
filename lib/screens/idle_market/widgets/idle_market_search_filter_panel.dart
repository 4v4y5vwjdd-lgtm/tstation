import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../../../enums/sorting_order.dart';
import '../../../l10n/l10n.dart';
import '../../../models/idle/product_category_node.dart';
import '../../../services/api.dart';
import '../../../styles/color.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../widgets/sorting_option_button.dart';
import '../../../widgets/zone_category_picker_sheet.dart';
import '../../idle_goods_screen/widget/product_category_picker_sheet.dart';

class IdleMarketSearchFilterValues {
  const IdleMarketSearchFilterValues({
    this.sortPrice = SortingOrder.none,
    this.sortTime = SortingOrder.none,
    this.categoryId,
    this.categoryLabel,
    this.sellerKycVerified,
    this.conditions = const {},
  });

  final SortingOrder sortPrice;
  final SortingOrder sortTime;
  final int? categoryId;
  final String? categoryLabel;
  final bool? sellerKycVerified;
  final Set<int> conditions;

  bool get hasActiveFilters =>
      sortPrice != SortingOrder.none ||
          sortTime != SortingOrder.none ||
          categoryId != null ||
          sellerKycVerified != null ||
          conditions.isNotEmpty;
}

class _IdleProductConditionOption {
  const _IdleProductConditionOption({
    required this.id,
    required this.label,
  });

  final int id;
  final String label;

  factory _IdleProductConditionOption.fromJson(Map<String, dynamic> json) {
    return _IdleProductConditionOption(
      id: (json['id'] as num?)?.toInt() ?? 0,
      label: json['label']?.toString() ?? '',
    );
  }
}

class _FilterSection {
  const _FilterSection({
    required this.title,
    required this.child,
    this.hasSelection = false,
  });

  final String title;
  final Widget child;
  final bool hasSelection;
}

/// 闲置物品搜索结果 — 筛选面板（排序 / 分类 / 实名 / 物品状况）。
class IdleMarketSearchFilterPanel extends StatefulWidget {
  const IdleMarketSearchFilterPanel({
    super.key,
    required this.filters,
    required this.onConfirm,
  });

  final IdleMarketSearchFilterValues filters;
  final ValueChanged<IdleMarketSearchFilterValues> onConfirm;

  @override
  State<IdleMarketSearchFilterPanel> createState() =>
      IdleMarketSearchFilterPanelState();
}

class IdleMarketSearchFilterPanelState extends State<IdleMarketSearchFilterPanel> {
  static const double _blockGap = 32;
  static const double _labelGap = 10;
  static const double _sidebarWidth = 92;
  static const double _panelHeightFactor = 0.58;
  static const Color _chipSelectedBg = Color(0xFFFFEBF0);
  static const Color _chipUnselectedBg = Color(0xFFF5F5F5);
  static const Color _sectionActiveDot = Color(0xFFE53935);

  late SortingOrder _pendingSortPrice;
  late SortingOrder _pendingSortTime;
  int? _pendingCategoryId;
  String? _pendingCategoryLabel;
  bool? _pendingSellerKycVerified;
  late Set<int> _pendingConditions;
  List<ProductCategoryNode> _categories = [];
  bool _loadingCategories = true;
  List<_IdleProductConditionOption> _conditionOptions = [];
  bool _loadingConditions = true;

  final ScrollController _contentScrollController = ScrollController();
  final GlobalKey _scrollViewKey = GlobalKey();
  final List<GlobalKey> _sectionKeys = List.generate(4, (_) => GlobalKey());
  int _activeSectionIndex = 0;
  bool _suppressScrollSync = false;

  @override
  void initState() {
    super.initState();
    _syncFromWidget();
    _contentScrollController.addListener(_onContentScrolled);
    _loadCategories();
    _loadConditions();
  }

  @override
  void dispose() {
    _contentScrollController.removeListener(_onContentScrolled);
    _contentScrollController.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(IdleMarketSearchFilterPanel oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.filters != widget.filters) {
      _syncFromWidget();
    }
  }

  void _syncFromWidget() {
    _pendingSortPrice = widget.filters.sortPrice;
    _pendingSortTime = widget.filters.sortTime;
    _pendingCategoryId = widget.filters.categoryId;
    _pendingCategoryLabel = widget.filters.categoryLabel;
    _pendingSellerKycVerified = widget.filters.sellerKycVerified;
    _pendingConditions = Set<int>.from(widget.filters.conditions);
  }

  Future<void> _loadCategories() async {
    try {
      final res = await Api().get(path: 'api/idle/product/categories');
      if (!mounted) return;
      if (res?.success ?? false) {
        final list = res!.data?['categories'] as List<dynamic>? ?? [];
        setState(() {
          _categories = [
            for (final item in list)
              ProductCategoryNode.fromJson(item as Map<String, dynamic>),
          ];
          _loadingCategories = false;
          if (_pendingCategoryId != null &&
              (_pendingCategoryLabel == null ||
                  _pendingCategoryLabel!.isEmpty)) {
            final node = ProductCategoryNode.findById(
              _categories,
              _pendingCategoryId!,
            );
            _pendingCategoryLabel = node?.localizedPath(_categories);
          }
        });
        return;
      }
    } catch (_) {}
    if (mounted) {
      setState(() => _loadingCategories = false);
    }
  }

  Future<void> _loadConditions() async {
    try {
      final res = await Api().get(path: 'api/idle/product/conditions');
      if (!mounted) return;
      if (res?.success ?? false) {
        final list = res!.data?['conditions'] as List<dynamic>? ?? [];
        setState(() {
          _conditionOptions = [
            for (final item in list)
              if (item is Map)
                _IdleProductConditionOption.fromJson(
                  Map<String, dynamic>.from(item),
                ),
          ];
          _loadingConditions = false;
        });
        return;
      }
    } catch (_) {}
    if (mounted) {
      setState(() => _loadingConditions = false);
    }
  }

  bool get _hasPendingSort =>
      _pendingSortPrice != SortingOrder.none ||
          _pendingSortTime != SortingOrder.none;

  bool get _hasPendingCategory => _pendingCategoryId != null;

  bool get _hasPendingIdentity => _pendingSellerKycVerified != null;

  bool get _hasPendingCondition => _pendingConditions.isNotEmpty;

  void confirm() {
    widget.onConfirm(
      IdleMarketSearchFilterValues(
        sortPrice: _pendingSortPrice,
        sortTime: _pendingSortTime,
        categoryId: _pendingCategoryId,
        categoryLabel: _pendingCategoryLabel,
        sellerKycVerified: _pendingSellerKycVerified,
        conditions: Set<int>.from(_pendingConditions),
      ),
    );
  }

  void _reset() {
    setState(() {
      _pendingSortPrice = SortingOrder.none;
      _pendingSortTime = SortingOrder.none;
      _pendingCategoryId = null;
      _pendingCategoryLabel = null;
      _pendingSellerKycVerified = null;
      _pendingConditions.clear();
      _activeSectionIndex = 0;
    });
    if (_contentScrollController.hasClients) {
      _contentScrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 200),
        curve: Curves.easeOut,
      );
    } else {
      _scrollToSection(0);
    }
    confirm();
  }

  void _onSortPrice(SortingOrder order) {
    setState(() {
      _pendingSortPrice = order;
      if (order != SortingOrder.none) {
        _pendingSortTime = SortingOrder.none;
      }
    });
  }

  void _onSortTime(SortingOrder order) {
    setState(() {
      _pendingSortTime = order;
      if (order != SortingOrder.none) {
        _pendingSortPrice = SortingOrder.none;
      }
    });
  }

  void _toggleSellerKyc(bool? value) {
    setState(() {
      _pendingSellerKycVerified =
      _pendingSellerKycVerified == value ? null : value;
    });
  }

  void _toggleCondition(int id) {
    setState(() {
      if (_pendingConditions.contains(id)) {
        _pendingConditions.remove(id);
      } else {
        _pendingConditions.add(id);
      }
    });
  }

  Widget _chipButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: selected ? _chipSelectedBg : _chipUnselectedBg,
      borderRadius: BorderRadius.circular(6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: selected ? AppColor.secondary : const Color(0xFFE8E8E8),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: selected ? AppColor.secondary : AppColor.paragraph,
              fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  TextStyle get _sectionTitleStyle => TextStyle(
    fontSize: 15,
    fontWeight: FontWeight.w600,
    color: AppColor.title,
  );

  Widget _sectionTitle(String title) {
    return Text(title, style: _sectionTitleStyle);
  }

  Widget _buildSortContent(L10n l10n) {
    return Row(
      children: [
        Expanded(
          child: SortingOptionButton(
            text: l10n.idleMarketSortItemPrice,
            value: _pendingSortPrice,
            onPressed: _onSortPrice,
            minWidth: 0,
            horizontalPadding: 8,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: SortingOptionButton(
            text: l10n.idleMarketSortPublishTime,
            value: _pendingSortTime,
            onPressed: _onSortTime,
            minWidth: 0,
            horizontalPadding: 8,
          ),
        ),
      ],
    );
  }

  String _categoryButtonLabel(L10n l10n) {
    if (_pendingCategoryId == null) {
      return l10n.all;
    }
    if (_pendingCategoryLabel != null && _pendingCategoryLabel!.isNotEmpty) {
      return _pendingCategoryLabel!;
    }
    final node = ProductCategoryNode.findById(_categories, _pendingCategoryId!);
    return node?.localizedPath(_categories) ?? l10n.all;
  }

  Future<void> _openCategoryPicker() async {
    if (_categories.isEmpty) return;
    final initial = _pendingCategoryId != null
        ? ProductCategoryNode.findById(_categories, _pendingCategoryId!)
        : null;
    final picked = await ProductCategoryPickerSheet.showForFilter(
      context: context,
      roots: _categories,
      initialSelection: initial,
    );
    if (!mounted || picked == null) return;
    setState(() {
      if (picked.cleared) {
        _pendingCategoryId = null;
        _pendingCategoryLabel = null;
      } else if (picked.node != null) {
        _pendingCategoryId = picked.node!.id;
        _pendingCategoryLabel = picked.node!.localizedPath(_categories);
      }
    });
  }

  Widget _buildCategoryContent(L10n l10n) {
    if (_loadingCategories) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    if (_categories.isEmpty) {
      return Text(
        l10n.loadFailed,
        style: TextStyle(fontSize: 13, color: AppColor.paragraph),
      );
    }
    return Align(
      alignment: Alignment.centerLeft,
      child: ZoneCategoryPickerButton(
        label: _categoryButtonLabel(l10n),
        hasZoneSelected: _pendingCategoryId != null,
        onTap: _openCategoryPicker,
      ),
    );
  }

  Widget _buildIdentityContent(L10n l10n) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _chipButton(
          label: l10n.idleMarketFilterVerified,
          selected: _pendingSellerKycVerified == true,
          onTap: () => _toggleSellerKyc(true),
        ),
        _chipButton(
          label: l10n.idleMarketFilterUnverified,
          selected: _pendingSellerKycVerified == false,
          onTap: () => _toggleSellerKyc(false),
        ),
      ],
    );
  }

  Widget _buildConditionContent(L10n l10n) {
    if (_loadingConditions) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: SizedBox(
          width: 20,
          height: 20,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }
    if (_conditionOptions.isEmpty) {
      return Text(
        l10n.idleMarketSearchEmpty,
        style: TextStyle(fontSize: 13, color: AppColor.paragraph),
      );
    }
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final option in _conditionOptions)
          _chipButton(
            label: option.label,
            selected: _pendingConditions.contains(option.id),
            onTap: () => _toggleCondition(option.id),
          ),
      ],
    );
  }

  List<_FilterSection> _buildSections(L10n l10n) {
    return [
      _FilterSection(
        title: l10n.sorting,
        hasSelection: _hasPendingSort,
        child: _buildSortContent(l10n),
      ),
      _FilterSection(
        title: l10n.category,
        hasSelection: _hasPendingCategory,
        child: _buildCategoryContent(l10n),
      ),
      _FilterSection(
        title: l10n.condition,
        hasSelection: _hasPendingCondition,
        child: _buildConditionContent(l10n),
      ),
      _FilterSection(
        title: l10n.idleMarketFilterIdentity,
        hasSelection: _hasPendingIdentity,
        child: _buildIdentityContent(l10n),
      ),
    ];
  }

  void _scrollToSection(int index) {
    if (index < 0 || index >= _sectionKeys.length) return;
    setState(() => _activeSectionIndex = index);
    _suppressScrollSync = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_contentScrollController.hasClients) {
        _suppressScrollSync = false;
        return;
      }
      final renderObject =
      _sectionKeys[index].currentContext?.findRenderObject();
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

  Widget _buildContentSection({
    required int index,
    required String title,
    required Widget child,
  }) {
    return Column(
      key: _sectionKeys[index],
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionTitle(title),
        const SizedBox(height: _labelGap),
        child,
      ],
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
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: _sectionActiveDot,
                              shape: BoxShape.circle,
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

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;
    final sections = _buildSections(l10n);

    return Material(
      color: Colors.white,
      elevation: 8,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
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
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _reset,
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
                    onPressed: confirm,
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
          ),
        ],
      ),
    );
  }
}
