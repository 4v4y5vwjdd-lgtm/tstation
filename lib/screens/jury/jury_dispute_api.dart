import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../services/api.dart';
import '../../utils/toast.dart';

/// 陪審 API：Mystery 與 Deal 分路由（HK 後端）。
class JuryDisputeApi {
  static const _mysteryBase = '/api/jury/mystery';
  static const _dealBase = '/api/jury/deal';
  static const _disputeBase = '/api/dispute';

  /// 聚合入口：一次返回陪審路由 + 回應頁所需資料（`GET /api/dispute/deal/{dealId}/reply-context`）。
  static Future<Map<String, dynamic>?> getDealReplyContext(
      int dealId, {
        bool showErrorToast = false,
      }) async {
    final res = await Api().get(path: '$_disputeBase/deal/$dealId/reply-context');
    if (res == null || !res.success) {
      if (showErrorToast) {
        AppToast.alert(res?.message ?? '');
      }
      return null;
    }
    final data = res.data;
    if (data == null) {
      return null;
    }
    if (data is Map<String, dynamic>) {
      return data;
    }
    return Map<String, dynamic>.from(data as Map);
  }

  /// 聚合入口：一次返回陪審路由 + 回應頁所需資料（`GET /api/dispute/mystery/{mysteryOrderId}/reply-context`）。
  static Future<Map<String, dynamic>?> getMysteryReplyContext(
      int mysteryOrderId, {
        bool showErrorToast = false,
      }) async {
    final res = await Api().get(path: '$_disputeBase/mystery/$mysteryOrderId/reply-context');
    if (res == null || !res.success) {
      if (showErrorToast) {
        AppToast.alert(res?.message ?? '');
      }
      return null;
    }
    final data = res.data;
    if (data == null) {
      return null;
    }
    if (data is Map<String, dynamic>) {
      return data;
    }
    return Map<String, dynamic>.from(data as Map);
  }

  /// 與後端 `DealJuryService` / `MysteryJuryService` 拋出訊息一致
  static const juryCaseAlreadyOpen = 'jury_case_already_open';
  static const invitationNotPending = 'invitation_not_pending';
  static const invitationExpired = 'invitation_expired';

  static const String _kPartyConsentOpenJuryCase = '_open_jury_case';
  static const Map<String, dynamic> _partyConsentOpenJuryCaseResult = {
    _kPartyConsentOpenJuryCase: true,
  };

  /// [requestDealPartyConsent] / [requestMysteryPartyConsent] 在案已開時的返回值（見 [isPartyConsentResultOpenJuryCase]）；列表/入口僅在已開案時導向 [JuryPartyCaseScreen]。
  static bool isPartyConsentResultOpenJuryCase(Map<String, dynamic>? m) =>
      m != null && m[_kPartyConsentOpenJuryCase] == true;

  /// 當前用戶是否為發起「對方確認陪審」的一方（`requested_by_user_id`）。
  static bool isPartyConsentRequestedByUser(Map<String, dynamic> pr, int? userId) {
    if (userId == null) {
      return false;
    }
    final rid = pr['requested_by_user_id'];
    final r = rid is int ? rid : int.tryParse('$rid') ?? 0;

    return r == userId;
  }

  /// 與後端 `party_request.status` 一致（例如 `pending` = 待對方確認陪審）。
  static bool isPartyRequestMapPending(Map<String, dynamic>? m) {
    if (m == null) {
      return false;
    }
    final s = m['status']?.toString().toLowerCase().trim() ?? '';
    return s == 'pending';
  }

  static String _baseForKind(String kind) =>
      kind == 'deal' ? _dealBase : _mysteryBase;

  static void _toastJuryCaseAlreadyOpenNavigate() {
    final sl = AppLocalization.currentLocale ?? AppLocalization.defaultLocale;
    final l = lookupL10n(sl.locale);
    AppToast.info(l.juryCaseAlreadyOpenNavigate);
  }

