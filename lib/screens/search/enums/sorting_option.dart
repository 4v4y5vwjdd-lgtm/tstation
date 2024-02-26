import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

enum SortingOption {
  distance('distance'),
  price('price'),
  time('time');

  const SortingOption(this.queryText);

  final String queryText;

  String text(BuildContext context) {
    Map<SortingOption, String> map = {
      distance: L10n.of(context)!.distance,
      price: L10n.of(context)!.price,
      time: L10n.of(context)!.latest,
    };
    return map[this] ?? 'Invalid Type';
  }
}
