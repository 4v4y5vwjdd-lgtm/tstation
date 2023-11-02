import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../enums/network_status.dart';
import '../utils/toast.dart' as toast;

/// Return a different widget if network is offline
class NetworkAware extends StatelessWidget {
  final Widget onlineChild;
  final Widget offlineChild;
  const NetworkAware({
    super.key,
    required this.onlineChild,
    required this.offlineChild,
  });

  @override
  Widget build(BuildContext context) {
    NetworkStatus networkStatus = Provider.of<NetworkStatus>(context);
    if (networkStatus == NetworkStatus.online) {
      return onlineChild;
    } else {
      toast.alert('未連接網絡');
      return offlineChild;
    }
  }
}
