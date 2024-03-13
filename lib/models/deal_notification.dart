import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../services/api.dart';
import '../utils/misc.dart';
import '../utils/toast.dart';
import 'order.dart';
import 'paginated_data.dart';
import 'translation.dart';

class DealNotification {
  final int id;
  final Translation text;
  final bool isRead;
  final Order order;
  final DateTime createdAt;

  DealNotification({
    required this.id,
    required this.text,
    required this.isRead,
    required this.order,
    required this.createdAt,
  });

  static DealNotification fromJson(Map<String, dynamic> json) {
    return DealNotification(
      id: json['id'],
      text: Translation.fromFieldName('name', json['notice']),
      isRead: json['read'] == 1,
      order: Order.fromJson(json['deal']),
      createdAt: toUtc(json['created_at']),
    );
  }

  static Future<PaginatedData<List<DealNotification>>?> fetch({
    int page = 1,
  }) async {
    var res = await Api().get(
      path: '/api/notification',
      queries: {
        'page': page.toString(),
      },
    );

    if (res?.success ?? false) {
      return PaginatedData.fromDealResponse(
        res!.data!,
        [for (var notif in res.data!['data']) DealNotification.fromJson(notif)],
      );
    }
    return null;
  }

  static Future<void> read(
    BuildContext context, {
    int? id,
  }) async {
    var res = await Api().get(
      path: id != null ? '/api/notification/read/$id' : '/api/notification/read',
    );
    if (!(res?.success ?? true)) {
      if (!context.mounted) return;
      AppToast.alert(res!.message);
    }
  }

  static Future<int> count() async {
    var res = await Api().get(
      path: '/api/notification/count',
    );
    if (res?.success ?? false) {
      return res!.data!['counts'];
    }
    return 0;
  }
}
