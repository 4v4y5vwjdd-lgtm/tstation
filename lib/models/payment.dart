import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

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
  final String? paymentId;
  final String? orderId;
  final DateTime? paidAt;
  final int? refundedId;

  Payment({
    required this.id,
    required this.dealId,
    required this.dealerId,
    required this.doerId,
    required this.paymentMethod,
    required this.paymentTime,
    required this.orderId,
    required this.paymentId,
    required this.paidAt,
    this.refundTime,
    this.refundAmount,
    this.refundTxid,
    this.refundedId,
  });

  static Payment fromJson(Map<String, dynamic> json) {
    /*GetIt.instance.get<Logger>().d(json);*/
    try{
      return Payment(
          id: json['id'],
          dealId: json['deal_id'],
          dealerId: json['user_id'],
          doerId: json['doer_id'],
          paymentMethod: Translation.fromFieldName('name', json['payment_method']).get(AppLocalization.currentLocale!),
          paymentTime: localTimezone(DateTime.tryParse(json['created_at'] ?? '')),
          refundTime: json['refunded_at'] != null ? toUtc(json['refunded_at']) : null,
          refundAmount: json['refund_amount'] != null ? double.tryParse(json['refund_amount'].toString()) : null,
          refundTxid: json['refund_txid'],
          paidAt: json['paid_at']!=null ? toUtc(json['paid_at']): null,
          paymentId: json['payment_id'],
          refundedId: json['refunded_id'],
          orderId: json['order_id']
      );
    }catch(e){
      throw Exception(e.toString());
    }
  }

  static Future<Payment?> fetchPaymentDetails({
    required int dealId,
    required int doerId,
  }) async {
    var res = await Api().get(
      path: '/api/payment/record/$dealId/$doerId',
    );
    if (res?.success ?? false) {
      GetIt.instance.get<Logger>().d(res!.data);
      return fromJson(res!.data!['payment']);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }
  static Future<Payment?> fetchPayment({
    required int paymentId,
  }) async {
    var res = await Api().get(
      path: '/api/payment/detail/$paymentId',
    );
    if (res?.success ?? false) {
      return fromJson(res!.data!['payment']);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }
}
