import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../services/api.dart';
import '../../utils/toast.dart';

/// 陪審 API：Mystery 與 Deal 分路由（HK 後端）。
class JuryDisputeApi {
  static const _mysteryBase = '/api/jury/mystery';
  static const _dealBase = '/api/jury/deal';

  /// 與後端 `DealJuryService` / `MysteryJuryService` 拋出訊息一致
  static const juryCaseAlreadyOpen = 'jury_case_already_open';
  static const invitationNotPending = 'invitation_not_pending';
  static const invitationExpired = 'invitation_expired';

  static String _baseForKind(String kind) =>
      kind == 'deal' ? _dealBase : _mysteryBase;

  static void _toastJuryCaseAlreadyOpenNavigate() {
    final sl = AppLocalization.currentLocale ?? AppLocalization.defaultLocale;
    final l = lookupL10n(sl.locale);
    AppToast.info(l.juryCaseAlreadyOpenNavigate);
  }

  /// 開團訂單陪審：`POST /api/jury/deal/open`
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
    final raw = res.data!['case'];
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
    }
    return null;
  }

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
    final raw = res.data!['case'];
    if (raw is Map<String, dynamic>) {
      return raw;
    }
    if (raw is Map) {
      return Map<String, dynamic>.from(raw);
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
    final res = await Api().get(path: '$base/cases/$caseId');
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
