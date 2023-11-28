import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../../../utils/toast.dart';
import '../enums/order_status.dart';
import '../services/api.dart';
import '../services/local_storage.dart';

import 'order.dart';
import 'paginated_data.dart';
import 'partner.dart';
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
  String dob = '1980-01-01';
  String registerDate = '1980-01-01';
  String? email;
  String? description;
  String avatar = '';
  String avatarFileName = '';
  String phoneCountryCode = '';
  String phoneNumber = '';
  bool showAge = false;
  bool showTitle = false;

  String? _token;
  late bool _loggedIn;
  late final LocalStorage _lstorage;

  void login({required String token, bool remember = true}) {
    _token = token;
    _loggedIn = true;
    if (remember) _lstorage.write(key: 'userToken', value: token);
  }

  void logout() async {
    _token = null;
    id = null;
    _loggedIn = false;
    _lstorage.delete(key: 'userToken');
  }

  static Future<void> initialize() async {
    final user = GetIt.instance.get<User>();
    if (user.isLoggedIn) {
      try {
        await user.fetchUserData();
        await Api().post(
          path: '/api/auth/check-registration',
          payload: {
            'country': user.phoneCountryCode,
            'number': user.phoneNumber,
          },
        )?.then((res) {
          if (!res.data!['is_registered']) {
            user.logout();
          }
        });
      } catch (_) {
        return;
      }
    }
  }

  Future<void> fetchUserData() async {
    try {
      var res = await Api().get(
        path: '/api/user',
      );
      if (res == null) return; // No internet connection
      if (res.details.status == 401) return; // unauthenticated

      Map<String, dynamic> userData = res.data!['user'];
      id = userData['id'];
      username = userData['username'];
      lastname = userData['lastname'];
      firstname = userData['firstname'];
      title = UserTitle.fromJson(userData['title']);
      showTitle = userData['show_title'] == 1;
      dob = userData['dob'];
      showAge = userData['show_age'] == 1;
      email = userData['email'];
      phoneCountryCode = userData['phone']['country'];
      phoneNumber = userData['phone']['number'];
      description = userData['des'];
      avatarFileName = userData['photo'];
      avatar = userData['photo_url'];
      registerDate = userData['created_at'];
    } catch (e, s) {
      _logger.e('Unexpected error occurs during user data fetching', error: e, stackTrace: s);
    }
  }

  static Future<PaginatedData<List<Order>>?> fetchUserDealHistory({
    required int userId,
    OrderStatus? status,
    required int page,
  }) async {
    try {
      var res = await Api().get(
        path: '/api/user/orders',
        queries: {
          'user_id': userId.toString(),
          'status_id': status?.id.toString(),
          'page': page.toString(),
        },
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
    } catch (_) {
      return null;
    }
  }

  static Future<PaginatedData<List<Order>>?> fetchUserAcceptDealHistory({
    required int userId,
    OrderStatus? acceptStatus,
    required int page,
  }) async {
    var res = await Api().get(
      path: '/api/user/orders/accept',
      queries: acceptStatus == null
          ? {
              'user_id': userId.toString(),
              'page': page.toString(),
            }
          : {
              'user_id': userId.toString(),
              'accept_status_id': acceptStatus.id.toString(),
              'page': page.toString(),
            },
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

  Partner toPartnerClass() {
    return Partner(
      id: id!,
      username: username,
      lastname: lastname ?? '',
      title: title!,
      dob: dob,
      registerDate: registerDate,
      email: email,
      phone: phoneNumber,
      description: description,
      avatar: avatar,
      showAge: showAge,
      showTitle: showTitle,
    );
  }

  @override
  String toString() {
    return '$runtimeType (token: $token, isLoggedIn: $isLoggedIn, username: $username)';
  }
}
