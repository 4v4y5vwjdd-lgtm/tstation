import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../../../utils/toast.dart';
import '../config/definition.dart';
import '../enums/order_status.dart';
import '../enums/payment_type.dart';
import '../enums/user_verify_status.dart';
import '../l10n/l10n.dart';
import '../screens/idle_goods_screen/profile/mine_provider.dart';
import '../services/api.dart';
import '../services/local_storage.dart';
import '../services/push_notification_service.dart';
import '../utils/common.dart';
import '../utils/deal_factory.dart';
import '../utils/fileio.dart';
import '../utils/misc.dart';
import '../utils/webview_cookies.dart';
import 'cancellation.dart';
import 'mystery_order.dart';
import 'order.dart';
import 'paginated_data.dart';
import 'payment.dart';
import 'tag.dart';
import 'transaction_summary.dart';
import 'user_title.dart';

final Logger _logger = GetIt.instance.get<Logger>();

class User {
  User({String? token, required LocalStorage lstorage}) : _lstorage = lstorage {
    _token = token;
    _loggedIn = _token != null && _token != '';
  }

  /// Create user with the access token read from local storage/shared preference.
  static Future<User> fromLocal({required LocalStorage lstorage}) async {
    return User(token: await lstorage.read(key: 'userToken'), lstorage: lstorage);
  }

  String? get token => _token;
  bool get isLoggedIn => _loggedIn;

  bool get isMembership => membershipEndAt != null && membershipEndAt!.isAfter(DateTime.now());
  bool get hasMembership => membershipEndAt != null && isLoggedIn;
  int? id;
  String username = '';
  String? lastname;
  String? firstname;
  UserTitle? title;
  String? dob;
  String registerDate = '1980-01-01';
  String? email;
  String? description;
  String avatar = '';
  File? avatarImage;
  List<Tag>? interest;
  Map<String, dynamic> statusCount = {};
  String phoneCountryCode = '';
  String phoneNumber = '';
  bool showAge = false;
  bool showTitle = false;
  bool? hasPassword;
  double balance = 0;
  bool banned = false;
  bool active = true;

  /// 封禁（ban=1）或未激活（status=0）
  bool get isAccountRestricted => banned || !active;
  bool canPost = false;
  bool canApply= false;
  UserVerifyStatus kyc = UserVerifyStatus.pending;
  UserVerifyStatus withdrawStatus = UserVerifyStatus.pending;
  num cvBalance = 0;
  /// 對應本庫 users.jieb_activated（接 B 獎勵任務完成時間）。
  DateTime? jiebActivatedAt;
  DateTime? membershipEndAt;

  /// 當前資格統計週期結束時間（未獲得認證前由後端下發，用於「我的」倒計時）。
  DateTime? qualifiedWindowEndsAt;
  DateTime? qualifiedWindowStartedAt;

  int qualifiedBuyCompleted = 0;

  int qualifiedBuyRequired = 5;

  int qualifiedSellCompleted = 0;

  int qualifiedSellRequired = 5;

  int qualifiedOrdersCompleted = 0;

  int qualifiedOrdersRequired = 5;

  /// 對應本庫 users.jieb_qualified（由 Web 端直接寫入）。
  bool jiebQualified = false;

  /// 對應本庫 `users.user_type`（`member_types.id`，1 基本、2 尊享）。
  int? userType;

  bool get isBasicMember => userType == 1;

  bool get jiebRedCheckVerified =>
      jiebActivatedAt != null && jiebQualified;

  bool get isKycConfirmed => kyc == UserVerifyStatus.confirmed;

  String? _token;
  String? fcm_token;
  late bool _loggedIn;
  late final LocalStorage _lstorage;

  /// User actions

  void login({required String token, bool remember = true}) {
    _token = token;
    _loggedIn = true;
    if (remember) _lstorage.write(key: 'userToken', value: token);
  }

