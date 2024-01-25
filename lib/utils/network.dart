import 'dart:async';
import 'dart:io';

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

/// Checks continuously whether the device is connected to the internet
class NetworkStatusService {
  NetworkStatusService._internal();
  static final NetworkStatusService _instance = NetworkStatusService._internal();
  static NetworkStatusService get instance => _instance;

  Connectivity connectivity = Connectivity();
  StreamController<NetworkStatus> controller = StreamController.broadcast();
  Stream<NetworkStatus> get networkStream => controller.stream;

  void initialize() async {
    ConnectivityResult result = await connectivity.checkConnectivity();
    _checkStatus(result);
    connectivity.onConnectivityChanged.listen((result) {
      _checkStatus(result);
    });
  }

  void _checkStatus(ConnectivityResult result) async {
    NetworkStatus isOnline = NetworkStatus.online;
    try {
      final result = await InternetAddress.lookup('google.com');
      if (result.isNotEmpty && result[0].rawAddress.isNotEmpty) {
        isOnline = NetworkStatus.offline;
      } else {
        isOnline = NetworkStatus.online;
      }
    } on SocketException catch (_) {
      isOnline = NetworkStatus.offline;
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
  final User user = GetIt.instance.get<User>();
  final path = deepLink.path;

  if (path.startsWith('/deal/')) {
    final dealId = path.split('/').last;
    Order? order = await Order.getDealById(context: navigatorKey.currentContext!, ids: int.tryParse(dealId));
    if (order == null) return;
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
    if (partner == null) return;
    if (!navigatorKey.currentContext!.mounted) return;
    navigatorKey.currentState!.push(
      MaterialPageRoute(
        builder: (context) => PartnerDetailsScreen(partner: partner),
      ),
    );
  }
}
