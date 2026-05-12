import 'package:flutter/material.dart';

import '../styles/color.dart';

/// 專區選擇：未選為黑框白底，選中與排序「已激活」一致（主色填滿 + 白字）。
class ZoneCategorySelectChip extends StatelessWidget {
  const ZoneCategorySelectChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  static const Color _frame = Color(0xFF222222);

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: selected ? AppColor.primary : Colors.white,
            borderRadius: BorderRadius.circular(4),
            border: Border.all(
              color: selected ? AppColor.primary : _frame,
              width: 1,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              height: 1.2,
              color: selected ? Colors.white : _frame,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
