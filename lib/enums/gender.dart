enum Gender {
  male(1),
  female(2);

  /// [id] ID of table "titles"
  static Gender fromId(int id) {
    switch (id) {
      case 1:
        return male;
      case 2:
        return female;
      default:
        return male;
    }
  }

  const Gender(this.id);

  bool get isMale => id == 1;

  final int id;
}
