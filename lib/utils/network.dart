import 'dart:async';

import 'package:app_links/app_links.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../config/definition.dart';
import '../enums/network_status.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/order.dart';
import '../models/partner.dart';
import '../models/user.dart';
import '../screens/user_profile/deal_record/partner_details_screen.dart';

import 'deal.dart';
import 'misc.dart';
import 'toast.dart';

GetIt _getIt = GetIt.instance;

/// Checks continuously whether the device is connected to the internet
class NetworkStatusService {
  NetworkStatusService._internal();
  static final NetworkStatusService _instance = NetworkStatusService._internal();
  static NetworkStatusService get instance => _instance;

  Connectivity connectivity = Connectivity();
  StreamController<NetworkStatus> controller = StreamController.broadcast();
  Stream<NetworkStatus> get networkStream => controller.stream;

  void initialize() async {
    List<ConnectivityResult> result = await connectivity.checkConnectivity();
    _checkStatus(result);
    connectivity.onConnectivityChanged.listen((result) {
      _checkStatus(result);
    });
  }

  void _checkStatus(List<ConnectivityResult> result) async {
    NetworkStatus isOnline = NetworkStatus.online;
    if (result.contains(ConnectivityResult.none)) {
      isOnline = NetworkStatus.offline;
    } else {
      isOnline = NetworkStatus.online;
    }
    controller.sink.add(isOnline);
  }

  void disposeStream() => controller.close();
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
  final User user = _getIt.get<User>();
  final path = deepLink.path;
  await waitWhile(() => Global.initialized);
  if (path.startsWith('/deal/')) {
    final dealId = path.split('/').last;
    Order? order = await Order.getDealById(context: navigatorKey.currentContext!, ids: int.tryParse(dealId));
    if (order == null) return;
    if (!navigatorKey.currentContext!.mounted) return;
    Widget page = await pagePresetByStatus(
      order: order,
      user: user,
      context: navigatorKey.currentContext!,
    );
    if (page is! Container) {
      navigatorKey.currentState!.push(
        MaterialPageRoute(
          builder: (context) => page,
        ),
      );
    } else {
      AppToast.alert(L10n.of(navigatorKey.currentContext!)!.dealInactive);
    }
  }
  if (path.startsWith('/user/')) {
    final userId = path.split('/').last;
    Partner? partner = await Partner.fetchPartnerById(int.parse(userId));
    if (partner == null) return;
    if (!navigatorKey.currentContext!.mounted) return;
    navigatorKey.currentState!.push(
      MaterialPageRoute(
        builder: (context) => PartnerDetailsScreen(partner: partner),
      ),
    );
  }
}