  /// 對方確認陪審：`POST /api/jury/deal/party-consent/request`
  static Future<Map<String, dynamic>?> requestDealPartyConsent(
      int dealId, {
        String? supplementRemarks,
        List<String>? supplementImagesBase64,
      }) async {
    final payload = <String, dynamic>{'deal_id': dealId};
    if (supplementRemarks != null && supplementRemarks.trim().isNotEmpty) {
      payload['supplement_remarks'] = supplementRemarks.trim();
    }
    if (supplementImagesBase64 != null && supplementImagesBase64.isNotEmpty) {
      payload['supplement_images'] = supplementImagesBase64;
    }
    final res = await Api().post(
      path: '$_dealBase/party-consent/request',
      payload: payload,
    );
    if (res == null || !res.success) {
      final msg = res?.message ?? '';
      if (msg == juryCaseAlreadyOpen) {
        final existing = await getCaseByDeal(dealId, showErrorToast: false);
        if (existing != null) {
          _toastJuryCaseAlreadyOpenNavigate();
          return Map<String, dynamic>.from(_partyConsentOpenJuryCaseResult);
        }
      }
      AppToast.alert(msg);
      return null;
    }
    final raw = res.data!['party_request'];
    if (raw == null) {
      return null;
    }
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    return Map<String, dynamic>.from(raw as Map);
  }

  /// 後端僅回傳 **pending** 的請求；`party_request == null` 表示已回覆或尚無待確認。
  /// 返回 `true` 仍有待處理；`false` 明確無待處理；`null` 請求失敗（勿鎖定 UI）。
  static Future<bool?> getHasPendingPartyRequest({
    required String kind,
    int? dealId,
    int? mysteryOrderId,
  }) async {
    final path = kind == 'deal'
        ? '$_dealBase/party-consent/by-deal/$dealId'
        : '$_mysteryBase/party-consent/by-order/$mysteryOrderId';
    final res = await Api().get(path: path);
    if (res == null || !res.success) {
      return null;
    }
    final raw = res.data!['party_request'];
    if (raw == null) {
      return false;
    }
    if (raw is Map<String, dynamic>) {
      return isPartyRequestMapPending(raw);
    }
    if (raw is Map) {
      return isPartyRequestMapPending(Map<String, dynamic>.from(raw));
    }
    return true;
  }

  /// `GET /api/jury/deal/party-consent/by-deal/{dealId}`
  static Future<Map<String, dynamic>?> getPartyRequestByDeal(int dealId, {bool showErrorToast = false}) async {
    final res = await Api().get(path: '$_dealBase/party-consent/by-deal/$dealId');
    if (res == null || !res.success) {
      if (showErrorToast) {
        AppToast.alert(res?.message ?? '');
      }
      return null;
    }
    final raw = res.data!['party_request'];
    if (raw == null) {
      return null;
    }
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    return Map<String, dynamic>.from(raw as Map);
  }

  /// `GET /api/jury/mystery/party-consent/by-order/{mysteryOrderId}`
  static Future<Map<String, dynamic>?> getPartyRequestByOrder(int mysteryOrderId, {bool showErrorToast = false}) async {
    final res = await Api().get(path: '$_mysteryBase/party-consent/by-order/$mysteryOrderId');
    if (res == null || !res.success) {
      if (showErrorToast) {
        AppToast.alert(res?.message ?? '');
      }
      return null;
    }
    final raw = res.data!['party_request'];
    if (raw == null) {
      return null;
    }
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    return Map<String, dynamic>.from(raw as Map);
  }

  /// `POST /api/jury/deal/party-consent/{id}/respond`
  /// 拒絕陪審時 [password] 必填（與後端校驗登入密碼一致）。
  static Future<Map<String, dynamic>?> respondDealPartyConsent(
      int partyRequestId,
      bool accept, {
        String? password,
        String? supplementRemarks,
        List<String>? supplementImagesBase64,
      }) async {
    final payload = <String, dynamic>{'accept': accept};
    if (!accept && password != null && password.isNotEmpty) {
      payload['password'] = password;
    }
    if (accept && supplementRemarks != null && supplementRemarks.trim().isNotEmpty) {
      payload['supplement_remarks'] = supplementRemarks.trim();
    }
    if (accept && supplementImagesBase64 != null && supplementImagesBase64.isNotEmpty) {
      payload['supplement_images'] = supplementImagesBase64;
    }
    final res = await Api().post(
      path: '$_dealBase/party-consent/$partyRequestId/respond',
      payload: payload,
    );
    if (res == null || !res.success) {
      AppToast.alert(res?.message ?? '');
      return null;
    }
    return Map<String, dynamic>.from(res.data ?? {});
  }

