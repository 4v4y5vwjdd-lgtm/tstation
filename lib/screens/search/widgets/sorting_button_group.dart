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
    /// 搜索筛选页：整行 [MainAxisAlignment.spaceEvenly]；搜尋結果横条请保持默认，由外层 [Align] 贴右。
    this.spreadAcrossWidth = false,
  });

  final bool multiSelect;
  final Map<SortingOption, SortingOrder> values;
  final void Function(SortingOption option, SortingOrder ordering)? onChanged;
  final bool spreadAcrossWidth;

  @override
  Widget build(BuildContext context) {
    final options = values.keys.toList();
    final children = <Widget>[
      for (final option in options)
        SortingOptionButton(
          text: option.text(context),
          value: values[option]!,
          onPressed: (ordering) => onChanged?.call(option, ordering),
        ),
    ];

    if (spreadAcrossWidth) {
      return SizedBox(
        width: double.infinity,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: children,
        ),
      );
    }

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: 6),
          children[i],
        ],
      ],
    );
  }
}
