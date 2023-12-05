enum PresetAddressType {
  country,
  province,
  city,
  area,
  street;

  @override
  String toString() {
    switch (this) {
      case PresetAddressType.country:
        return 'countries';
      case PresetAddressType.province:
        return 'provinces';
      case PresetAddressType.city:
        return 'cities';
      case PresetAddressType.area:
        return 'areas';
      case PresetAddressType.street:
        return 'streets';
    }
  }

  String toParentCode() {
    switch (this) {
      case PresetAddressType.country:
        return 'country_code';
      case PresetAddressType.province:
        return 'country_code';
      case PresetAddressType.city:
        return 'province_code';
      case PresetAddressType.area:
        return 'city_code';
      case PresetAddressType.street:
        return 'area_code';
    }
  }
}
