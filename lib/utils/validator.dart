bool isNumeric(String s) {
  return s.isNotEmpty && double.tryParse(s) != null;
}
