import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:logger/logger.dart';

import '../config/definition.dart';
import '../enums/preset_address_type.dart';
import '../exceptions/location_disabled_exception.dart';
import '../exceptions/location_perm_exception.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/address.dart';
import '../models/translation.dart';
import '../services/api.dart';

Logger _logger = GetIt.instance.get<Logger>();

Future<Position?> getCurrentPosition() async {
  if (Platform.isIOS) {
    if (!(await Geolocator.isLocationServiceEnabled())) {
      _logger.w(L10n.of(navigatorKey.currentContext!)!.locationDisabled);
      return Future.error(LocationDisabledException());
    }
    switch (await Geolocator.requestPermission()) {
      case LocationPermission.denied:
        return Future.error(LocationPermException());
      case LocationPermission.deniedForever:
        return Future.error(LocationPermException());
      default:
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

/// Searching for preset address
Future<Iterable<PresetAddress>> locationSearchAutoComplete(
  BuildContext context,
  String query,
  PresetAddressType type,
) async {
  Map<String, String?> queries = {
    'name': query,
    'type': type.toString(),
    'country_code': AppLocalization.currentCountryCode,
  }..removeWhere((key, value) => value == null);
  return http
      .get(
    Uri.https(
      AppConnectivity.appHost,
      '/api/location/search/auto-complete',
      queries,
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

Future<List<PresetAddress>?> fetchAllPresets({
  String? countryCode,
}) async {
  Map<String, String> query = {};
  if (countryCode != null) {
    query['country_code'] = countryCode;
  }
  var res = await Api().get(
    path: '/api/location/all',
    queries: query,
  );

  if (res?.data?['location'].isNotEmpty) {
    return res?.data?['location'].map<PresetAddress>((addr) => PresetAddress.fromJson(addr)).toList();
  }
  return [];
}

Future<List<PresetAddress>?> fetchCountry() async {
  var res = await Api().get(
    path: '/api/location/country',
  );

  if (res?.data?['location'].isNotEmpty) {
    return res?.data?['location'].map<PresetAddress>((addr) => PresetAddress.fromJson(addr)).toList();
  }
  return [];
}


Future<List<PresetAddress>?> fetchLocationPreset(
  PresetAddressType locationType, {
  String? parentCode,
  bool? popular,
}) async {
  Map<String, String> query = {
    'country_code': AppLocalization.currentCountryCode!,
  };
  if (parentCode != null) {
    query[locationType.toParentType()] = parentCode;
  }
  if (popular != null) {
    query['popular'] = popular ? '1' : '0';
  }
  var res = await Api().get(
    path: '/api/location/preset/${locationType.toString()}',
    queries: query,
  );
  if (res?.data?['location'].isNotEmpty) {
    return res?.data?['location']
        .where(
          (addr) => addr['name'] != null,
        )
        .map<PresetAddress>(
          (addr) => PresetAddress(
            name: Translation.fromFieldName('name', addr),
            type: locationType,
            countryCode: int.tryParse(locationType == PresetAddressType.country ? addr['code'].toString() : addr['country_code'].toString()),
            provinceCode: int.tryParse(locationType == PresetAddressType.province ? addr['code'].toString() : addr['province_code'].toString()),
            cityCode: int.tryParse(
              locationType == PresetAddressType.city ? addr['code'].toString() : addr['city_code'].toString(),
            ),
            areaCode: int.tryParse(
              locationType == PresetAddressType.area ? addr['code'].toString() : addr['area_code'].toString(),
            ),
            streetCode: int.tryParse(
              locationType == PresetAddressType.street ? addr['code'].toString() : 'null',
            ),
          ),
        )
        .toList();
  }
  return [];
}
/// 与地图接单圈 [radiusMeters]（米，如 800）一致：用户到任务起点的直线距离 ≤ 半径即视为在范围内。
bool isWithinOrderApplyRange({
  required double userLat,
  required double userLng,
  required double orderLat,
  required double orderLng,
  required int radiusMeters,
}) {
  if (radiusMeters <= 0) return true;
  final meters =
  Geolocator.distanceBetween(userLat, userLng, orderLat, orderLng);
  return meters <= radiusMeters;
}

/// 距进入接单圈还剩多少公里（在圈内则为 0.000）。
String kmRemainingToEnterOrderRange({
  required double userLat,
  required double userLng,
  required double orderLat,
  required double orderLng,
  required int radiusMeters,
}) {
  if (radiusMeters <= 0) return '0.000';
  final meters =
  Geolocator.distanceBetween(userLat, userLng, orderLat, orderLng);
  final remaining = (meters - radiusMeters).clamp(0.0, double.infinity);
  return (remaining / 1000).toStringAsFixed(3);
}