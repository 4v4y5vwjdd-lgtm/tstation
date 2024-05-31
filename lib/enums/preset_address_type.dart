/// Select 區域 when creating deals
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

  String toParentType() {
    Map<PresetAddressType, String> parentCodes = {
      PresetAddressType.country: 'country_code',
      PresetAddressType.province: 'country_code',
      PresetAddressType.city: 'province_code',
      PresetAddressType.area: 'city_code',
      PresetAddressType.street: 'area_code',
    };

    return parentCodes[this] ?? 'Invalid Type';
  }

  PresetAddressType? toChildrenType() {
    Map<PresetAddressType, PresetAddressType?> childrenType = {
      PresetAddressType.country: PresetAddressType.province,
      PresetAddressType.province: PresetAddressType.city,
      PresetAddressType.city: PresetAddressType.area,
      PresetAddressType.area: PresetAddressType.street,
      PresetAddressType.street: PresetAddressType.street,
    };

    return childrenType[this];
  }
}
