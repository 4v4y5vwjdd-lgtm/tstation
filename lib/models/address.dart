import 'package:flutter/foundation.dart';

import 'optional.dart';

abstract class Address<T> {
  T get name;

  /// Serialize the address in JSON format
  Map<String, dynamic> toJson({bool removeNull = true});

  Address copyWith();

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
class MapAddress extends Address {
  MapAddress({
    required this.name,
    required this.formattedAddress,
    required this.googleMapId,
    required this.latitude,
    required this.longitude,
    required this.radius,
  });

  @override
  final String name;
  final String formattedAddress;
  final String googleMapId;
  final double latitude;
  final double longitude;
  final int radius;

  static MapAddress fromMapApiJson(Map<String, dynamic> json) {
    return MapAddress(
      name: json['name'] ?? json['formatted_address'],
      formattedAddress: json['formatted_address'],
      googleMapId: json['google_map_id'],
      latitude: json['geometry']['location']['lat'],
      longitude: json['geometry']['location']['lng'],
      radius: 0,
    );
  }

  @override
  MapAddress copyWith({
    String? name,
    String? formattedAddress,
    String? placeId,
    double? latitude,
    double? longitude,
    int? radius,
  }) {
    return MapAddress(
      name: name ?? this.name,
      formattedAddress: formattedAddress ?? this.formattedAddress,
      googleMapId: placeId ?? this.googleMapId,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      radius: radius ?? this.radius,
    );
  }

  @override
  Map<String, dynamic> toJson({bool removeNull = true}) {
    return {
      'name': name,
      'formatted_address': formattedAddress,
      'google_map_id': googleMapId,
      'latitude': latitude,
      'longitude': longitude,
      'radius': radius
    }..removeWhere((key, value) => !removeNull && value == null);
  }

  @override
  String toString() {
    return '$runtimeType'
        '(name: "$name", placeId: $googleMapId, latitude: $latitude, longitude: $longitude, '
        'radius: $radius)';
  }

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is MapAddress &&
        other.googleMapId == googleMapId &&
        other.latitude == latitude &&
        other.longitude == longitude;
  }

  @override
  int get hashCode => Object.hash(googleMapId, latitude, longitude);
}

@immutable
class PresetAddress extends Address {
  PresetAddress({
    required this.name,
    this.countryId,
    this.provinceId,
    this.regionId,
    this.cityId,
  });

  @override
  final String name;
  final int? countryId;
  final int? provinceId;
  final int? regionId;
  final int? cityId;

  @override
  PresetAddress copyWith({
    String? name,
    Optional<int>? countryId,
    Optional<int>? provinceId,
    Optional<int>? regionId,
    Optional<int>? cityId,
  }) {
    return PresetAddress(
      name: name ?? this.name,
      countryId: countryId == null ? this.countryId : countryId.value,
      provinceId: provinceId == null ? this.provinceId : provinceId.value,
      regionId: regionId == null ? this.regionId : regionId.value,
      cityId: cityId == null ? this.cityId : cityId.value,
    );
  }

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
