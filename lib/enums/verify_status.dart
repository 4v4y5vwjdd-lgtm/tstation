enum VerifyStatus {
  pending('pending'),
  warning('warning'),
  checking('checking'),
  declined('declined'),
  verified('verified');

  static final Map<String, VerifyStatus> _statusMap = {
    for (var status in VerifyStatus.values) status.fieldName: status,
  };
  static VerifyStatus fromFieldName(String name) {
    return _statusMap[name] ?? VerifyStatus.pending;
  }

  const VerifyStatus(this.fieldName);
  final String fieldName;
}
