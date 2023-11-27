import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

enum SortingOption {
  distance('distance'),
  price('price'),
  time('time');

  const SortingOption(this.queryText);

  final String queryText;

  String text(BuildContext context) {
    switch (this) {
      case distance:
        return L10n.of(context)!.distance;
      case price:
        return L10n.of(context)!.price;
      case time:
        return L10n.of(context)!.latest;
    }
  }
}
