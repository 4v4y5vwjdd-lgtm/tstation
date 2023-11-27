import 'package:flutter/material.dart';

import '../../../enums/sorting_order.dart';
import '../../../widgets/sorting_option_button.dart';
import '../enums/sorting_option.dart';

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
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        for (var option in values.keys)
          SizedBox(
            width: MediaQuery.of(context).size.width * 0.2,
            child: SortingOptionButton(
              text: option.text(context),
              value: values[option]!,
              onPressed: (ordering) => onChanged?.call(option, ordering),
            ),
          ),
      ],
    );
  }
}
