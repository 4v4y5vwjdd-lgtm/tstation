import 'package:flutter/material.dart';

import '../config/definition.dart';
import '../enums/payment_method.dart';
import '../services/api.dart';
import '../utils/misc.dart';
import '../../../utils/toast.dart';

class Payment {
  final int id;
  final int dealId;
  final int dealerId;
  final int doerId;
  final double amount;
  final String? paymentMethod;
  final String? receiveMethod;
  final String? paymentTime;
  final String? finishTime;
  final String? confirmTime;

  Payment({
    required this.id,
    required this.dealId,
    required this.dealerId,
    required this.doerId,
    required this.amount,
    required this.paymentMethod,
    required this.receiveMethod,
    required this.paymentTime,
    required this.finishTime,
    required this.confirmTime,
  });

  static Payment fromJson(Map<String, dynamic> json) {
    return Payment(
      id: json['id'],
      dealId: json['deal_id'],
      dealerId: json['dealer_id'],
      doerId: json['doer_id'],
      amount: double.parse(json['amount'].toString()),
      paymentMethod: PaymentGateway.fromId(json['payment_method'])?.get(AppLocalization.currentLocale!),
      receiveMethod: PaymentGateway.fromId(json['receive_method'])?.get(AppLocalization.currentLocale!),
      paymentTime: localTimezone(DateTime.tryParse(json['created_at'] ?? '')),
      finishTime: localTimezone(DateTime.tryParse(json['finish_deal_at'] ?? '')),
      confirmTime: localTimezone(DateTime.tryParse(json['confirmed_at'] ?? '')),
    );
  }

  static Future<Payment?> fetchPaymentDetails(
    BuildContext context, {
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
