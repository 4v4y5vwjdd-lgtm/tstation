class LocationServiceException implements Exception {
  final String msg;
  LocationServiceException(this.msg);

  @override
  String toString() => msg;
}
