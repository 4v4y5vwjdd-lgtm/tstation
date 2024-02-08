enum PresetAddressType {
  country,
  province,
  city,
  area,
  street;

  @override
  String toString() {
    Map<PresetAddressType, String> addresstype = {
      PresetAddressType.country: 'countries',
      PresetAddressType.province: 'provinces',
      PresetAddressType.city: 'cities',
      PresetAddressType.area: 'areas',
      PresetAddressType.street: 'streets',
    };

    return addresstype[this] ?? 'Invalid Type';
  }

  String toParentCode() {
    Map<PresetAddressType, String> parentCodes = {
      PresetAddressType.country: 'country_code',
      PresetAddressType.province: 'country_code',
      PresetAddressType.city: 'province_code',
      PresetAddressType.area: 'city_code',
      PresetAddressType.street: 'area_code',
    };

    return parentCodes[this] ?? 'Invalid Type';
  }
}
