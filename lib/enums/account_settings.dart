import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

enum AccountSettings {
  username('username'),
  dob('dob'),
  title('title_id'),
  firstname('firstname'),
  lastname('lastname'),
  email('email'),
  description('des');

  const AccountSettings(this.fieldName);
  final String fieldName;

  String toLocalizedString(BuildContext context) {
    switch (this) {
      case username:
        return L10n.of(context)!.username;
      case AccountSettings.dob:
        return L10n.of(context)!.birth;
      case AccountSettings.title:
        return 'Title';
      case AccountSettings.firstname:
        return L10n.of(context)!.firstname;
      case AccountSettings.lastname:
        return L10n.of(context)!.lastname;
      case AccountSettings.email:
        return L10n.of(context)!.email;
      case AccountSettings.description:
        return L10n.of(context)!.des;
    }
  }
}
