
import '../enums/mystery_deal_status.dart';
import '../enums/mystery_order_status.dart';

class MysteryCountModel {
  final Map<MysteryDealStatus, int> dealCounts;
  final Map<MysteryOrderStatus, int> orderCounts;
  final Map<MysteryOrderStatus, int> receivedCounts;

  const MysteryCountModel(
      {required this.dealCounts,
      required this.orderCounts,
      required this.receivedCounts});

  factory MysteryCountModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const MysteryCountModel(
        dealCounts: {},
        orderCounts: {},
        receivedCounts: {},
      );
    }
    return MysteryCountModel(
        dealCounts: _parseDealCounts(json['deal_counts']),
        orderCounts: _parseOrderCounts(json['order_counts']),
        receivedCounts: _parseOrderCounts(json['received_counts']));
  }

  static Map<MysteryDealStatus, int> _parseDealCounts(dynamic raw) {
    if (raw is! Map) return {};

    return raw.map((key, value) {
      final id = int.parse(key.toString());
      return MapEntry(
        MysteryDealStatus.fromId(id),
        value as int,
      );
    });
  }

  static Map<MysteryOrderStatus, int> _parseOrderCounts(dynamic raw) {
    if (raw is! Map) return {};
    return raw.map((key, value) {
      final id = int.parse(key.toString());
      return MapEntry(
        MysteryOrderStatus.fromId(id),
        value as int,
      );
    });
  }
}
