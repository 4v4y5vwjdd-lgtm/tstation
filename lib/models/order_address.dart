import '../enums/preset_address_type.dart';
import '../services/api.dart';

import 'address.dart';
import 'order_preset_address.dart';
import 'translation.dart';

/// A dataclass representing table "deal_address".
class OrderAddress extends Address {
  final int id;
  final String? placeId;
  final Translation fullAddress;
  final double? latitude;
  final double? longitude;
  final int? countryId;
  final int? provinceId;
  final int? regionId;
  final int? cityId;
  final int? radius;

  OrderAddress({
    required this.id,
    this.placeId,
    required this.fullAddress,
    this.latitude,
    this.longitude,
    this.countryId,
    this.provinceId,
    this.regionId,
    this.cityId,
    this.radius,
  });

  static OrderAddress fromJson(Map<String, dynamic> json) {
    return OrderAddress(
      id: json['id'],
      placeId: json['place_id'],
      fullAddress: Translation(
        'full_address',
        en: json['full_address_en'],
        zhHk: json['full_address_zh-Hant'],
      ),
      latitude: json['latitude'],
      longitude: json['longitude'],
      countryId: json['country_id'],
      provinceId: json['province_id'],
      regionId: json['region_id'],
      cityId: json['city_id'],
      radius: json['radius'],
    );
  }

  Future<OrderPresetAddress> getApproximateAddress() async {
    int id;
    PresetAddressType type;

    if (cityId != null) {
      id = cityId!;
      type = PresetAddressType.city;
    } else if (regionId != null) {
      id = regionId!;
      type = PresetAddressType.region;
    } else if (provinceId != null) {
      id = provinceId!;
      type = PresetAddressType.province;
    } else {
      id = countryId!;
      type = PresetAddressType.country;
    }

    return Api().get(path: '/api/location/by-type/${type.name}/$id').then((res) {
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
    int? countryId,
    int? provinceId,
    int? regionId,
    int? cityId,
    int? radius,
  }) {
    return OrderAddress(
      id: id ?? this.id,
      placeId: placeId ?? this.placeId,
      fullAddress: fullAddress ?? this.fullAddress,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      countryId: countryId ?? this.countryId,
      provinceId: provinceId ?? this.provinceId,
      regionId: regionId ?? this.regionId,
      cityId: cityId ?? this.cityId,
      radius: radius ?? this.radius,
    );
  }

  @override
  Translation get name => fullAddress;

  @override
  Map<String, dynamic> toJson({bool removeNull = true}) {
    return {
      'id': id,
      'place_id': placeId,
      'country_id': countryId,
      'province_id': provinceId,
      'region_id': regionId,
      'city_id': cityId,
      'radius': radius,
    }..removeWhere((key, value) => !removeNull && value == null);
  }

  @override
  String toString() {
    return '$runtimeType'
        '(id: $id, placeId: $placeId, fullAddress: $fullAddress, latitude: $latitude, longitude: $longitude, '
        'countryId: $countryId, provinceId: $provinceId, regionId: $regionId, cityId: $cityId, radius: $radius)';
  }

  @override
  bool operator ==(Object other) {
    if (other.runtimeType != runtimeType) {
      return false;
    }
    return other is OrderAddress &&
        other.id == id &&
        other.placeId == placeId &&
        other.fullAddress == fullAddress &&
        other.latitude == latitude &&
        other.longitude == longitude &&
        other.countryId == countryId &&
        other.provinceId == provinceId &&
        other.regionId == regionId &&
        other.cityId == cityId &&
        other.radius == radius;
  }

  @override
  int get hashCode => Object.hash(
        id,
        placeId,
        fullAddress,
        latitude,
        longitude,
        countryId,
        provinceId,
        regionId,
        cityId,
        radius,
      );
}
