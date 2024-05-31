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
  final DateTime? refundTime;
  final double? refundAmount;
  final String? refundTxid;

  Payment({
    required this.id,
    required this.dealId,
    required this.dealerId,
    required this.doerId,
    required this.paymentMethod,
    required this.paymentTime,
    this.refundTime,
    this.refundAmount,
    this.refundTxid,
  });

  static Payment fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'],
      dealId: json['deal_id'],
      dealerId: json['user_id'],
      doerId: json['doer_id'],
      paymentMethod: Translation.fromFieldName('name', json['payment_method']).get(AppLocalization.currentLocale!),
      paymentTime: localTimezone(DateTime.tryParse(json['created_at'] ?? '')),
      refundTime: json['refunded_at'] != null ? toUtc(json['refunded_at']) : null,
      refundAmount: double.tryParse(json['refund_amount'].toString()),
      refundTxid: json['refund_txid'],
    );
  }

  static Future<Payment?> fetchPaymentDetails({
    required int dealId,
    required int doerId,
  }) async {
    var res = await Api().get(
      path: '/api/payment/record/$dealId/$doerId',
    );
    if (res?.success ?? false) {
      return fromJson(res!.data!['payment']);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }
}
