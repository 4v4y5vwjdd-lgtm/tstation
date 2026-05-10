import 'package:logger/logger.dart';
import '../config/definition.dart';
import '../services/api.dart';
import '../utils/toast.dart';
import 'deal_notification.dart';
import 'system_notification.dart';
import 'paginated_data.dart';
import 'unread_counts.dart';

class AppNotification {
  
  final String type;
  
  final dynamic notification;

  AppNotification({
    required this.type,
    this.notification,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    // getIt.get<Logger>().i(json);
    return AppNotification(
      type: json['type'],
      notification: json['type'] != 'system' ? DealNotification.fromJson(json['notification']) : SystemNotification.fromJson(json['notification'])
    );
  }

  static Future<PaginatedData<List<AppNotification>>?> fetch({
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
        [for (var notif in res.data!['data']) AppNotification.fromJson(notif)],
      );
    }
    return null;
  }

  static Future<int?> readAll() async {
    var res = await Api().get(
      path: 'api/notification/all/read',
    );
    if (!(res?.success ?? true)) {
      AppToast.alert(res!.message);
    } else {
      var unreadCounts = UnreadCounts.fromJson(res!.data!);
      Global.updateCounts(unreadCounts);
      return res!.data!['counts'];
    }
    return null;
  }
}