  Future<void> logout() async {
    GetIt.instance.get<MineProvider>().reset();
    await Api()
        .get(
      path: '/api/user/logout',
    )
        ?.then((res) {
      AppToast.success(res.message);
    });
    await clearEmbeddedWebViewCookies();
    _token = null;
    id = null;
    _loggedIn = false;
    userType = null;
    jiebActivatedAt = null;
    qualifiedWindowEndsAt = null;
    qualifiedWindowStartedAt = null;
    qualifiedBuyCompleted = 0;
    qualifiedBuyRequired = 5;
    qualifiedSellCompleted = 0;
    qualifiedSellRequired = 5;
    qualifiedOrdersCompleted = 0;
    qualifiedOrdersRequired = 5;
    jiebQualified = false;
    _lstorage.delete(key: 'userToken');
    try {
      await PushNotificationService.deleteToken();
    } catch (e) {
      debugPrint('FCM delete token failed: $e');

    }
    await Future.delayed(
      const Duration(milliseconds: 500),
    );


  }

  // 注销账号
  Future<bool> termination({required String password}) async{
    final res = await Api()
        .post(path: '/api/user/termination', queries: {'password': password});
    if(res?.success ?? false){
      _token = null;
      id = null;
      _loggedIn = false;
      userType = null;
      jiebActivatedAt = null;
      qualifiedWindowEndsAt = null;
      qualifiedWindowStartedAt = null;
      qualifiedBuyCompleted = 0;
      qualifiedBuyRequired = 5;
      qualifiedSellCompleted = 0;
      qualifiedSellRequired = 5;
      qualifiedOrdersCompleted = 0;
      qualifiedOrdersRequired = 5;
      jiebQualified = false;
      await _lstorage.delete(key: 'userToken');
      await PushNotificationService.deleteToken();
      await clearEmbeddedWebViewCookies();
      return true;
    }
    AppToast.alert(res!.message);
    return false;
  }

  static Future<void> initialize(
      BuildContext context,
      ) async {
    final user = GetIt.instance.get<User>();
    if (user.isLoggedIn) {
      try {
        await user.fetchUserData(context);
      } catch (_) {
        return;
      }
    }
  }

  Future<Map<String, dynamic>> fetchDeclinedDetails() async {
    var res = await Api().get(
      path: '/api/report/declined/user/$id',
    );
    _logger.d(res?.data);
    if (res?.success ?? false) {
      banned = res!.data!['ban'] == 1;
      active = res.data!['status'] == 1;
      return res.data!;
    }
    return {};
  }

  Future<void> updateUserStatus() async {
    var res = await Api().get(
      path: '/api/user/status/$id',
    );
    if (res?.success ?? false) {
      banned = res!.data!['ban'] == 1;
      active = res.data!['status'] == 1;
      canPost = res.data!['can_post'] == 1;
      canApply = res.data!['can_apply'] == 1;
      kyc = VerifyStatusX.fromString(res.data!['kyc']);
      withdrawStatus = VerifyStatusX.fromString(res.data!['withdraw_status']);
      membershipEndAt = res.data!['membership_end'] == null ? null : toUtc(res.data!['membership_end']);
    }
  }

