import '../enums/preset_address_type.dart';

import 'translation.dart';

class OrderPresetAddress {
  OrderPresetAddress(
      {required this.type, required this.id, required this.name});

  final PresetAddressType type;
  final int id;
  final Translation name;

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is OrderPresetAddress && other.id == id && other.type == type;
  }

  @override
  int get hashCode => Object.hash(id, type);

  @override
  String toString() {
    return '$runtimeType (type: $type, id: $id, name: ${name.toString()})';
  }
}
