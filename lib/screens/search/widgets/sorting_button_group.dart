import 'package:flutter/material.dart';

import '../../../enums/sorting_order.dart';
import '../../../widgets/sorting_option_button.dart';

class SortingButtonGroup extends StatefulWidget {
  const SortingButtonGroup({
    super.key,
    this.onChanged,
    this.onCleared,
  });

  final void Function(String option, SortingOrder value)? onChanged;
  final VoidCallback? onCleared;

  @override
  State<SortingButtonGroup> createState() => _SortingButtonGroupState();
}

class _SortingButtonGroupState extends State<SortingButtonGroup> {
  final Map<String, SortingOrder> _sortingOptions = {
    'distance': SortingOrder.none,
    'price': SortingOrder.none,
    'time': SortingOrder.none,
  };

  void _onSortingOptionChanged(String option, SortingOrder value) {
    setState(() {
      for (String key in _sortingOptions.keys) {
        _sortingOptions[key] = option == key ? value : SortingOrder.none;
      }
    });

    value == SortingOrder.none
        ? widget.onCleared?.call()
        : widget.onChanged?.call(option, value);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(6.0),
            child: SortingOptionButton(
              text: '距離',
              value: _sortingOptions['distance']!,
              onChanged: (val) => _onSortingOptionChanged('distance', val),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(6.0),
            child: SortingOptionButton(
              text: '價格',
              value: _sortingOptions['price']!,
              onChanged: (val) => _onSortingOptionChanged('price', val),
            ),
          ),
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(6.0),
            child: SortingOptionButton(
              text: '最新',
              value: _sortingOptions['time']!,
              onChanged: (val) => _onSortingOptionChanged('time', val),
            ),
          ),
        ),
      ],
    );
  }
}
