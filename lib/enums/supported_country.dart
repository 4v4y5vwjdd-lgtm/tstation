enum SupportedCountry {
  hk('HK', '852'),
  cn('CN', '86');

  const SupportedCountry(this.isoCode, this.phonePrefix);

  final String isoCode;
  final String phonePrefix;

  /// Gets all the iso code of supported countries
  static List<String> codes() {
    return SupportedCountry.values.map((e) => e.isoCode).toList();
  }

  /// Gets all the phone prefix of supported countries
  static List<String> prefixes() {
    return SupportedCountry.values.map((e) => e.phonePrefix).toList();
  }
}
