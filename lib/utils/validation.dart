/// Checks if [s] is an numeric string.
///
/// reference: https://stackoverflow.com/a/16951568
bool isNumeric(String s) {
  return RegExp(r'^-?\d+\.?\d*$').hasMatch(s);
}

/// Checks if [s] is only composed with alphabets.
///
/// Spaces between alphabets is accepted and empty string will resulted in true.
///
/// reference: https://stackoverflow.com/a/6067606
bool isAlpha(String s) {
  return RegExp(r'^[a-zA-Z ]*$').hasMatch(s);
}

/// Checks if [s] is composed with alphabets or numbers.
///
/// Spaces between letters is accepted and empty string will resulted in true
bool isAlphaNumeric(String s) {
  return RegExp(r'^[a-zA-Z0-9 ]*$').hasMatch(s);
}
