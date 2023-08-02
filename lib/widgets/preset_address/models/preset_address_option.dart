import 'package:flutter/foundation.dart';

import '../../../models/translation.dart';

@immutable
class PresetAddressOption {
  const PresetAddressOption({required this.id, required this.name});

  final int id;
  final Translation name;
}
