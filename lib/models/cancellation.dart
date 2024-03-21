import '../services/api.dart';
import '../utils/toast.dart';
import 'partner.dart';

class Cancellation {
  final Map<String, dynamic> details;
  final Partner cancelUser;
  final Partner partner;

  Cancellation({
    required this.details,
    required this.cancelUser,
    required this.partner,
  });

  static Cancellation fromJson(Map<String, dynamic> json) {
    return Cancellation(
      details: json['cancellation'],
      cancelUser: Partner.fromJson(json['cancel_user']),
      partner: Partner.fromJson(json['partner']),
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
