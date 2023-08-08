enum UserTitle {
  mr(1, '先生'),
  ms(2, '女士');

  static UserTitle fromId(int id) {
    switch (id) {
      case 1:
        return mr;
      case 2:
        return ms;
      default:
        return mr;
    }
  }

  const UserTitle(this.id, this.text);

  final int id;
  final String text;
}