  Future<void> fetchUserData(
      BuildContext context,
      ) async {
    try {

      final results = await Future.wait([
        Api().get(path: '/api/user',)!,
        getMyStatusCount(),
        GetIt.instance.get<LocalStorage>().read(key: 'lang')
      ]);

      var res =  results[0] as DealResponse?;
      if (res == null) return; // No internet connection
      if (res.details.status == 401) {
        // Logout when unauthenticated
        _token = null;
        id = null;
        _loggedIn = false;
        userType = null;
        jiebActivatedAt = null;
        qualifiedWindowEndsAt = null;
        qualifiedWindowStartedAt = null;
        qualifiedBuyCompleted = 0;
        qualifiedBuyRequired = 5;
        qualifiedSellCompleted = 0;
        qualifiedSellRequired = 5;
        qualifiedOrdersCompleted = 0;
        qualifiedOrdersRequired = 5;
        jiebQualified = false;
        _lstorage.delete(key: 'userToken');
        if(context.mounted){
          AppToast.alert(L10n.of(context)!.logout);
        }
        return;
      }

      Map<String, dynamic> userData = res.data!['user'];
      // _logger.d(toLocale(userData['created_at']).toString());
      // _logger.i(userData);
      id = userData['id'];
      username = userData['username'];
      lastname = userData['lastname'];
      firstname = userData['firstname'];
      title = UserTitle.fromJson(userData['title']);
      showTitle = userData['show_title'] == 1;
      dob = userData['dob'];
      showAge = userData['show_age'] == 1;
      email = userData['email'];
      phoneCountryCode = userData['isd_code']?.toString().trim() ?? '';
      phoneNumber = userData['phone']?.toString().trim() ?? '';
      description = userData['des'];
      avatar = userData['photo_url'];
      hasPassword = userData['has_password'];
      balance = double.parse((userData['balance'] ?? 0).toString());
      banned = userData['ban'] == 1;
      active = userData['status'] == 1;
      canApply = userData['can_apply'] == 1;
      canPost = userData['can_post'] == 1;
      fcm_token = userData['fcm_token'];
      registerDate = toLocale(userData['created_at']).toString();
      kyc = VerifyStatusX.fromString(userData['kyc']);
      withdrawStatus = VerifyStatusX.fromString(userData['withdraw_status']);
      membershipEndAt = userData['membership_end'] == null ? null : toUtc(userData['membership_end']);
      cvBalance = userData['cv_balance'];
      jiebActivatedAt = _parseQualifiedTimestamp(
        userData['jieb_activated'] ?? userData['qualified'],
      );
      qualifiedWindowEndsAt =
          _parseQualifiedTimestamp(userData['qualified_window_ends_at']);
      qualifiedWindowStartedAt =
          _parseQualifiedTimestamp(userData['qualified_window_started_at']);
      qualifiedBuyCompleted =
          int.tryParse((userData['qualified_buy_completed'] ?? userData['qualified_pay_completed'])?.toString() ?? '') ??
              0;
      qualifiedBuyRequired =
          int.tryParse((userData['qualified_buy_required'] ?? userData['qualified_pay_required'])?.toString() ?? '') ??
              5;
      qualifiedSellCompleted =
          int.tryParse((userData['qualified_sell_completed'] ?? userData['qualified_receive_completed'])?.toString() ?? '') ??
              0;
      qualifiedSellRequired =
          int.tryParse((userData['qualified_sell_required'] ?? userData['qualified_receive_required'])?.toString() ?? '') ??
              5;
      qualifiedOrdersCompleted =
          int.tryParse(userData['qualified_orders_completed']?.toString() ?? '') ??
              (qualifiedBuyCompleted + qualifiedSellCompleted);
      qualifiedOrdersRequired =
          int.tryParse(userData['qualified_orders_required']?.toString() ?? '') ??
              (qualifiedBuyRequired + qualifiedSellRequired);
      if (jiebActivatedAt != null) {
        qualifiedWindowEndsAt = null;
      }
      final jq = userData['jieb_qualified'];
      jiebQualified =
          jq == 1 || jq == true || jq == '1' || jq?.toString() == '1';
      userType = int.tryParse(userData['user_type']?.toString() ?? '');
      try{
        if(!kIsWeb){
          final currentDeviceToken = await PushNotificationService.fetchUserToken().timeout(Duration(seconds: 10));
          if(currentDeviceToken == null){
            _logger.d('FCM Token 获取失败');
          }
          if (currentDeviceToken != null && currentDeviceToken !=  fcm_token) {
            final  res = await Api().post(
                path: '/api/user/fcm-token',
                payload: {'fcm_token': currentDeviceToken}
            );

            if (res?.success ?? false) {
              fcm_token = currentDeviceToken;
            }
          }
        }
      }catch(e, s){
        _logger.e(e, stackTrace: s);
      }
      // 同步语言
      var lang = results[2] as String?;
      var locale = parseLocale(lang);
      if(userData['locale'] == null ||  locale != userData['locale']){
        updateLocale(locale);
      }

      getAcatarImage(userData).then((file)=>avatarImage = file);
      if (userData['interest'] == null) {
        interest = null;
      } else {
        interest = userData['interest'].map<Tag>((e) => Tag.fromJson(e)).toList();
      }
      statusCount = results[1] as  Map<String, dynamic>;

    } catch (e, s) {
      _logger.e('Unexpected error occurs during user data fetching', error: e, stackTrace: s);
    }
  }

