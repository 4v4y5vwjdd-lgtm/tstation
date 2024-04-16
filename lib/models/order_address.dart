import '../config/definition.dart';
import '../enums/preset_address_type.dart';
import 'address.dart';
import 'translation.dart';

/// A dataclass representing table `deal_address`.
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
        zhCn: json['full_address_zh'],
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

  PresetAddress toPresetAddress() {
    PresetAddressType type;
    if (streetCode != null) {
      type = PresetAddressType.street;
    } else if (areaCode != null) {
      type = PresetAddressType.area;
    } else if (cityCode != null) {
      type = PresetAddressType.city;
    } else if (provinceCode != null) {
      type = PresetAddressType.province;
    } else {
      type = PresetAddressType.country;
    }
    return PresetAddress(
      name: name.get(AppLocalization.currentLocale!),
      type: type,
      countryCode: int.tryParse(countryCode.toString()),
      provinceCode: int.tryParse(provinceCode.toString()),
      cityCode: int.tryParse(cityCode.toString()),
      areaCode: int.tryParse(areaCode.toString()),
      streetCode: int.tryParse(streetCode.toString()),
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
