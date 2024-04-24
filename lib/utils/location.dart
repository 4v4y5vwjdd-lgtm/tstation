import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';

import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../config/definition.dart';
import '../enums/preset_address_type.dart';
import '../exceptions/location_disabled_exception.dart';
import '../exceptions/location_perm_exception.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../models/address.dart';
import 'package:http/http.dart' as http;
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

Future<List<PresetAddress>?> fetchLocationPreset(
  PresetAddressType locationType, {
  String? parentCode,
  bool? popular,
}) async {
  Map<String, String> query = {};
  if (parentCode != null) {
    query[locationType.toParentCode()] = parentCode;
  }
  if (popular != null) {
    query['popular'] = popular ? '1' : '0';
  }
  var res = await Api().get(
    path: '/api/location/${locationType.toString()}',
    queries: query,
  );
  if (res?.data?['location'].isNotEmpty) {
    return res?.data?['location']
        .where(
          (city) => city['name'] != null,
        )
        .map<PresetAddress>(
          (city) => PresetAddress(
            name: Translation.fromFieldName('name', city),
            type: locationType,
            countryCode: int.tryParse(city['country_code'].toString()),
            provinceCode: int.tryParse(locationType == PresetAddressType.province
                ? city['code'].toString()
                : city['province_code'].toString()),
            cityCode: int.tryParse(
              locationType == PresetAddressType.city ? city['code'].toString() : city['city_code'].toString(),
            ),
            areaCode: int.tryParse(
              locationType == PresetAddressType.area ? city['code'].toString() : city['area_code'].toString(),
            ),
            streetCode: int.tryParse(
              locationType == PresetAddressType.street ? city['code'].toString() : 'null',
            ),
          ),
        )
        .toList();
  }
  return [];
}