  static Future<void> updateLocale(String locale)async{
    await Api().post(
      path: '/api/user/locale',
      payload: {'lang': locale},
    );
  }



  Future<File?> getAcatarImage(Map<String, dynamic> userData) async{
    try{
      return  await networkImageToTempFile(
        userData['photo_url'],
        userData['photo'],
      );
    }catch(e){
      _logger.e(e.toString());
      return null;
    }
  }
  static DateTime? _parseQualifiedTimestamp(dynamic raw) {
    if (raw == null) return null;
    if (raw is int) {
      if (raw <= 0) return null;
      return DateTime.fromMillisecondsSinceEpoch(raw < 2000000000 ? raw * 1000 : raw);
    }
    return DateTime.tryParse(raw.toString());
  }

  void applyQualifiedPayload(Map<String, dynamic>? data) {
    if (data == null) return;
    final nextQ = _parseQualifiedTimestamp(
      data['jieb_activated'] ?? data['qualified'],
    );
    if (nextQ != null) {
      jiebActivatedAt = nextQ;
    }
    qualifiedWindowEndsAt =
        _parseQualifiedTimestamp(data['qualified_window_ends_at']);
    qualifiedWindowStartedAt =
        _parseQualifiedTimestamp(data['qualified_window_started_at']);
    final buyCompleted = data['qualified_buy_completed'] ?? data['qualified_pay_completed'];
    final buyRequired = data['qualified_buy_required'] ?? data['qualified_pay_required'];
    final sellCompleted = data['qualified_sell_completed'] ?? data['qualified_receive_completed'];
    final sellRequired = data['qualified_sell_required'] ?? data['qualified_receive_required'];
    if (buyCompleted != null) {
      qualifiedBuyCompleted =
          int.tryParse(buyCompleted.toString()) ?? qualifiedBuyCompleted;
    }
    if (buyRequired != null) {
      qualifiedBuyRequired =
          int.tryParse(buyRequired.toString()) ?? qualifiedBuyRequired;
    }
    if (sellCompleted != null) {
      qualifiedSellCompleted =
          int.tryParse(sellCompleted.toString()) ?? qualifiedSellCompleted;
    }
    if (sellRequired != null) {
      qualifiedSellRequired =
          int.tryParse(sellRequired.toString()) ?? qualifiedSellRequired;
    }
    final c = data['qualified_orders_completed'];
    final r = data['qualified_orders_required'];
    if (c != null) {
      qualifiedOrdersCompleted = int.tryParse(c.toString()) ?? qualifiedOrdersCompleted;
    } else {
      qualifiedOrdersCompleted = qualifiedBuyCompleted + qualifiedSellCompleted;
    }
    if (r != null) {
      qualifiedOrdersRequired = int.tryParse(r.toString()) ?? qualifiedOrdersRequired;
    } else {
      qualifiedOrdersRequired = qualifiedBuyRequired + qualifiedSellRequired;
    }
    if (jiebActivatedAt != null) {
      qualifiedWindowEndsAt = null;
    }
    final jq = data['jieb_qualified'];
    if (jq != null) {
      jiebQualified =
          jq == 1 || jq == true || jq == '1' || jq.toString() == '1';
    }
  }

  /// 進入「我的」且 [jiebActivatedAt] 仍為 null 時調用。在當前 7 日週期內統計付款/收款單數，不要求評價。
  /// 約定：`POST /api/user/qualified/check`；成功時 `data` 含 `jieb_activated`、`qualified_window_ends_at`、
  /// `qualified_buy_completed`、`qualified_buy_required`、`qualified_sell_completed`、`qualified_sell_required`。
  ///
  /// 請先調用 [fetchUserData]（或等同的 `/api/user` 同步），使 [jiebActivatedAt] 反映庫裡已有時間；若已非 null 則不會發請求。
  Future<bool> refreshQualifiedIfNeeded() async {
    if (!isLoggedIn || id == null) return false;
    if (jiebActivatedAt != null) return false;
    try {
      final res = await Api().post(
        path: '/api/user/qualified/check',
        payload: <String, dynamic>{},
      );
      if (res?.success != true || res!.data == null) return false;
      applyQualifiedPayload(res.data);
      return jiebActivatedAt != null;
    } catch (e, s) {
      _logger.d('refreshQualifiedIfNeeded: $e', error: e, stackTrace: s);
    }
    return false;
  }

