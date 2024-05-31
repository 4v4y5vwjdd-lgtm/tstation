/// Checks if [s] is an numeric string.
///
/// reference: https://stackoverflow.com/a/16951568
bool isNumeric(dynamic s) {
  if (s.runtimeType == num || s.runtimeType == int || s.runtimeType == double) {
    return true;
  } else if (s.runtimeType == String) {
    return RegExp(r'^-?\d+\.?\d*$').hasMatch(s);
  } else {
    return false;
  }
}

/// Checks if [s] is only composed with alphabets.
///
/// Spaces is accepted and empty string will resulted in true.
///
/// reference: https://stackoverflow.com/a/6067606
bool isAlpha(dynamic s) {
  if (s.runtimeType == num || s.runtimeType == int || s.runtimeType == double) {
    return false;
  } else if (s.runtimeType == String) {
    return RegExp(r'^[a-zA-Z ]*$').hasMatch(s);
  } else {
    return false;
  }
}

/// Checks if [s] contains special charaters, return false if it does.
///
/// Spaces is accepted and empty string will resulted in true
bool noSpecialChars(dynamic s) {
  if (s.runtimeType == num || s.runtimeType == int || s.runtimeType == double) {
    return true;
  } else if (s.runtimeType == String) {
    return RegExp(r'^[\u4E00-\u9FFFa-zA-Z0-9 ]*$').hasMatch(s);
  } else {
    return false;
  }
}
