import '../models/mystery_deal.dart';
import '../models/order.dart';

class DealFactory {
  static dynamic fromJson(Map<String, dynamic> json) {
    final type = json['type'] as String?;
    if (type == 'mystery') {
      return MysteryDeal.fromJson(json);
    } else {
      return Order.fromJson(json);
    }
  }
}