  Future<void> touchQualifiedWindowStartIfNeeded() async {
    if (!isLoggedIn || id == null) return;
    if (jiebActivatedAt != null) return;
    try {
      final res = await Api().post(
        path: '/api/user/qualified/touch',
        payload: <String, dynamic>{},
      );
      if (res?.success == true && res?.data != null) {
        applyQualifiedPayload(res!.data);
      }
    } catch (e, s) {
      _logger.d('touchQualifiedWindowStartIfNeeded: $e', error: e, stackTrace: s);
    }
  }

  static Future<Map<String, dynamic>> getMyStatusCount() async {
    var res = await Api().get(
      path: '/api/user/count/me',
      queries: {'country_code': AppLocalization.currentCountryCode},
    );
    if (res?.success ?? false) {
      return res?.data!['counts'];
    } else {
      AppToast.alert(res?.message ?? '');
      return {};
    }
  }

  static Future<PaginatedData<List<dynamic>>?> getCompletedOrders(
      {
        String? sort,
        required int page,
        bool isPost = true,
        required int userId
      }) async {
    try {
      Map<String, String?> queries = {
        'country_code': AppLocalization.currentCountryCode,
        'page': page.toString(),
        'isPost': isPost ? '1' : '0',
        'user_id':userId.toString()
      };
      if (sort != null) {
        queries['sort'] = sort;
      }
      var res = await Api().get(
        path: '/api/user/orders/finish',
        queries: queries,
      );
      if (res?.success ?? false) {
        // _logger.i('user_id: $userId\n ${res!.data!['orders']}');
        return PaginatedData.fromDealResponse(
          res!.data!['orders'],
          [for (var order in res.data!['orders']['data'])
            if(order['order_type'] == 'deal')
              Order.fromJson(order)
            else
              MysteryOrder.fromJson(order)
          ],
        );
      } else {
        AppToast.alert(res?.message ?? '');
        return null;
      }
    } catch (e) {
      _logger.e(e.toString(), error: e);
      return null;
    }
  }
  static Future<PaginatedData<List<dynamic>>?> getFailedOrders(
      {
        String? sort,
        required int page,
        required int userId
      }) async {
    try {
      Map<String, String?> queries = {
        'country_code': AppLocalization.currentCountryCode,
        'page': page.toString(),
        'user_id': userId.toString()
      };
      if (sort != null) {
        queries['sort'] = sort;
      }
      var res = await Api().get(
        path: '/api/user/orders/failed',
        queries: queries,
      );
      if (res?.success ?? false) {
        // _logger.i(res!.data!['orders']);
        return PaginatedData.fromDealResponse(
          res!.data!['orders'],
          [for (var order in res.data!['orders']['data'])
            if(order['order_type'] == 'deal')
              Order.fromJson(order)
            else
              MysteryOrder.fromJson(order)
          ],
        );
      } else {
        AppToast.alert(res?.message ?? '');
        return null;
      }
    } catch (e) {
      _logger.e(e.toString(), error: e);
      return null;
    }
  }

  static Future<PaginatedData<List<Order>>?> fetchUserDealHistory(
      BuildContext context, {
        required int userId,
        OrderStatus? status,
        String? sort,
        required int page,
      }) async {
    try {
      Map<String, String?> queries = {
        'country_code': AppLocalization.currentCountryCode,
        'user_id': userId.toString(),
        'status_id': status?.id.toString(),
        'page': page.toString(),
      };
      if (sort != null) {
        queries['sort'] = sort;
      }
      var res = await Api().get(
        path: '/api/user/orders',
        queries: queries,
      );
      if (res?.success ?? false) {
        return PaginatedData.fromDealResponse(
          res!.data!['deals'],
          [for (var order in res.data!['deals']['data']) Order.fromJson(order)],
        );
      } else {
        AppToast.alert(res?.message ?? '');
        return null;
      }
    } catch (e) {
      _logger.e(e.toString(), error: e);
      return null;
    }
  }

