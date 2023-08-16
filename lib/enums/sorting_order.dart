enum SortingOrder {
  none('NONE'),
  ascending('ASC'),
  descending('DESC');

  const SortingOrder(this.queryText);

  final String queryText;
}
