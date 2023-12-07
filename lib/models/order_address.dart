import 'package:flutter/material.dart';

import '../enums/preset_address_type.dart';
import '../services/api.dart';

import 'address.dart';
import 'order_preset_address.dart';
import 'translation.dart';

/// A dataclass representing table "deal_address".
class OrderAddress extends Address {
  final int id;
  final String? googleMapId;
  final Translation fullAddress;
  final double? latitude;
  final double? longitude;
  final int? countryCode;
  final int? provinceCode;
  final int? cityCode;
  final int? areaCode;
  final int? streetCode;
  final int? radius;

  OrderAddress({
    required this.id,
    this.googleMapId,
    required this.fullAddress,
    this.latitude,
    this.longitude,
    this.countryCode,
    this.provinceCode,
    this.cityCode,
    this.areaCode,
    this.streetCode,
    this.radius,
  });

  static OrderAddress fromJson(Map<String, dynamic> json) {
    return OrderAddress(
      id: json['id'],
      googleMapId: json['google_map_id'],
      fullAddress: Translation(
        'full_address',
        en: json['full_address_en'],
        zhHk: json['full_address_zh-Hant'],
      ),
      latitude: json['latitude'],
      longitude: json['longitude'],
      countryCode: int.tryParse(json['country_code'] ?? 'null'),
      provinceCode: int.tryParse(json['province_code'] ?? 'null'),
      cityCode: int.tryParse(json['city_code'] ?? 'null'),
      areaCode: int.tryParse(json['area_code'] ?? 'null'),
      streetCode: int.tryParse(json['street_code'] ?? 'null'),
      radius: json['radius'],
    );
  }

  Future<OrderPresetAddress?>? getApproximateAddress(BuildContext context) async {
    int id;
    PresetAddressType type;

    if (streetCode != null) {
      id = streetCode!;
      type = PresetAddressType.street;
    } else if (areaCode != null) {
      id = areaCode!;
      type = PresetAddressType.area;
    } else if (cityCode != null) {
      id = cityCode!;
      type = PresetAddressType.city;
    } else if (provinceCode != null) {
      id = provinceCode!;
      type = PresetAddressType.province;
    } else {
      id = countryCode!;
      type = PresetAddressType.country;
    }

    return Api()
        .get(
      context: context,
      path: '/api/location/by-type/${type.name}/$id',
    )
        ?.then((res) {
      return OrderPresetAddress(
        type: type,
        id: id,
        name: Translation.fromFieldName(
          'name',
          res.data!['location'],
        ),
      );
    });
  }

  @override
  OrderAddress copyWith({
    int? id,
    String? placeId,
    Translation? fullAddress,
    double? latitude,
    double? longitude,
    int? countryCode,
    int? provinceCode,
    int? cityCode,
    int? areaCode,
    int? streetCode,
    int? radius,
  }) {
    return OrderAddress(
      id: id ?? this.id,
      googleMapId: placeId ?? googleMapId,
      fullAddress: fullAddress ?? this.fullAddress,
      latitude: latitude,
      longitude: longitude,
      countryCode: countryCode,
      provinceCode: provinceCode,
      cityCode: cityCode,
      areaCode: areaCode,
      streetCode: streetCode,
      radius: radius,
    );
  }

  @override
  Translation get name => fullAddress;

  @override
  Map<String, dynamic> toJson({bool removeNull = true}) {
    return {
      'id': id,
      'google_map_id': googleMapId,
      'country_code': countryCode,
      'province_code': provinceCode,
      'city_code': cityCode,
      'area_code': areaCode,
      'street_code': streetCode,
      'radius': radius,
      'latitude': latitude,
      'longitude': longitude,
    }..removeWhere((key, value) => !removeNull && value == null);
  }

  @override
  String toString() {
    return '$runtimeType'
        '(id: $id, placeId: $googleMapId, fullAddress: $fullAddress, latitude: $latitude, longitude: $longitude, '
        'countryId: $countryCode, provinceId: $provinceCode, regionId: $cityCode, cityId: $areaCode, radius: $radius)';
  }

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is OrderAddress &&
        other.id == id &&
        other.googleMapId == googleMapId &&
        other.fullAddress == fullAddress &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.countryCode == countryCode &&
        other.provinceCode == provinceCode &&
        other.cityCode == cityCode &&
        other.areaCode == areaCode &&
        other.streetCode == streetCode &&
        other.radius == radius;
  }

  @override
  int get hashCode => Object.hash(
        id,
        googleMapId,
        fullAddress,
        latitude,
        longitude,
        countryCode,
        provinceCode,
        cityCode,
        areaCode,
        streetCode,
        radius,
      );
}
