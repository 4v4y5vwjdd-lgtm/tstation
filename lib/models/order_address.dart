import '../enums/preset_address_type.dart';
import '../services/api.dart';

import 'order_preset_address.dart';
import 'translation.dart';

/// A dataclass representing table "deal_address".
class OrderAddress {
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
        radius: json['radius']);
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

    return Api()
        .get(path: '/api/location/by-type/${type.name}/$id')
        .then((res) {
      return OrderPresetAddress(
          type: type,
          id: id,
          name: Translation.fromFieldName('name', res.data!['location']));
    });
  }
}
