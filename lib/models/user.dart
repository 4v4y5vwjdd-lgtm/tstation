import 'package:get_it/get_it.dart';

import '../services/local_storage.dart';

class User {
  String? get token => _token;
  bool get isLoggedIn => _loggedIn;

  bool _loggedIn = false;
  final _storage = GetIt.instance<LocalStorage>();
  String? _token;

  User._({String? token}) {
    _token = token;
    _loggedIn = _token != null && _token != '';
  }

  /// Create user with the access token read from local storage/shared preference.
  static Future<User> fromLocal() async {
    return User._(
        token: await GetIt.instance<LocalStorage>().read(key: 'userToken'));
  }

  /// Creat user with the access token directly inputted.
  static Future<User> fromInput(String token) async {
    return User._(token: token);
  }

  void login({required String token, bool remember = true}) {
    _token = token;
    _loggedIn = true;
    if (remember) {
      _storage.write(key: 'userToken', value: token);
    }
  }

  void logout() {
    _token = null;
    _loggedIn = false;
    _storage.delete(key: 'userToken');
  }
}
