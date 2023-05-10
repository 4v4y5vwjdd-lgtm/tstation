import 'package:flutter/services.dart';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '../../config/definition.dart';

/// Checks whether the device is connected to the internet
Future<bool> isOnline() async {
  try {
    return await Connectivity().checkConnectivity() != ConnectivityResult.none;
  } on PlatformException {
    return false;
  }
}

/// Builds a URI on top of `APP_HOST` (server URL)
///
/// In other words, "`schema`://`host`/..." will be automatically filled in.
Uri buildAppUri({
  String? path,
  Map<String, dynamic>? queryParameters,
  String? fragment,
}) {
  return Uri(
      scheme: 'https',
      host: AppConnectivity.appHost,
      path: path,
      queryParameters: queryParameters,
      fragment: fragment);
}
