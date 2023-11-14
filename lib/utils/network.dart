import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

import '../../config/definition.dart';
import '../enums/network_status.dart';

/// Checks whether the device is connected to the internet continuously
class NetworkStatusService {
  StreamController<NetworkStatus> networkStatusController = StreamController<NetworkStatus>();

  NetworkStatusService() {
    Timer.periodic(const Duration(seconds: 1), (timer) async {
      var status = await Connectivity().checkConnectivity();
      if (networkStatusController.isClosed) {
        networkStatusController = StreamController<NetworkStatus>.broadcast();
      } else {
        networkStatusController.add(await getNetworkStatus(status));
      }
    });
  }

  void pause() {
    networkStatusController.close();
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
