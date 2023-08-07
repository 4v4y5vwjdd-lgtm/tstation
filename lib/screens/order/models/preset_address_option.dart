import 'package:deal/enums/preset_address_type.dart';

import '../../../models/translation.dart';

class PresetAddressOption {
  PresetAddressOption(
      {required this.type, required this.id, required this.name});

  final PresetAddressType type;
  final int id;
  final Translation name;

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is PresetAddressOption && other.id == id && other.type == type;
  }

  @override
  int get hashCode => Object.hash(id, type);

  @override
  String toString() {
    return '$runtimeType (type: $type, id: $id, name: ${name.toString()})';
  }
}
