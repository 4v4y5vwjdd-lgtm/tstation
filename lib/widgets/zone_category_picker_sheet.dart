import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/zone_category.dart';
import '../styles/color.dart';

class ZoneCategoryPickerResult {
  const ZoneCategoryPickerResult({required this.categoryId});

  /// `null` 表示選「沒有」。
  final int? categoryId;
}

/// 發佈訂單：專區選擇底部彈窗（固定屏高 40%）。
Future<ZoneCategoryPickerResult?> showZoneCategoryPickerSheet({
  required BuildContext context,
  required List<ZoneCategory> categories,
  int? selectedCategoryId,
}) {
  final sheetHeight = MediaQuery.sizeOf(context).height * 0.4;

  return showModalBottomSheet<ZoneCategoryPickerResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(sheetContext).bottom,
        ),
        child: SizedBox(
          height: sheetHeight,
          child: _ZoneCategoryPickerSheet(
            categories: categories,
            selectedCategoryId: selectedCategoryId,
          ),
        ),
      );
    },
  );
}

class _ZoneCategoryPickerSheet extends StatefulWidget {
  const _ZoneCategoryPickerSheet({
    required this.categories,
    required this.selectedCategoryId,
  });

  final List<ZoneCategory> categories;
  final int? selectedCategoryId;

  @override
  State<_ZoneCategoryPickerSheet> createState() =>
      _ZoneCategoryPickerSheetState();
}

class _ZoneCategoryPickerSheetState extends State<_ZoneCategoryPickerSheet> {
  late int? _pendingId;

  @override
  void initState() {
    super.initState();
    _pendingId = widget.selectedCategoryId;
  }

  void _select(int? id) {
    setState(() => _pendingId = id);
    Navigator.of(context).pop(ZoneCategoryPickerResult(categoryId: id));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;
    final items = <_ZoneGridItem>[
      _ZoneGridItem(id: null, label: l10n.haveNo),
      for (final c in widget.categories) _ZoneGridItem(id: c.id, label: c.name),
    ];

    return Material(
      color: Colors.white,
      borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 8),
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: const Color(0xFFD8D8D8),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
            child: Text(
              l10n.publishDealZoneLabel,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: AppColor.title,
                height: 1.25,
              ),
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: 48,
              ),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final selected = _pendingId == item.id;
                return _ZoneCategoryGridTile(
                  label: item.label,
                  selected: selected,
                  onTap: () => _select(item.id),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ZoneGridItem {
  const _ZoneGridItem({required this.id, required this.label});

  final int? id;
  final String label;
}

class _ZoneCategoryGridTile extends StatelessWidget {
  const _ZoneCategoryGridTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  static const Color _unselectedBg = Color(0xFFF5F5F5);
  static const Color _selectedBg = Color(0xFFFFF0F0);
  static const Color _selectedText = Color(0xFFFF2442);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Ink(
          decoration: BoxDecoration(
            color: selected ? _selectedBg : _unselectedBg,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12,
                  height: 1.2,
                  fontWeight: FontWeight.w600,
                  color: selected ? _selectedText : AppColor.title,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ZoneCategoryPickerButton extends StatelessWidget {
  const ZoneCategoryPickerButton({
    super.key,
    required this.label,
    required this.onTap,
    this.enabled = true,
    this.hasZoneSelected = false,
  });

  final String label;
  final VoidCallback onTap;
  final bool enabled;
  final bool hasZoneSelected;

  static const double _boxHeight = 30;
  static const BorderRadius _radius = BorderRadius.all(Radius.circular(5));

  @override
  Widget build(BuildContext context) {
    final filled = hasZoneSelected && enabled;
    final fg = filled
        ? Colors.white
        : (enabled ? AppColor.title : AppColor.paragraph);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: _radius,
        child: Container(
          height: _boxHeight,
          constraints: const BoxConstraints(maxWidth: 200),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: filled ? AppColor.primary : Colors.white,
            borderRadius: _radius,
            border: filled
                ? null
                : Border.all(
              color: Colors.grey,
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.2,
                    color: fg,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Icon(
                Icons.keyboard_arrow_down,
                size: 14,
                color: fg,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