  static Future<PaginatedData<List<dynamic>>?> fetchUserOrderHistory({required int page,
    required int userId, String type = 'deal'}) async{
    try{
      final queries = {
        'page': page.toString(),
        'user_id': userId.toString(),
        'type': type,
        'country_code': AppLocalization.currentCountryCode,
      };
      var res = await Api().get(path: 'api/user/deals', queries: queries);
      if(res?.success ?? false){
        final dealsData = res!.data!['deals'];
        final List<dynamic> mixedList = [
          for (var item in dealsData['data']) DealFactory.fromJson(item)
        ];
        return PaginatedData.fromDealResponse(dealsData, mixedList);
      }else{
        _logger.e(res?.message);
        return null;
      }
    }catch(e){
      _logger.e(e.toString(), error: e);
      return null;
    }
  }

  static Future<PaginatedData<List<Cancellation>>?> fetchCancellationHistory(
      BuildContext context, {
        bool isPost = true,
        String filter = 'all',
        required int userId,
        required int page,
      }) async {
    try {
      var res = await Api().get(
        path: '/api/user/cancellations',
        queries: {
          'country_code': AppLocalization.currentCountryCode,
          'post': isPost ? '1' : '0',
          'user_id': userId.toString(),
          'page': page.toString(),
          'filter': filter,
        },
      );
      if (res?.success ?? false) {
        Global.cancellationCount[0] = res!.data!['all_count'];
        Global.cancellationCount[1] = res.data!['cancel_count'];
        Global.cancellationCount[2] = res.data!['got_cancelled_count'];
        _logger.d(res.data!['cancellations']);
        return PaginatedData.fromDealResponse(
          res.data!['cancellations'],
          [for (var cancellation in res.data!['cancellations']['data']) Cancellation.fromJson(cancellation)],
        );
      } else {
        AppToast.alert(res?.message ?? '');
        return null;
      }
    } catch (e) {
      return null;
    }
  }

  static Future<PaginatedData<List<Order>>?> fetchUserAcceptDealHistory(
      BuildContext context, {
        required int userId,
        OrderStatus? acceptStatus,
        String? sort,
        required int page,
      }) async {
    Map<String, String?> queries = {
      'country_code': AppLocalization.currentCountryCode,
      'user_id': userId.toString(),
      'page': page.toString(),
    };
    if (acceptStatus != null) {
      queries['accept_status_id'] = acceptStatus.id.toString();
    }
    if (sort != null) {
      queries['sort'] = sort;
    }
    var res = await Api().get(
      path: '/api/user/orders/accept',
      queries: queries,
    );
    if (res?.success ?? false) {
      return PaginatedData.fromDealResponse(
        res!.data!['deals'],
        [for (var order in res.data!['deals']['data']) Order.fromJson(order)],
      );
    } else {
      AppToast.alert(res?.message ?? '');
      return null;
    }
  }

  static Future<Map<String, dynamic>> getStatusCount({
    required int id,
  }) async {
    var res = await Api().get(
      path: '/api/user/count/$id',
      queries: {'country_code': AppLocalization.currentCountryCode},
    );
    if (res?.success ?? false) {
      return res?.data!['counts'];
    } else {
      AppToast.alert(res?.message ?? '');
      return {};
    }
  }

  static Future<List<Map<String, dynamic>>> fetchFavorites(BuildContext context) async {
    try {
      var res = await Api().get(
        path: '/api/user/favorites',
      );
      if (res?.success ?? false) {
        return List<Map<String, dynamic>>.from(json.decode(res?.data!['favorites']['deals']));
      } else {
        return [];
      }
    } catch (e) {
      return [];
    }
  }

  static Future<PaginatedData<List<Payment>>?> fetchPaymentHistory({
    required PaymentType type,
    required int page,
    Function(double amount)? callback,
  }) async {
    var res = await Api().get(
      path: '/api/user/payment',
      queries: {
        'type': type.name,
        'page': page.toString(),
      },
    );
    if (res == null) {
      return null;
    }
    callback?.call(double.parse(res.data!['amount'].toString()));
    return PaginatedData.fromDealResponse(
      res.data!['payments'],
      [for (var record in res.data!['payments']['data']) Payment.fromJson(record)],
    );
  }

