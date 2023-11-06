import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';

import '../../config/definition.dart';
import '../enums/network_status.dart';

/// Checks whether the device is connected to the internet continuously
class NetworkStatusService {
  StreamController<NetworkStatus> networkStatusController = StreamController<NetworkStatus>();
  BuildContext context;

  NetworkStatusService(this.context) {
    Connectivity().onConnectivityChanged.listen((status) async {
      networkStatusController.add(await getNetworkStatus(status));
    });
  }

  static Future<NetworkStatus> getNetworkStatus(ConnectivityResult status) async {
    return status == ConnectivityResult.none ? NetworkStatus.offline : NetworkStatus.online;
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
    fragment: fragment,
  );
}
