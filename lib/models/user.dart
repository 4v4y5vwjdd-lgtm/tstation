import 'dart:convert';

import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../services/api.dart';
import '../services/local_storage.dart';

import 'user_title.dart';

final Logger _logger = GetIt.instance.get<Logger>();

class User {
  User({String? token, required LocalStorage lstorage}) : _lstorage = lstorage {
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

  String username = '';
  String? lastname;
  String? firstname;
  UserTitle? title;
  String dob = '1980-01-01';
  String? email;
  String description = '';
  MemoryImage? avatar;
  String? avatarFileName;

  String? _token;
  late bool _loggedIn;
  late final LocalStorage _lstorage;

  void login({required String token, bool remember = true}) {
    _token = token;
    _loggedIn = true;
    if (remember) _lstorage.write(key: 'userToken', value: token);
  }

  void logout() async {
    avatar = null;
    _token = null;
    _loggedIn = false;
    _lstorage.delete(key: 'userToken');
  }

  Future<void> fetchUserData() async {
    try {
      var res = await Api().get(path: '/api/user');
      if (res.details.status == 401) return; // unauthenticated

      Map<String, dynamic> userData = res.data!['user'];
      username = userData['username'];
      lastname = userData['lastname'];
      firstname = userData['firstname'];
      title = UserTitle.fromJson(userData['title']);
      dob = userData['dob'];
      email = userData['email'];
      description = userData['des'] ?? '';
      avatarFileName = userData['photo'];
      // Avoid circle avatar null display bug when decoding
      avatar ??= MemoryImage(base64Decode(userData['photo_content']));
    } catch (e, s) {
      _logger.e('Unexpected error occurs during user data fetching',
          error: e, stackTrace: s);
    }
  }

  @override
  String toString() {
    return '$runtimeType (token: $token, isLoggedIn: $isLoggedIn, username: $username)';
  }
}