  static Future<void> checkFailedOrCompleted(
      BuildContext context,
      ) async {
    try {
      var res = await Api().get(
        path: '/api/user/check-reply',
      );
      if (!(res?.success ?? false)) {
        if (!context.mounted) return;
        // _logger.i(res?.data);
        AppToast.alert(res!.message);
      }else{

      }
    } catch (e) {
      if (!context.mounted) return;
      _logger.e(e);
      // AppToast.alert(L10n.of(context)!.unknownError);
    }
  }

  static Future<void> massRemoveFavorites(
      BuildContext context,
      List<String> ids,
      ) async {
    try {
      var res = await Api().delete(
        path: '/api/user/favorites',
        queries: {
          for (var id in ids) 'id[${ids.indexOf(id)}]': id,
        },
      );
      if (res?.success ?? false) {
        AppToast.success(res!.message);
      } else {
        if (!context.mounted) return;
        AppToast.alert(L10n.of(context)!.unknownError);
      }
    } catch (e) {
      if (!context.mounted) return;
      AppToast.alert(L10n.of(context)!.unknownError);
    }
  }

  static Future<bool> getOtp({
    required String countryCode,
    required String number,
  }) async {
    try {
      var res = await Api().post(
        path: '/api/auth/otp',
        payload: {
          'phone': {
            'country': countryCode.replaceAll(RegExp(r'\D'), ''),
            'number': number,
          },
        },
      );
      if (res?.success ?? false) {
        return true;
      } else {
        return false;
      }
    } catch (e) {
      return false;
    }
  }

  static Future<int> getLeastTab()async{
    Map<String, String?> queries = {
      'country_code': AppLocalization.currentCountryCode,
    };
    final res = await Api().get(path: '/api/user/least/tab', queries: queries);
    if(res?.success ?? false){
      _logger.d(res!.data);
      return res!.data!['least_tab'];
    }
    return 1;
  }

  static Future<bool> getBlockStatus(int userId)async{
    final queries = {
      'block_user_id': userId.toString(),
    };
    final res = await Api().get(path: '/api/user/block/status', queries: queries);
    if(res?.success ?? false){
      return res!.data!['is_blocked'];
    }
    return false;
  }
  static Future<TransactionSummary> fetchTransactionSummary()async{

    final res = await Api().get(path: '/api/user/summary/transaction');
    if(res?.success ?? false){
      _logger.d(res!.data);
      return TransactionSummary.fromJson(res.data!);
    }
    return TransactionSummary(balance: 0, totalEarned: 0, );
  }


  @override
  String toString() {
    return '$runtimeType (token: $token, isLoggedIn: $isLoggedIn, username: $username)';
  }

  /// 用户 Tab 搜索：用户名、个人介绍（des）模糊匹配
  static Future<PaginatedData<List<SearchUserResult>>?> searchUsers({
    Map<String, String?>? query,
  }) async {
    final res = await Api().get(
      path: '/api/search/users',
      queries: query,
    );
    if (res == null) return null;
    final usersPayload = res.data!['users'] as Map<String, dynamic>;
    return PaginatedData.fromDealResponse(
      usersPayload,
      [
        for (final item in usersPayload['data'] as List)
          SearchUserResult.fromJson(item as Map<String, dynamic>),
      ],
    );
  }
}

/// 用户搜索结果列表项（仅展示字段，不含性别 title）
class SearchUserResult {
  const SearchUserResult({
    required this.id,
    required this.username,
    this.description,
    required this.avatarUrl,
  });

  final int id;
  final String username;
  final String? description;
  final String avatarUrl;

  factory SearchUserResult.fromJson(Map<String, dynamic> json) {
    return SearchUserResult(
      id: json['id'] as int,
      username: json['username'] as String? ?? '',
      description: json['des'] as String?,
      avatarUrl: json['photo_url'] as String? ?? '',
    );
  }
}
