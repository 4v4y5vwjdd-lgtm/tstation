String? numeric(String? string) {
  return string?.replaceAll(RegExp(r'\D'), '');
}
