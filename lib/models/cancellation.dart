import 'package:logger/logger.dart';

import '../screens/authentication/authentication_screen.dart';
import '../services/api.dart';
import '../utils/misc.dart';
import '../utils/toast.dart';
import 'partner.dart';
import 'translation.dart';

class Cancellation {
  final int dealId;
  final List<Translation> reasons;
  final String? comment;
  final Partner cancelUser;
  final Partner partner;
  final DateTime? startTime;
  final DateTime? createTime;
  final String type;

  /// Cancelled deal record
  Cancellation({
    required this.dealId,
    required this.reasons,
    this.comment,
    required this.cancelUser,
    required this.partner,
    this.startTime,
    this.createTime,
    required this.type
  });

  static Cancellation fromJson(Map<String, dynamic> json) {
    return Cancellation(
      dealId: json['deal_id'],
      comment: json['comment'],
      reasons: [for (var r in json['reasons']) Translation.fromFieldName('name', r)],
      cancelUser: Partner.fromJson(json['cancel_user']),
      partner: Partner.fromJson(json['partner']),
      startTime: json['started_at'] != null ? toUtc(json['started_at']) : null,
      createTime: toUtc(json['created_at']),
      type: json['type']
    );
  }

  static Future<Cancellation?> fetchById({
    required int id,
  }) async {
    var res = await Api().get(
      path: '/api/order/cancel/$id',
    );
    if (res?.success ?? false) {
      return Cancellation.fromJson(res!.data!['cancellation']);
    } else {
      getIt.get<Logger>().d(res?.message);
      return null;
    }
  }

  // 获取盲盒的取消内容
  static Future<Cancellation?> fetchByOrderId({
    required int orderId,
  }) async {
    final queries = {
      'order_id': orderId.toString()
    };
    var res = await Api().get(
      path: '/api/mystery_order/cancellation',
      queries: queries
    );
    if (res?.success ?? false) {
      return Cancellation.fromJson(res!.data!['cancellation']);
    } else {
      getIt.get<Logger>().d(res?.message);
      return null;
    }
  }
}
