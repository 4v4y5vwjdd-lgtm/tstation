import 'package:flutter/material.dart';

import '../../../enums/sorting_order.dart';
import '../../../widgets/sorting_option_button.dart';
import '../enums/sporting_option.dart';

class SortingToggleButton extends StatelessWidget {
  const SortingToggleButton({
    super.key,
    this.multiSelect = false,
    required this.values,
    this.onChanged,
  });

  final bool multiSelect;
  final Map<SortingOption, SortingOrder> values;
  final void Function(SortingOption option, SortingOrder ordering)? onChanged;

  // late final Map<SortingOption, SortingOrder> _sortingOptions;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        for (var option in values.keys)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(6.0),
              child: SortingOptionButton(
                text: option.text(),
                value: values[option]!,
                onPressed: (ordering) => onChanged?.call(option, ordering),
              ),
            ),
          ),
      ],
    );
  }
}
