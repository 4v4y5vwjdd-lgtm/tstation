import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';
import 'package:permission_handler/permission_handler.dart';

import '../config/definition.dart';
import '../exceptions/location_disabled_exception.dart';
import '../exceptions/location_perm_exception.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/address.dart';
import 'package:http/http.dart' as http;
import '../services/api.dart';
import 'permission.dart';

Logger _logger = GetIt.instance.get<Logger>();

Future<Position?> getCurrentPosition() async {
  if (!kIsWeb) {
    switch (await requestLocationPerm(openSetting: false)) {
      case PermissionStatus.denied:
        return Future.error(LocationPermException());
      case PermissionStatus.permanentlyDenied:
        return Future.error(LocationPermException());
      default:
        if (!(await Geolocator.isLocationServiceEnabled())) {
          // Location services are not enabled don't continue
          // accessing the position and request users of the
          // App to enable the location services.
          _logger.w(L10n.of(navigatorKey.currentContext!)!.locationDisabled);
          return Future.error(LocationDisabledException());
        }
        return await Geolocator.getCurrentPosition();
    }
  } else {
    switch (await Geolocator.requestPermission()) {
      case LocationPermission.denied:
        return Future.error(LocationPermException());
      case LocationPermission.deniedForever:
        return Future.error(LocationPermException());
      default:
        if (!(await Geolocator.isLocationServiceEnabled())) {
          _logger.w(L10n.of(navigatorKey.currentContext!)!.locationDisabled);
          return Future.error(LocationDisabledException());
        }
        return await Geolocator.getCurrentPosition();
    }
  }
}

Future<Iterable<PresetAddress>> locationSearchAutoComplete(BuildContext context, String query) async {
  return http
      .get(
    Uri.https(
      'app.udealideal.com',
      '/api/location/search/auto-complete',
      {
        'name': query,
        'country_code': AppLocalization.currentCountryCode,
      }..removeWhere((key, value) => value == null),
    ),
    headers: Api().defaultHeaders,
  )
      .then((value) {
    var results = (json.decode(value.body)['data']['locations'] as List).cast<Map<String, dynamic>>();
    return results.map(
      (addr) => PresetAddress.fromJson(addr),
    );
  });
}
