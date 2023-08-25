enum SortingOption {
  distance('distance'),
  price('price'),
  time('time');

  const SortingOption(this.queryText);

  final String queryText;

  String text() {
    switch (this) {
      case distance:
        return '距離';
      case price:
        return '價格';
      case time:
        return '最新';
    }
  }
}