  /// Mystery：`POST /api/jury/mystery/party-consent/request`
  static Future<Map<String, dynamic>?> requestMysteryPartyConsent(
      int mysteryOrderId, {
        String? supplementRemarks,
        List<String>? supplementImagesBase64,
      }) async {
    final payload = <String, dynamic>{'mystery_order_id': mysteryOrderId};
    if (supplementRemarks != null && supplementRemarks.trim().isNotEmpty) {
      payload['supplement_remarks'] = supplementRemarks.trim();
    }
    if (supplementImagesBase64 != null && supplementImagesBase64.isNotEmpty) {
      payload['supplement_images'] = supplementImagesBase64;
    }
    final res = await Api().post(
      path: '$_mysteryBase/party-consent/request',
      payload: payload,
    );
    if (res == null || !res.success) {
      final msg = res?.message ?? '';
      if (msg == juryCaseAlreadyOpen) {
        final existing = await getCaseByOrder(mysteryOrderId, showErrorToast: false);
        if (existing != null) {
          _toastJuryCaseAlreadyOpenNavigate();
          return Map<String, dynamic>.from(_partyConsentOpenJuryCaseResult);
        }
      }
      AppToast.alert(msg);
      return null;
    }
    final raw = res.data!['party_request'];
    if (raw == null) {
      return null;
    }
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    return Map<String, dynamic>.from(raw as Map);
  }

  static Future<Map<String, dynamic>?> respondMysteryPartyConsent(
      int partyRequestId,
      bool accept, {
        String? password,
        String? supplementRemarks,
        List<String>? supplementImagesBase64,
      }) async {
    final payload = <String, dynamic>{'accept': accept};
    if (!accept && password != null && password.isNotEmpty) {
      payload['password'] = password;
    }
    if (accept && supplementRemarks != null && supplementRemarks.trim().isNotEmpty) {
      payload['supplement_remarks'] = supplementRemarks.trim();
    }
    if (accept && supplementImagesBase64 != null && supplementImagesBase64.isNotEmpty) {
      payload['supplement_images'] = supplementImagesBase64;
    }
    final res = await Api().post(
      path: '$_mysteryBase/party-consent/$partyRequestId/respond',
      payload: payload,
    );
    if (res == null || !res.success) {
      AppToast.alert(res?.message ?? '');
      return null;
    }
    return Map<String, dynamic>.from(res.data ?? {});
  }

  /// 開團訂單陪審：`POST /api/jury/deal/open`（等同發起對方確認陪審；成功時返回 `party_request`）
  static Future<Map<String, dynamic>?> openDealCase(int dealId) async {
    final res = await Api().post(
      path: '$_dealBase/open',
      payload: {'deal_id': dealId},
    );
    if (res == null || !res.success) {
      final msg = res?.message ?? '';
      if (msg == juryCaseAlreadyOpen) {
        final existing = await getCaseByDeal(dealId, showErrorToast: false);
        if (existing != null) {
          _toastJuryCaseAlreadyOpenNavigate();
          return existing;
        }
      }
      AppToast.alert(msg);
      return null;
    }
    final blob = res.data;
    if (blob != null && blob is Map) {
      final map = Map<String, dynamic>.from(blob as Map);
      final pr = map['party_request'];
      if (pr is Map<String, dynamic>) {
        return pr;
      }
      if (pr is Map) {
        return Map<String, dynamic>.from(pr);
      }
    }
    return null;
  }

  /// Mystery：`POST /api/jury/mystery/open`（同上）
  static Future<Map<String, dynamic>?> openCase(int mysteryOrderId) async {
    final res = await Api().post(
      path: '$_mysteryBase/open',
      payload: {'mystery_order_id': mysteryOrderId},
    );
    if (res == null || !res.success) {
      final msg = res?.message ?? '';
      if (msg == juryCaseAlreadyOpen) {
        final existing = await getCaseByOrder(mysteryOrderId, showErrorToast: false);
        if (existing != null) {
          _toastJuryCaseAlreadyOpenNavigate();
          return existing;
        }
      }
      AppToast.alert(msg);
      return null;
    }
    final blob = res.data;
    if (blob != null && blob is Map) {
      final map = Map<String, dynamic>.from(blob as Map);
      final pr = map['party_request'];
      if (pr is Map<String, dynamic>) {
        return pr;
      }
      if (pr is Map) {
        return Map<String, dynamic>.from(pr);
      }
    }
    return null;
  }

