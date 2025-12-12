import 'package:flutter/cupertino.dart';
import 'package:path/path.dart';

import '../l10n/l10n.dart';

enum ServiceType {
  online(2, 'Online'),
  offline(1, 'Offline'),
  noLimit(3, 'NoLimit');
  final int id;
  final String label;
  const ServiceType(this.id, this.label);

  static ServiceType fromId(int id){
    for (final type in ServiceType.values) {
      if (type.id == id) return type;
    }
    return ServiceType.offline;
  }
  static ServiceType fromLabel(String label){
    for (final type in ServiceType.values) {
      if (type.label == label) return type;
    }
    return ServiceType.offline;
  }

}
extension OrderStatusLocalized on ServiceType {
  String getLocalizedLabel(BuildContext context) {
    switch (this) {
      case ServiceType.online:
        return L10n.of(context)!.online;
      case ServiceType.offline:
        return L10n.of(context)!.offline;
      case ServiceType.noLimit:
        return L10n.of(context)!.noLimit;
    }
  }
}