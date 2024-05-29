import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// Field names for accounting settings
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
    Map<AccountSettings, String> localizedName = {
      username: L10n.of(context)!.username,
      dob: L10n.of(context)!.birth,
      title: L10n.of(context)!.userTitle,
      firstname: L10n.of(context)!.firstname,
      lastname: L10n.of(context)!.lastname,
      email: L10n.of(context)!.email,
      description: L10n.of(context)!.des,
    };
    return localizedName[this] ?? 'Invalid Type';
  }
}
