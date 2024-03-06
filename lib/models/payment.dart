import '../config/definition.dart';
import '../services/api.dart';
import '../utils/misc.dart';
import '../../../utils/toast.dart';
import 'translation.dart';

class Payment {
  final int id;
  final int dealId;
  final int dealerId;
  final int doerId;
  final String? paymentMethod;
  final String? paymentTime;

  Payment({
    required this.id,
    required this.dealId,
    required this.dealerId,
    required this.doerId,
    required this.paymentMethod,
    required this.paymentTime,
  });

  static Payment fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'],
      dealId: json['deal_id'],
      dealerId: json['user_id'],
      doerId: json['doer_id'],
      paymentMethod: Translation.fromFieldName('name', json['payment_method']).get(AppLocalization.currentLocale!),
      paymentTime: localTimezone(DateTime.tryParse(json['created_at'] ?? '')),
    );
  }

  static Future<Payment?> fetchPaymentDetails({
    required int id,
  }) async {
    var res = await Api().get(
      path: '/api/order/payment/$id',
    );
    if (res?.success ?? false) {
      return fromJson(res!.data!);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }
}
