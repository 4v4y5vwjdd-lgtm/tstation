import 'package:flutter/material.dart';

import 'package:deal/enums/sorting_order.dart';

import '../config/definition.dart';

class SortingOptionButton extends StatefulWidget {
  const SortingOptionButton({super.key, required this.text, this.onChanged});

  final String text;
  final void Function(SortingOrder val)? onChanged;

  @override
  State<SortingOptionButton> createState() => _SortingOptionButtonState();
}

class _SortingOptionButtonState extends State<SortingOptionButton> {
  SortingOrder _order = SortingOrder.none;

  Icon? _getIcon() {
    switch (_order) {
      case SortingOrder.none:
        return null;
      case SortingOrder.ascending:
        return const Icon(Icons.arrow_upward);
      case SortingOrder.descending:
        return const Icon(Icons.arrow_downward);
    }
  }

  bool _isOrdringNone() {
    return _order == SortingOrder.none;
  }

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: () {
        setState(() {
          _order = SortingOrder
              .values[(SortingOrder.values.indexOf(_order) + 1) % 3];
        });
        widget.onChanged?.call(_order);
      },
      style: ButtonStyle(
          side: const MaterialStatePropertyAll(
            BorderSide(
              color: AppColor.primary,
              width: 1.0,
              style: BorderStyle.solid,
            ),
          ),
          backgroundColor: _isOrdringNone()
              ? null
              : const MaterialStatePropertyAll(AppColor.primary),
          foregroundColor: _isOrdringNone()
              ? const MaterialStatePropertyAll(AppColor.primary)
              : const MaterialStatePropertyAll(Colors.white)),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(widget.text),
          if (!_isOrdringNone()) _getIcon()!,
        ],
      ),
    );
  }
}
