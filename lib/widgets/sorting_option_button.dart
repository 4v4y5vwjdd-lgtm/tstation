import 'package:flutter/material.dart';

import '../enums/sorting_order.dart';
import '../styles/color.dart';

class SortingOptionButton extends StatelessWidget {
  const SortingOptionButton({
    super.key,
    required this.text,
    this.value = SortingOrder.none,
    this.onPressed,
  });

  final String text;
  final SortingOrder value;
  final void Function(SortingOrder val)? onPressed;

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
        side: MaterialStatePropertyAll(
          BorderSide(
            color: AppColor.primary,
            width: 1.0,
            style: BorderStyle.solid,
          ),
        ),
        backgroundColor: _isOrdringNone() ? null : MaterialStatePropertyAll(AppColor.primary),
        foregroundColor: _isOrdringNone()
            ? MaterialStatePropertyAll(AppColor.primary)
            : const MaterialStatePropertyAll(Colors.white),
        minimumSize: MaterialStateProperty.all(
          const Size(75, 35),
        ),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        padding: MaterialStateProperty.all(
          EdgeInsets.zero,
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            text,
            style: const TextStyle(
              fontSize: 12,
            ),
          ),
          if (!_isOrdringNone()) _getIcon()!,
        ],
      ),
    );
  }
}
