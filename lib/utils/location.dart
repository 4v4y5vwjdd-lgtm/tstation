import 'package:flutter/foundation.dart';

import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:permission_handler/permission_handler.dart';

import '../utils/permission.dart';

Logger _logger = GetIt.instance.get<Logger>();

Future<Position?> getCurrentPosition() async {
  if (!(await Geolocator.isLocationServiceEnabled())) {
    // Location services are not enabled don't continue
    // accessing the position and request users of the
    // App to enable the location services.
    _logger.w('Location services are disabled.');
    return Future.error('Location services are disabled.');
  }

  if (!kIsWeb) {
    switch (await requestLocationPerm(openSetting: false)) {
      case PermissionStatus.denied:
        return Future.error('Location services are disabled');
      case PermissionStatus.permanentlyDenied:
        return Future.error('Location permissions are permanently denied.');
      default:
        return await Geolocator.getCurrentPosition();
    }
  } else {
    switch (await Geolocator.requestPermission()) {
      case LocationPermission.denied:
        return Future.error('Location services are disabled');
      case LocationPermission.deniedForever:
        return Future.error('Location permissions are permanently denied.');
      default:
        return await Geolocator.getCurrentPosition();
    }
  }
}
