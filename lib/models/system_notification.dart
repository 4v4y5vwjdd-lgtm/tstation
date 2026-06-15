
import 'package:logger/logger.dart';

import '../config/definition.dart';
import '../screens/authentication/authentication_screen.dart';
import '../services/api.dart';
import '../utils/misc.dart';
import '../utils/toast.dart';
import 'paginated_data.dart';
import 'unread_counts.dart';

const NOTIFIABLE_TYPE_USER_VERIFY = 'user_verify';
const NOTIFIABLE_TYPE_REFUND = 'refund';
const NOTIFIABLE_TYPE_DEAL_REPORT = 'deal_report';
const NOTIFIABLE_TYPE_USER_REPORT = 'user_report';
const NOTIFIABLE_TYPE_MYSTERY_REPORT = 'mystery_report';
const NOTIFIABLE_TYPE_MYSTERY_CANCEL = 'mystery_cancel';
/// 陪審邀請（後端 `JuryInviteNotifier::NOTIFIABLE_TYPE_JURY_INVITE`）
const NOTIFIABLE_TYPE_JURY_INVITE = 'jury_invite';
/// 對方確認是否同意陪審介入（後端 `JuryPartyConsentNotifier::NOTIFIABLE_TYPE`）
const NOTIFIABLE_TYPE_JURY_PARTY_CONSENT = 'jury_party_consent';
/// 陪審裁決結果（後端 `JuryPartyConsentNotifier::NOTIFIABLE_TYPE_CASE_VERDICT`）
const NOTIFIABLE_TYPE_JURY_CASE_VERDICT = 'jury_case_verdict';
const NOTIFIABLE_TYPE_MEETING_SCHEDULE = 'meeting_schedule';
const NOTIFIABLE_TYPE_MANUAL_PUSH = 'ManualPush';
const NOTIFIABLE_TYPE_ACTIVITY = 'activity';
const NOTIFIABLE_TYPE_TASK_REMINDER = 'task_reminder';
const NOTIFIABLE_TYPE_SYSTEM = 'system';
class SystemNotification {
  final int id;
  final String title;
  final String notice;
  final int userId;
  DateTime? readAt;
  final int? notifiableId;
  final String notifiableType;
  final String? actionType;
  final Map<String, dynamic>? actionData;
  final DateTime createdAt;
  SystemNotification({
    required this.id,
    required this.title,
    required this.notice,
    required this.userId,
    this.notifiableId,
    required this.notifiableType,
    this.actionType,
    this.actionData,
    this.readAt,
    required this.createdAt
  });

  factory SystemNotification.fromJson(Map<String, dynamic> json) {
    getIt.get<Logger>().i(json);
    Map<String, dynamic>? actionData;
    final rawAction = json['action_data'];
    if (rawAction is Map<String, dynamic>) {
      actionData = rawAction;
    } else if (rawAction is Map) {
      actionData = Map<String, dynamic>.from(rawAction);
    }
    return SystemNotification(
      id: json['id'],
      title: json['title'],
      notice: json['notice'],
      userId: json['user_id'],
      createdAt: DateTime.parse(json['created_at']),
      readAt: json['read'] == null ? null : toUtc(json['read']),
      notifiableType: json['notifiable_type']?.toString() ?? '',
      notifiableId: json['notifiable_id'],
      actionType: json['action_type']?.toString(),
      actionData: actionData,
    );
  }

  static Future<int?> read({
    required int id,
    bool notice = false
  }) async {
    Map<String, String?>? queries;
    if(notice){
      queries = {
        'notice': '1'
      };
    }
    var res = await Api().get(
        path: 'api/notification/system/read/$id',
        queries: queries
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

  static int? _partyRequestIdFromActionData(Map<String, dynamic>? ad) {
    if (ad == null) {
      return null;
    }
    final v = ad['party_request_id'];
    if (v is int) {
      return v;
    }
    return int.tryParse('$v');
  }

  static bool _matchesJuryPartyConsent(
      SystemNotification n,
      String kind,
      int? dealId,
      int? mysteryOrderId,
      int? partyRequestId,
      ) {
    if (n.notifiableType != NOTIFIABLE_TYPE_JURY_PARTY_CONSENT) {
      return false;
    }
    final ad = n.actionData;
    if (ad == null) {
      return false;
    }
    final adPr = _partyRequestIdFromActionData(ad);
    if (partyRequestId != null && partyRequestId > 0 && adPr != null && adPr == partyRequestId) {
      return true;
    }
    final rawKind = ad['kind']?.toString() ?? '';
    final k = rawKind.isNotEmpty ? rawKind : 'deal';
    if (k != kind) {
      return false;
    }
    if (kind == 'deal') {
      final d = ad['deal_id'];
      final did = d is int ? d : int.tryParse('$d');
      return did != null && dealId != null && did == dealId;
    }
    final mo = ad['mystery_order_id'];
    final oid = mo is int ? mo : int.tryParse('$mo');
    return oid != null && mysteryOrderId != null && oid == mysteryOrderId;
  }

  /// 未讀優先、同狀態取較新建立時間。
  static int _compareJuryConsentPreferUnreadThenNewest(SystemNotification a, SystemNotification b) {
    final aUnread = a.readAt == null;
    final bUnread = b.readAt == null;
    if (aUnread != bUnread) {
      return aUnread ? -1 : 1;
    }
    return b.createdAt.compareTo(a.createdAt);
  }

  /// 在最近若干頁系統通知中查找 [NOTIFIABLE_TYPE_JURY_PARTY_CONSENT]，供列表等入口與「點通知」共用同一 [SystemNotification]。
  ///
  /// 優先以 [partyRequestId] 對齊 [action_data.party_request_id]；否則以 [kind] + 訂單 id 對齊。
  static Future<SystemNotification?> findJuryPartyConsentNotification({
    required String kind,
    int? dealId,
    int? mysteryOrderId,
    int? partyRequestId,
    int maxPages = 2,
  }) async {
    final matches = <SystemNotification>[];
    var page = 1;
    while (page <= maxPages) {
      final res = await fetch(page: page);
      if (res == null) {
        break;
      }
      for (final n in res.data) {
        if (_matchesJuryPartyConsent(n, kind, dealId, mysteryOrderId, partyRequestId)) {
          matches.add(n);
        }
      }
      if (page >= res.lastPage || !res.hasNextPage()) {
        break;
      }
      page++;
    }
    if (matches.isEmpty) {
      return null;
    }
    matches.sort(_compareJuryConsentPreferUnreadThenNewest);
    return matches.first;
  }
}