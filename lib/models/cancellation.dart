import '../services/api.dart';
import '../utils/misc.dart';
import '../utils/toast.dart';
import 'partner.dart';

class Cancellation {
  final Map<String, dynamic> details;
  final Partner cancelUser;
  final Partner partner;
  final DateTime? startTime;
  final DateTime? createTime;

  /// Cancelled deal record
  Cancellation({
    required this.details,
    required this.cancelUser,
    required this.partner,
    this.startTime,
    this.createTime,
  });

  static Cancellation fromJson(Map<String, dynamic> json) {
    return Cancellation(
      details: json['cancellation'],
      cancelUser: Partner.fromJson(json['cancel_user']),
      partner: Partner.fromJson(json['partner']),
      startTime: json['cancellation']['started_at'] != null ? toUtc(json['cancellation']['started_at']) : null,
      createTime: toUtc(json['cancellation']['created_at']),
    );
  }

  static Future<Cancellation?> fetchById({
    required int id,
  }) async {
    var res = await Api().get(
      path: '/api/order/cancel/$id',
    );
    if (res?.success ?? false) {
      return Cancellation.fromJson(res!.data!);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }
}
