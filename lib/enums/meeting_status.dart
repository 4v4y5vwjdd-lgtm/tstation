enum MeetingStatus{
  pending,
  confirmed,
  cancelled,
  expired,
  close,
}

extension MeetingStatusX on MeetingStatus{
  static MeetingStatus fromString(String? status) {
    switch (status?.toLowerCase()) {
      case 'pending':
        return MeetingStatus.pending;
      case 'cancelled':
        return MeetingStatus.cancelled;
      case 'confirmed':
        return MeetingStatus.confirmed;
      case 'close':
        return MeetingStatus.close;
      case 'expired':
        return MeetingStatus.expired;
      default:
        return MeetingStatus.pending;
    }
  }
}