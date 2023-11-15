import '../enums/gender.dart';

import 'translation.dart';

class UserTitle {
  const UserTitle({
    required this.id,
    required this.name,
    required this.gender,
  });

  final int id;
  final Translation name;
  final Gender gender;

  static UserTitle fromJson(Map<String, dynamic> json) {
    return UserTitle(
      id: json['id'],
      name: Translation.fromFieldName('name', json),
      gender: Gender.fromId(json['id']),
    );
  }
}
