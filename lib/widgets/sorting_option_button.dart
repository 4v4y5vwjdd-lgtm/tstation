import 'package:flutter/material.dart';

import '../enums/sorting_order.dart';
import '../styles/color.dart';

class SortingOptionButton extends StatelessWidget {
  const SortingOptionButton({
    super.key,
    required this.text,
    this.value = SortingOrder.none,
    this.onPressed,
    this.minWidth = 65,
    this.horizontalPadding = 6,
  });

  final String text;
  final SortingOrder value;
  final void Function(SortingOrder val)? onPressed;

  /// 按钮最小宽度；四字文案（如「物品价格」）建议 ≥ 90。
  final double minWidth;
  final double horizontalPadding;

  Icon? _getIcon() {
    switch (value) {
      case SortingOrder.none:
        return null;
      case SortingOrder.ascending:
        return const Icon(
          Icons.arrow_upward,
          size: 14,
        );
      case SortingOrder.descending:
        return const Icon(
          Icons.arrow_downward,
          size: 14,
        );
    }
  }

  bool _isOrdringNone() {
    return value == SortingOrder.none;
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () {
        onPressed?.call(SortingOrder.values[(SortingOrder.values.indexOf(value) + 1) % 3]);
      },
      style: ButtonStyle(
        side: WidgetStatePropertyAll(
          BorderSide(
            color: AppColor.primary,
            width: 1.0,
            style: BorderStyle.solid,
          ),
        ),
        backgroundColor: _isOrdringNone() ? null : WidgetStatePropertyAll(AppColor.primary),
        foregroundColor: _isOrdringNone()
            ? WidgetStatePropertyAll(AppColor.primary)
            : const WidgetStatePropertyAll(Colors.white),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: WidgetStatePropertyAll(
          Size(minWidth, 35),
        ),
        padding: WidgetStateProperty.all(
          EdgeInsets.symmetric(horizontal: horizontalPadding),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            text,
            style: const TextStyle(
              fontSize: 14,
            ),
          ),
          if (!_isOrdringNone()) _getIcon()!,
        ],
      ),
    );
  }
}
