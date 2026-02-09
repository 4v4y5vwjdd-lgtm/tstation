import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../config/definition.dart';
import '../services/api.dart';
import '../utils/misc.dart';
import '../../../utils/toast.dart';
import 'translation.dart';

class MysteryPayment {
  final int id;
  final int dealId;
  final int mysteryId;
  final int doerId;
  final String? paymentMethod;
  final String? paymentTime;
  final DateTime? refundTime;
  final double? refundAmount;
  final String? refundTxid;
  final String? paymentId;
  final int? refundedId;
  final String? orderId;
  final DateTime? paidAt;

  MysteryPayment({
    required this.id,
    required this.dealId,
    required this.mysteryId, // 盲盒发布者,收款人
    required this.doerId, // 付款
    required this.paymentMethod,
    required this.paymentTime,
    required this.orderId,
    required this.paymentId,
    required this.paidAt,
    this.refundTime,
    this.refundAmount,
    this.refundTxid,
    this.refundedId
  });

  static MysteryPayment fromJson(Map<String, dynamic> json) {
    try{
      return MysteryPayment(
          id: json['id'],
          dealId: json['mystery_id'],
          mysteryId: json['applicant_id'],
          doerId: json['user_id'],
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

  static Future<MysteryPayment?> fetchPaymentDetails({
    required int orderId,
  }) async {
    var res = await Api().get(
      path: '/api/mystery_payment/record/$orderId',
    );
    if (res?.success ?? false) {
      // GetIt.instance.get<Logger>().d(res!.data!['mysteryPayment']);
      if(res!.data!['mysteryPayment'] == null){
        return null;
      }
      return fromJson(res!.data!['mysteryPayment']);
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }
}
