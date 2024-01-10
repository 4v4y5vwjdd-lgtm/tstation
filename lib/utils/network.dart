import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../config/definition.dart';
import '../enums/network_status.dart';
import '../main.dart';
import '../models/order.dart';
import '../models/partner.dart';
import '../models/user.dart';
import '../screens/user_profile/deal_record/partner_details_screen.dart';
import 'deal.dart';
import 'toast.dart';

/// Checks whether the device is connected to the internet continuously
class NetworkStatusService {
  StreamController<NetworkStatus> networkStatusController = StreamController<NetworkStatus>();

  NetworkStatusService() {
    Timer.periodic(const Duration(seconds: 1), (timer) async {
      var status = await Connectivity().checkConnectivity();
      if (networkStatusController.isPaused) {
        networkStatusController = StreamController<NetworkStatus>();
      }
      networkStatusController.add(await getNetworkStatus(status));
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

void handleDeepLink(Uri deepLink) async {
  final User user = GetIt.instance.get<User>();
  final path = deepLink.path;

  if (path.startsWith('/deal/')) {
    final dealId = path.split('/').last;
    Order? order = await Order.getDealById(navigatorKey.currentContext!, ids: int.tryParse(dealId));
    if (order == null) {
      AppToast.alert('Deal Not Found.');
      return;
    }
    if (!navigatorKey.currentContext!.mounted) return;
    Widget page = await pagePresetByStatus(
      order: order,
      user: user,
      isCreatedDeals: order.ownerId == user.id,
      context: navigatorKey.currentContext!,
    );
    navigatorKey.currentState!.push(
      MaterialPageRoute(
        builder: (context) => page,
      ),
    );
  }
  if (path.startsWith('/user/')) {
    final userId = path.split('/').last;
    Partner? partner = await Partner.fetchPartnerById(int.parse(userId));
    if (partner == null) {
      AppToast.alert('User Not Found.');
      return;
    }
    if (!navigatorKey.currentContext!.mounted) return;
    navigatorKey.currentState!.push(
      MaterialPageRoute(
        builder: (context) => PartnerDetailsScreen(partner: partner),
      ),
    );
  }
}
