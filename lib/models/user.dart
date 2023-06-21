import 'package:get_it/get_it.dart';

import '../services/local_storage.dart';

class User {
  User({String? token}) {
    _token = token;
    _loggedIn = _token != null && _token != '';
  }

  /// Create user with the access token read from local storage/shared preference.
  static Future<User> fromLocal() async {
    return User(token: await _storage.read(key: 'userToken'));
  }

  static final LocalStorage _storage = GetIt.instance<LocalStorage>();

  String? get token => _token;
  bool get isLoggedIn => _loggedIn;

  String? _token;
  late bool _loggedIn;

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

  @override
  String toString() {
    return {'_token': _token, '_loggedIn': _loggedIn}.toString();
  }
}
