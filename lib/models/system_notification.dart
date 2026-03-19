
import 'package:logger/logger.dart';

import '../screens/authentication/authentication_screen.dart';
import '../services/api.dart';
import '../utils/misc.dart';
import '../utils/toast.dart';
import 'paginated_data.dart';

const NOTIFIABLE_TYPE_USER_VERIFY = 'user_verify';
const NOTIFIABLE_TYPE_REFUND = 'refund';
const NOTIFIABLE_TYPE_DEAL_REPORT = 'deal_report';
const NOTIFIABLE_TYPE_USER_REPORT = 'user_report';
const NOTIFIABLE_TYPE_MYSTERY_REPORT = 'mystery_report';
const NOTIFIABLE_TYPE_MYSTERY_CANCEL = 'mystery_cancel';
class SystemNotification {
  final int id;
  final String title;
  final String notice;
  final int userId;
  DateTime? readAt;
  final int? notifiableId;
  final String notifiableType;
  final DateTime createdAt;
  SystemNotification({
    required this.id,
    required this.title,
    required this.notice,
    required this.userId,
    this.notifiableId,
    required this.notifiableType,
    this.readAt,
    required this.createdAt
  });

  factory SystemNotification.fromJson(Map<String, dynamic> json) {
    getIt.get<Logger>().i(json);
    return SystemNotification(
      id: json['id'],
      title: json['title'],
      notice: json['notice'],
      userId: json['user_id'],
      createdAt: DateTime.parse(json['created_at']),
      readAt: json['read'] == null ? null : toUtc(json['read']),
      notifiableType: json['notifiable_type'],
      notifiableId: json['notifiable_id']
    );
  }

  static Future<int?> read({
    required int id
  }) async {
    var res = await Api().get(
      path: 'api/notification/system/read/$id',
    );
    if (!(res?.success ?? true)) {
      AppToast.alert(res!.message);
    } else {
      return res!.data!['counts'];
    }
    return null;
  }

  static Future<PaginatedData<List<SystemNotification>>?> fetch({int page = 1})async{
    var res = await Api().get(
      path: '/api/notification/system',
      queries: {
        'page': page.toString(),
      },
    );

    if (res?.success ?? false) {
      return PaginatedData.fromDealResponse(
        res!.data!,
        [for (var notif in res.data!['data']) SystemNotification.fromJson(notif)],
      );
    }
    return null;
  }

  static Future<SystemNotification?> getNotification(int? notificationId)async{
    if(notificationId == null)return null;
    var res = await Api().get(
      path: '/api/notification/system/$notificationId',
    );
    if (res?.success ?? false) {
      return SystemNotification.fromJson(res!.data!['notification']);
    }
    return null;
  }
}