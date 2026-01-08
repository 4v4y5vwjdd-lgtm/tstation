import 'partner.dart';
import 'translation.dart';

class MysteryCancellation {
  final int orderId;
  final List<Translation> reasons;
  final String? comment;
  final Partner cancelUser;
  final Partner partner;
  final DateTime? startTime;
  final DateTime? createTime;

  /// Cancelled mystery order record
  MysteryCancellation({
    required this.orderId,
    required this.reasons,
    this.comment,
    required this.cancelUser,
    required this.partner,
    this.startTime,
    this.createTime,
  });
}
