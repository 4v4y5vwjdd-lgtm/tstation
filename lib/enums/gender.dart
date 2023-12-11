enum Gender {
  male(1),
  female(2);

  /// [id] ID of table "titles"
  static Gender fromId(int id) {
    Map<int, Gender> gender = {
      1: male,
      2: female,
    };
    return gender[id] ?? male;
  }

  const Gender(this.id);

  bool get isMale => id == 1;

  final int id;
}
