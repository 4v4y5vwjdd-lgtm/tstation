String priceEstimate(num price) {
  int k = price % 10000 ~/ 1000;
  int tenK = price ~/ 10000;
  if (tenK >= 1) {
    if (k >= 1) {
      return '約$tenK萬$k千';
    } else {
      return '約$tenK萬';
    }
  } else if (k >= 1) {
    return '約$k千';
  } else {
    return '\$$price';
  }
}
