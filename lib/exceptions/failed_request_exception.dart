import '../services/api.dart';

class FailedRequestException implements Exception {
  FailedRequestException(this.request);

  final DealResponse request;
}
