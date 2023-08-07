import '../services/api.dart';
import '../services/local_storage.dart';

class User {
  static String username = '';
  static String? lastname = '';
  static String? firstname = '';
  static bool title = false;
  static String dob = '1980-01-01';
  static String? email = '';
  static String? description;
  static String? avatar;

  User({String? token, required this.lstorage}) {
    _token = token;
    _loggedIn = _token != null && _token != '';
  }

  /// Create user with the access token read from local storage/shared preference.
  static Future<User> fromLocal({required LocalStorage lstorage}) async {
    return User(
        token: await lstorage.read(key: 'userToken'), lstorage: lstorage);
  }

  String? get token => _token;
  bool get isLoggedIn => _loggedIn;

  String? _token;
  late bool _loggedIn;
  late final LocalStorage lstorage;

  void login(
      {required String token, bool remember = true, required String phone}) {
    _token = token;
    _loggedIn = true;
    if (remember) {
      lstorage.write(key: 'userToken', value: token);
    }
    lstorage.write(key: 'userPhone', value: phone);
  }

  void logout() {
    _token = null;
    _loggedIn = false;
    lstorage.delete(key: 'userToken');
  }

  static Future<void> fetchUserData() async {
    var res = await Api().get(
      path: '/api/user/get-user-data',
      headers: Api().defaultHeaders,
    );
    var body = res.data!['user'];
    User.username = body['username'];
    User.lastname = body['lastname'];
    User.firstname = body['firstname'];
    User.title = body['title'] == 1;
    User.dob = body['dob'];
    User.email = body['email'];
    User.description = body['des'];
  }

  @override
  String toString() {
    return '$runtimeType (token: $token, isLoggedIn: $isLoggedIn)';
  }
}
