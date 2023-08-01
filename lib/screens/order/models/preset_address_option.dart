import 'package:deal/screens/order/enums/preset_address_type.dart';

import '../../../models/translation.dart';

class PresetAddressOption {
  PresetAddressOption(
      {required this.type, required this.id, required this.name});

  final PresetAddressType type;
  final int id;
  final Translation name;
}
