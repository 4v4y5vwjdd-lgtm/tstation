import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../enums/network_status.dart';
import '../utils/dialog.dart';

class NetworkAware extends StatelessWidget {
  /// Return a different widget if network is offline
  const NetworkAware({
    super.key,
    required this.onlineChild,
    required this.offlineChild,
    this.action,
  });

  final Widget? onlineChild;
  final Widget? offlineChild;
  final Function()? action;

  @override
  Widget build(BuildContext context) {
    NetworkStatus networkStatus = Provider.of<NetworkStatus>(context);
    if (networkStatus == NetworkStatus.online) {
      return onlineChild!;
    } else {
      // This timer is for getting the BuildContext in order to show the dialog
      Timer(const Duration(milliseconds: 100), () {
        showNoInternetDialog(context: context, action: action);
      });
      return offlineChild!;
    }
  }
}