  static Future<Map<String, dynamic>?> getCaseByDeal(
      int dealId, {
        bool showErrorToast = true,
      }) async {
    final res = await Api().get(path: '$_dealBase/by-deal/$dealId');
    if (res == null || !res.success) {
      if (showErrorToast) {
        AppToast.alert(res?.message ?? '');
      }
      return null;
    }
    final raw = res.data!['case'];
    if (raw == null) {
      return null;
    }
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    return Map<String, dynamic>.from(raw as Map);
  }

  static Future<Map<String, dynamic>?> getCaseByOrder(
      int mysteryOrderId, {
        bool showErrorToast = true,
      }) async {
    final res = await Api().get(path: '$_mysteryBase/by-order/$mysteryOrderId');
    if (res == null || !res.success) {
      if (showErrorToast) {
        AppToast.alert(res?.message ?? '');
      }
      return null;
    }
    final raw = res.data!['case'];
    if (raw == null) {
      return null;
    }
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    return Map<String, dynamic>.from(raw as Map);
  }

  static Future<List<Map<String, dynamic>>> listMyActiveDuties() async {
    final res = await Api().get(path: '/api/jury/my-duties');
    if (res == null || !res.success) {
      return const [];
    }
    final raw = res.data?['duties'];
    if (raw is! List) {
      return const [];
    }
    return raw
        .whereType<Map>()
        .map((e) => Map<String, dynamic>.from(e))
        .toList();
  }

  static Future<Map<String, dynamic>?> getCaseDetail(int caseId, {String kind = 'mystery'}) async {
    final base = _baseForKind(kind);
    final res = await Api().get(path: '$base/cases/$caseId');
    if (res == null || !res.success) {
      AppToast.alert(res?.message ?? '');
      return null;
    }
    final raw = res.data!['case'];
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    return Map<String, dynamic>.from(raw as Map);
  }

  static Future<String?> getCaseDetailRole(int caseId, {String kind = 'mystery'}) async {
    final base = _baseForKind(kind);
    final res = await Api().get(path: '$base/cases/$caseId/role');
    if (res == null || !res.success) {
      return null;
    }
    return res.data!['role'] as String?;
  }

  /// 當前用戶單條邀請詳情（含 [status]），用於通知再次進入時刷新；失敗不彈 Toast。
  static Future<Map<String, dynamic>?> getInvitation(int invitationId, {String kind = 'mystery'}) async {
    final base = _baseForKind(kind);
    final res = await Api().get(path: '$base/invitations/$invitationId');
    if (res == null || !res.success) {
      return null;
    }
    final raw = res.data!['invitation'];
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return null;
  }

  /// 答覆陪審邀請（接受／不接受）。成功時 [invitation] 非空；失敗時不彈 Toast，由調用方處理（例如已接受後再進頁需改跳案件）。
  static Future<({Map<String, dynamic>? invitation, String? failMessage})> respondInvitation(
      int invitationId,
      bool accept, {
        String kind = 'mystery',
      }) async {
    final base = _baseForKind(kind);
    final res = await Api().post(
      path: '$base/invitations/$invitationId/respond',
      payload: {'accept': accept},
    );
    if (res == null || !res.success) {
      return (invitation: null, failMessage: res?.message);
    }
    final raw = res.data!['invitation'];
    Map<String, dynamic>? map;
    if (raw is Map<String, dynamic>) {
      map = raw;
    } else if (raw is Map) {
      map = Map<String, dynamic>.from(raw);
    }
    return (invitation: map, failMessage: null);
  }

  static Future<Map<String, dynamic>?> submitVote(
      int caseId,
      String voteFor, {
        String kind = 'mystery',
        required String voteReason,
      }) async {
    final base = _baseForKind(kind);
    final res = await Api().post(
      path: '$base/cases/$caseId/vote',
      payload: {
        'vote_for': voteFor,
        'vote_reason': voteReason,
      },
    );
    if (res == null || !res.success) {
      AppToast.alert(res?.message ?? '');
      return null;
    }
    AppToast.success(res.message);
    final raw = res.data!['case'];
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return null;
  }
}
