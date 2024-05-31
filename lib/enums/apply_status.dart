/// Applicants apply status
enum ApplyStatus {
  applying,
  cancelled,
  notAvailable;

  static ApplyStatus fromFieldName(String? name) {
    Map<String, ApplyStatus> status = {
      'applying': ApplyStatus.applying,
      'cancelled': ApplyStatus.cancelled,
    };
    return status[name] ?? ApplyStatus.notAvailable;
  }
}
