import 'mystery_order.dart';
import 'partner.dart';

class MysteryApplicant {
  final Partner partner;
  final MysteryOrder order;

  MysteryApplicant( {
    required this.partner,
    required this.order,
  });

  factory MysteryApplicant.fromJson(Map<String, dynamic> json) {
    return MysteryApplicant(
      partner: Partner.fromJson(json),
      order: MysteryOrder.fromJson(json['order'])
    );
  }
}