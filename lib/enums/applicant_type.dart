import 'package:app_settings/app_settings.dart';
import 'package:flutter/cupertino.dart';

import '../l10n/l10n.dart';

enum ApplicantType{
  person(1, 'Person'),
  enterPrise(2, 'EnterPrise'),
  welfare(3, 'Welfare');
  final int id;
  final String label;
  const ApplicantType(this.id, this.label);
  static ApplicantType fromId(int id){
    for (final type in ApplicantType.values) {
      if (type.id == id) return type;
    }
    return ApplicantType.person;
  }
}

extension OrderStatusLocalized on ApplicantType {
  String getLocalizedLabel(BuildContext context) {
    switch (this) {
      case ApplicantType.person:
        return L10n.of(context)!.person;
      case ApplicantType.enterPrise:
        return L10n.of(context)!.enterPrise;
      case ApplicantType.welfare:
        return L10n.of(context)!.welfare;
    }
  }
}