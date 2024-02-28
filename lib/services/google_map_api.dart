import 'dart:convert';
import 'dart:io';

import 'package:flutter_dotenv/flutter_dotenv.dart';
//import 'package:flutter_test/flutter_test.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

import '../config/definition.dart';
import '../exceptions/google_map_api_disabled_exception.dart';
import '../models/address.dart';

Map<String, String> _header = {
  'Access-Control-Allow-Origin': '*',
  'Content-type': 'application/json',
  'Accept': 'application/json',
};

final String _apiKey = Platform.isIOS ? dotenv.get('IOS_GOOGLE_GEO_API_KEY') : dotenv.get('GOOGLE_GEO_API_KEY');

/// Query list of places matching the text string and any location bias that has been set.
///
/// https://developers.google.com/maps/documentation/places/web-service/search-text
Future<Iterable<MapAddress>> textSearch(
  String input, {
  String? apiKey,
  double? radius,
  String? language,
  String? location,
  int? maxprice,
  bool? opennow,
  String? pagetoken,
  String? region,
  String? type,
}) {
  if (!(Global.mapSearchActive ?? false)) {
    throw GoogleMapApiDisabledException();
  }
  return http
      .get(
    Uri.https(
      'maps.googleapis.com',
      '/maps/api/place/textsearch/json',
      {
        'query': input,
        'key': apiKey ?? _apiKey,
        'radius': radius,
        'language': language,
        'location': location,
        'maxprice': maxprice,
        'opennow': opennow,
        'pagetoken': pagetoken,
        'region': region,
        'type': type,
      }..removeWhere((key, value) => value == null),
    ),
    headers: _header,
  )
      .then((value) {
    print(value.body);
    var results = (json.decode(value.body)['results'] as List).cast<Map<String, dynamic>>();
    return results.map(
      (addr) => MapAddress.fromMapApiJson(addr),
    );
  });
}

///  Translating a location on the map into a human-readable address
///
/// https://developers.google.com/maps/documentation/geocoding/requests-reverse-geocoding
Future<Iterable<MapAddress>> rGeocoding(
  LatLng latlng, {
  String? apiKey,
  String? language,
  String? resultType,
  String? locationType,
}) {
  if (!(Global.mapSearchActive ?? false)) {
    throw GoogleMapApiDisabledException();
  }
  return http
      .get(
    Uri.https(
      'maps.googleapis.com',
      '/maps/api/geocode/json',
      {
        'latlng': '${latlng.latitude},${latlng.longitude}',
        'key': apiKey ?? _apiKey,
        'language': language,
        'result_type': resultType,
        'location_type': locationType,
      }..removeWhere((key, value) => value == null),
    ),
    headers: _header,
  )
      .then((value) {
    print(value.body);
    var results = (json.decode(value.body)['results'] as List).cast<Map<String, dynamic>>();
    return results.map((addr) => MapAddress.fromMapApiJson(addr));
  });
}
