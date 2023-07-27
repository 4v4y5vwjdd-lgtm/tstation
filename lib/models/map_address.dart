import 'package:flutter/foundation.dart';

abstract class OrderAddress {
  String get name;

  /// Serialize the address in JSON format
  Map<String, dynamic> toJson({bool removeNull = true});

  @override
  String toString() {
    return '$runtimeType (name: $name, ...)';
  }

  @override
  bool operator ==(Object other) {
    throw UnimplementedError();
  }

  @override
  int get hashCode => throw UnimplementedError();
}

@immutable
class MapAddress extends OrderAddress {
  MapAddress({
    required this.name,
    required this.formattedAddress,
    required this.placeId,
    required this.latitude,
    required this.longitude,
  });

  @override
  final String name;
  final String formattedAddress;
  final String placeId;
  final double latitude;
  final double longitude;

  static MapAddress fromMapApiJson(Map<String, dynamic> json) {
    return MapAddress(
      name: json['name'] ?? json['formatted_address'],
      formattedAddress: json['formatted_address'],
      placeId: json['place_id'],
      latitude: json['geometry']['location']['lat'],
      longitude: json['geometry']['location']['lng'],
    );
  }

  @override
  Map<String, dynamic> toJson({bool removeNull = true}) {
    return {
      'name': name,
      'formatted_address': formattedAddress,
      'place_id': placeId,
      'latitude': latitude,
      'longitude': longitude,
    }..removeWhere((key, value) => !removeNull && value == null);
  }

  @override
  String toString() {
    return '$runtimeType (name: $name, placeId: $placeId, latitude: $latitude, longitude: $longitude)';
  }

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is MapAddress &&
        other.placeId == placeId &&
        other.latitude == latitude &&
        other.longitude == longitude;
  }

  @override
  int get hashCode => Object.hash(placeId, latitude, longitude);
}

@immutable
class PresetAddress extends OrderAddress {
  PresetAddress({
    required this.name,
    this.countryId,
    this.provinceId,
    this.regionId,
    this.cityId,
  }) {
    if ([countryId, provinceId, regionId, cityId]
            .where((el) => el != null)
            .singleOrNull ==
        null) {
      throw Exception(
          'None or More than 1 location ID is supplied, only 1 is allowed.');
    }
  }

  @override
  final String name;
  final int? countryId;
  final int? provinceId;
  final int? regionId;
  final int? cityId;

  @override
  Map<String, dynamic> toJson({bool removeNull = true}) {
    return {
      'name': name,
      'country_id': countryId,
      'province_id': provinceId,
      'region_id': regionId,
      'city_id': cityId,
    }..removeWhere((key, value) => !removeNull && value == null);
  }

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is PresetAddress &&
        other.countryId == countryId &&
        other.provinceId == provinceId &&
        other.regionId == regionId &&
        other.cityId == cityId;
  }

  @override
  int get hashCode => Object.hash(countryId, provinceId, regionId, cityId);
}
