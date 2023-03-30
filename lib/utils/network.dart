import 'package:flutter/services.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Checks whether the device is connected to the internet
Future<bool> isOnline() async {
  try {
    return await Connectivity().checkConnectivity() != ConnectivityResult.none;
  } on PlatformException {
    return false;
  }
}
