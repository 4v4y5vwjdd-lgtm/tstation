
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../config/definition.dart';
import '../screens/authentication/authentication_screen.dart';
import '../services/api.dart';
import '../utils/misc.dart';
import '../utils/toast.dart';
import 'mystery_order.dart';
import 'order.dart';
import 'paginated_data.dart';
import 'translation.dart';
import 'unread_counts.dart';

class DealNotification {
  final int id;
  final int? cancelId;
  final int noticeId;
  final Translation text;
  final bool mystery;
  final dynamic order;
  DateTime? readAt;
  final DateTime createdAt;

  DealNotification({
    required this.id,
    this.cancelId,
    required this.noticeId,
    required this.text,
    this.readAt,
    required this.order,
    required this.mystery,
    required this.createdAt,
  });

  static DealNotification fromJson(Map<String, dynamic> json) {
    // GetIt.instance.get<Logger>().i(json);
    try{
      return DealNotification(
        id: json['id'],
        cancelId: json['cancel_id'],
        text: Translation.fromFieldName('name', json['notice']),
        noticeId: json['notice']['id'],
        readAt: json['read'] == null ? null : toUtc(json['read']),
        order: json['deal'] == null ? null :
        json['mystery'] == 0? Order.fromJson(json['deal']) : MysteryOrder.fromJson(json['deal']),
        createdAt: toUtc(json['created_at']),
        mystery: json['mystery'] == 1,
      );
    }catch(e,s){
      GetIt.instance.get<Logger>().i(json);
      GetIt.instance.get<Logger>().e(e, stackTrace: s);
      throw Error();
    }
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
      // getIt.get<Logger>().d(res!.data!['data']);
      return PaginatedData.fromDealResponse(
        res!.data!,
        [for (var notif in res.data!['data']) DealNotification.fromJson(notif)],
      );
    }
    return null;
  }

  static Future<DealNotification?> getNotification({required int noticeId}) async {
    var res = await Api().get(
      path: '/api/notification/$noticeId',
    );
    try{
      if (res?.success ?? false) {
        return DealNotification.fromJson(res!.data!['data']);
      }
      return null;
    }catch(e){
      GetIt.instance.get<Logger>().e(e.toString(), error: e);
      return null;
    }
  }

  static Future<int?> read({
    int? id,
    int? dealId,
    int? noticeId,
    bool mystery = false,
    bool notice = false,
  }) async {
    Map<String, String> query = {
      'mystery': mystery ? '1' : '0',
      'notice': notice ? '1' : '0'
    };
    if (id != null) {
      query = {
        'id': id.toString(),
        'mystery': mystery ? '1' : '0',
        'notice': notice ? '1' : '0'
      };
    }
    var res = await Api().get(
      path: dealId != null && noticeId != null ? '/api/notification/read/$dealId/$noticeId' : '/api/notification/read',
      queries: query,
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

  static Future<int> count() async {
    var res = await Api().get(
      path: '/api/notification/count',
    );
    if (res?.success ?? false) {
      var unreadCounts = UnreadCounts.fromJson(res!.data!);
      Global.updateCounts(unreadCounts);
      return res!.data!['counts'];
    }
    return 0;
  }
}
