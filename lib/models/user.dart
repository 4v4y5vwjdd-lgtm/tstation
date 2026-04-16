import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:flutter/foundation.dart';
import '../../../utils/toast.dart';
import '../config/definition.dart';
import '../enums/order_status.dart';
import '../enums/payment_type.dart';
import '../enums/user_verify_status.dart';
import '../l10n/l10n.dart';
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
  bool canPost = false;
  bool canApply= false;
  UserVerifyStatus kyc = UserVerifyStatus.pending;
  UserVerifyStatus withdrawStatus = UserVerifyStatus.pending;
  num cvBalance = 0;
  DateTime? qualifiedAt;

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
    qualifiedAt = null;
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
      qualifiedAt = null;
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
        qualifiedAt = null;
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
      kyc = VerifyStatusX.fromString(userData['kyc']);
      withdrawStatus = VerifyStatusX.fromString(userData['withdraw_status']);
      cvBalance = userData['cv_balance'];
      qualifiedAt = _parseQualifiedTimestamp(userData['qualified']);
      /*try{
        if(!kIsWeb){
          final currentDeviceToken = await PushNotificationService.fetchUserToken();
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
      }*/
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
      registerDate = toLocale(userData['created_at']).toString();
    } catch (e, s) {
      _logger.e('Unexpected error occurs during user data fetching', error: e, stackTrace: s);
    }
  }

  static Future<void> updateLocale(String locale)async{
    var res = await Api().post(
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

  /// 進入「我的」且 [qualifiedAt] 仍為 null 時調用。後端按「款結」（支付與業務 completed）統計買/賣單數，不要求評價。
  /// 約定：`POST /api/user/qualified/check`，body `{}`；成功時 `data` 僅含 `qualified`（ISO 時間字串）或 `null`（未達標）。
  ///
  /// 請先調用 [fetchUserData]（或等同的 `/api/user` 同步），使 [qualifiedAt] 反映庫裡已有時間；若已非 null 則不會發請求。
  Future<bool> refreshQualifiedIfNeeded() async {
    if (!isLoggedIn || id == null) return false;
    if (qualifiedAt != null) return false;
    try {
      final res = await Api().post(
        path: '/api/user/qualified/check',
        payload: <String, dynamic>{},
      );
      if (res?.success != true || res!.data == null) return false;
      final next = _parseQualifiedTimestamp(res.data!['qualified']);
      if (next != null && qualifiedAt == null) {
        qualifiedAt = next;
        return true;
      }
    } catch (e, s) {
      _logger.d('refreshQualifiedIfNeeded: $e', error: e, stackTrace: s);
    }
    return false;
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
      return null;
    }
  }

  static Future<PaginatedData<List<dynamic>>?> fetchUserOrderHistory({required int page,
    required int userId, String type = 'deal'}) async{
    try{
      final queries = {
        'page': page.toString(),
        'user_id': userId.toString(),
        'type':type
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
        // _logger.i(res?.data);
      }
    } catch (e) {
      if (!context.mounted) return;
      AppToast.alert(L10n.of(context)!.unknownError);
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

  static Future<DealResponse?> checkKyc() async {
    return Api().get(path: '/api/user/kyc');
  }


  @override
  String toString() {
    return '$runtimeType (token: $token, isLoggedIn: $isLoggedIn, username: $username)';
  }
}
