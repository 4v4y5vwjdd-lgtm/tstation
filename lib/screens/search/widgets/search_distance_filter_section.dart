import 'package:flutter/material.dart';

import '../../../styles/color.dart';
import '../enums/distance_filter_option.dart';

/// 任务搜索 — 距离筛选（离我最近 / 500m / 800m / 1km），与排序区分离。
class SearchDistanceFilterSection extends StatelessWidget {
  const SearchDistanceFilterSection({
    super.key,
    required this.selected,
    required this.onTap,
  });

  final DistanceFilterOption selected;
  final void Function(DistanceFilterOption option) onTap;

  static const Color _chipSelectedBg = Color(0xFFFFEBF0);
  static const Color _chipUnselectedBg = Color(0xFFF5F5F5);

  static const List<DistanceFilterOption> _options = [
    DistanceFilterOption.nearest,
    DistanceFilterOption.m500,
    DistanceFilterOption.m800,
    DistanceFilterOption.km1,
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 8.0;
        const columns = 2;
        final cellWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final option in _options)
              SizedBox(
                width: cellWidth,
                child: _chip(
                  label: option.label(context),
                  isSelected: selected == option,
                  onTap: () => onTap(option),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _chip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return Material(
      color: isSelected ? _chipSelectedBg : _chipUnselectedBg,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          width: double.infinity,
          alignment: Alignment.center,
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              height: 1.2,
              color: isSelected ? AppColor.title : AppColor.paragraph,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}
