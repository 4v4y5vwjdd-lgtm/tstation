enum ApplyStatus {
  applying,
  cancelled,
  notAvailable;

  static ApplyStatus fromFieldName(String? name) {
    switch (name) {
      case 'applying':
        return ApplyStatus.applying;
      case 'cancelled':
        return ApplyStatus.cancelled;
      default:
        return ApplyStatus.notAvailable;
    }
  }
}
