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
}
