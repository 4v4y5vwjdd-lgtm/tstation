import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:http/http.dart' as http;

const Map<String, String> _header = {
  'Access-Control-Allow-Origin': '*',
  'Content-type': 'application/json',
  'Accept': 'application/json',
};

final String _apiKey = dotenv.get('GOOGLE_GEO_API_KEY');

@immutable
class GoogleAddress {
  const GoogleAddress(
    this.name,
    this.formattedAddress,
    this.placeId,
    this.latitude,
    this.longitude,
  );

  static GoogleAddress fromJson(Map<String, dynamic> json) {
    return GoogleAddress(
      json['name'] ?? json['formatted_address'],
      json['formatted_address'],
      json['place_id'],
      json['geometry']['location']['lat'],
      json['geometry']['location']['lng'],
    );
  }

  final String name;
  final String formattedAddress;
  final String placeId;
  final double? latitude;
  final double? longitude;

  @override
  String toString() {
    return '$name ($latitude, $longitude)';
  }

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is GoogleAddress &&
        other.placeId == placeId &&
        other.latitude == latitude &&
        other.longitude == longitude;
  }

  @override
  int get hashCode => Object.hash(placeId, latitude, longitude);
}

/// Query list of places matching the text string and any location bias that has been set.
///
/// https://developers.google.com/maps/documentation/places/web-service/search-text
Future<Iterable<GoogleAddress>> textSearch(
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
  return http
      .get(
    Uri.https(
      'maps.googleapis.com',
      '/maps/api/place/textsearch/json',
      {
        'query': input,
        'key': apiKey ?? dotenv.get('GOOGLE_GEO_API_KEY'),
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
    var results = (json.decode(value.body)['results'] as List)
        .cast<Map<String, dynamic>>();
    return results.map(
      (addr) => GoogleAddress.fromJson(addr),
    );
  });
}

///  Translating a location on the map into a human-readable address
///
/// https://developers.google.com/maps/documentation/geocoding/requests-reverse-geocoding
Future<Iterable<GoogleAddress>> rGeocoding(
  LatLng latlng, {
  String? apiKey,
  String? language,
  String? resultType,
  String? locationType,
}) {
  return http
      .get(
    Uri.https(
      'maps.googleapis.com',
      '/maps/api/geocode/json',
      {
        'latlng': '${latlng.latitude},${latlng.longitude}',
        'key': apiKey ?? dotenv.get('GOOGLE_GEO_API_KEY'),
        'language': language,
        'result_type': resultType,
        'location_type': locationType,
      }..removeWhere((key, value) => value == null),
    ),
    headers: _header,
  )
      .then((value) {
    var results = (json.decode(value.body)['results'] as List)
        .cast<Map<String, dynamic>>();
    return results.map((addr) => GoogleAddress.fromJson(addr));
  });
}
