import 'package:flutter/foundation.dart';

import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter_platform_interface/google_maps_flutter_platform_interface.dart';

import '../config/definition.dart';
import '../enums/preset_address_type.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../services/api.dart';
import '../services/google_map_api.dart';
import '../utils/location.dart';
import '../utils/toast.dart';

import 'optional.dart';
import 'translation.dart';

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
  /// Select 地圖 when creating deals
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
      googleMapId: json['place_id'],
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
      googleMapId: placeId ?? googleMapId,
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
    return other is MapAddress && other.googleMapId == googleMapId && other.latitude == latitude && other.longitude == longitude;
  }

  @override
  int get hashCode => Object.hash(googleMapId, latitude, longitude);
}

@immutable
class PresetAddress extends Address {
  /// Select 區域 when creating deals
  PresetAddress({
    required this.name,
    required this.type,
    this.countryCode,
    this.provinceCode,
    this.cityCode,
    this.areaCode,
    this.streetCode,
    this.latitude,
    this.longitude,
  });

  @override
  final Translation name;
  final PresetAddressType type;
  final int? countryCode;
  final int? provinceCode;
  final int? cityCode;
  final int? areaCode;
  final int? streetCode;
  final double? latitude;
  final double? longitude;

  @override
  PresetAddress copyWith({
    Translation? name,
    PresetAddressType? type,
    Optional<int>? countryCode,
    Optional<int>? provinceCode,
    Optional<int>? cityCode,
    Optional<int>? areaCode,
    Optional<int>? streetCode,
    Optional<double>? latitude,
    Optional<double>? longitude,
  }) {
    return PresetAddress(
      name: name ?? this.name,
      type: type ?? this.type,
      countryCode: countryCode == null ? this.countryCode : countryCode.value,
      provinceCode: provinceCode == null ? this.provinceCode : provinceCode.value,
      cityCode: cityCode == null ? this.cityCode : cityCode.value,
      areaCode: areaCode == null ? this.areaCode : areaCode.value,
      streetCode: areaCode == null ? this.streetCode : areaCode.value,
      latitude: latitude == null ? this.latitude : latitude.value,
      longitude: longitude == null ? this.longitude : longitude.value,
    );
  }

  static Future<PresetAddress?> currentLocation() async {
    Position? pos = await getCurrentPosition();
    LatLng latlng = LatLng(pos!.latitude, pos.longitude);
    MapAddress addr = (await rGeocoding(latlng)).first;
    var res = await Api().get(
      path: '/api/location/current/${addr.googleMapId}',
      queries: {
        'country_code': AppLocalization.currentCountryCode,
      },
    );
    if (res?.success ?? false) {
      return PresetAddress.fromJson(res!.data!['result']);
    } else {
      AppToast.alert(
        L10n.of(navigatorKey.currentContext!)!.outOfCountry(Translation.fromFieldName('name', res!.data!).get(AppLocalization.currentLocale!)),
      );
      return null;
    }
  }

  static PresetAddress fromJson(Map<String, dynamic> json) {
    PresetAddressType type;

    if (json['area_code'] != null) {
      type = PresetAddressType.street;
    } else if (json['city_code'] != null) {
      type = PresetAddressType.area;
    } else if (json['province_code'] != null) {
      type = PresetAddressType.city;
    } else if (json['country_code'] != null) {
      type = PresetAddressType.province;
    } else {
      type = PresetAddressType.country;
    }

    return PresetAddress(
      name: Translation.fromFieldName('name', json),
      type: type,
      countryCode: int.tryParse(type == PresetAddressType.country ? json['code'].toString() : json['country_code'].toString()),
      provinceCode: int.tryParse(type == PresetAddressType.province ? json['code'].toString() : json['province_code'].toString()),
      cityCode: int.tryParse(type == PresetAddressType.city ? json['code'].toString() : json['city_code'].toString()),
      areaCode: int.tryParse(type == PresetAddressType.area ? json['code'].toString() : json['area_code'].toString()),
      streetCode: int.tryParse(type == PresetAddressType.street ? json['code'].toString() : json['street_code'].toString()),
    );
  }

  int? typeToCode() {
    Map<PresetAddressType, int?> code = {
      PresetAddressType.country: countryCode,
      PresetAddressType.province: provinceCode,
      PresetAddressType.city: cityCode,
      PresetAddressType.area: areaCode,
      PresetAddressType.street: streetCode,
    };
    return code[type];
  }

  int? parentCode() {
    Map<PresetAddressType, int?> code = {
      PresetAddressType.country: countryCode,
      PresetAddressType.province: countryCode,
      PresetAddressType.city: provinceCode,
      PresetAddressType.area: cityCode,
      PresetAddressType.street: areaCode,
    };
    return code[type];
  }

  @override
  Map<String, dynamic> toJson({bool removeNull = true}) {
    return {
      'name': name.toJson(),
      'country_code': countryCode,
      'province_code': provinceCode,
      'city_code': cityCode,
      'area_code': areaCode,
      'street_code': streetCode,
      'latitude': latitude,
      'longitude': longitude,
    }..removeWhere((key, value) => !removeNull && value == null);
  }

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is PresetAddress &&
        other.countryCode == countryCode &&
        other.provinceCode == provinceCode &&
        other.cityCode == cityCode &&
        other.areaCode == areaCode &&
        other.streetCode == streetCode;
  }

  @override
  int get hashCode => Object.hash(countryCode, provinceCode, cityCode, areaCode, streetCode);
}
