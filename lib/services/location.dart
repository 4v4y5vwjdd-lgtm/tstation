import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

Logger _logger = GetIt.instance.get<Logger>();

Future<LocationPermission> requestPermission() {
  return Geolocator.requestPermission().then((perms) {
    switch (perms) {
      case LocationPermission.denied:
        _logger.w('Location services are disabled');
        break;
      case LocationPermission.deniedForever:
        _logger.w('Location permissions are permanently denied.');
        break;
      default:
        break;
    }
    return perms;
  });
}

Future<Position?> getCurrentPosition() async {
  if (!(await Geolocator.isLocationServiceEnabled())) {
    // Location services are not enabled don't continue
    // accessing the position and request users of the
    // App to enable the location services.
    _logger.w('Location services are disabled.');
    return Future.error('Location services are disabled.');
  }

  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await requestPermission();
    if (permission == LocationPermission.denied) {
      return Future.error('Location services are disabled');
    }
  }

  if (permission == LocationPermission.deniedForever) {
    return Future.error('Location permissions are permanently denied.');
  }

  return await Geolocator.getCurrentPosition();
}
