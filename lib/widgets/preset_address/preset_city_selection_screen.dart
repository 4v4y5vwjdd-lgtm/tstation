import 'package:flutter/material.dart';

import '../../enums/preset_address_type.dart';
import '../../enums/supported_locale.dart';
import '../../l10n/l10n.dart';
import '../../models/address.dart';
import '../../models/translation.dart';
import '../../services/api.dart';

import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import 'component/preset_city_option_button.dart';

class PresetCitySelectionScreen extends StatefulWidget {
  const PresetCitySelectionScreen({
    super.key,
    required this.countryCode,
    required this.max,
    required this.initialOptions,
    this.onChanged,
    this.onClosed,
  });

  final int countryCode;

  /// Maximum amount of selection
  final int max;

  final List<PresetAddress> initialOptions;

  final Function(List<PresetAddress> options)? onChanged;
  final Function(List<PresetAddress> options)? onClosed;

  @override
  State<PresetCitySelectionScreen> createState() => _PresetCitySelectionScreenState();
}

class _PresetCitySelectionScreenState extends State<PresetCitySelectionScreen> {
  final List<PresetAddress> _selectedOptions = [];
  List<PresetAddress> provinceList = [];
  List<PresetAddress> cityList = [];
  List<PresetAddress> areaList = [];
  List<PresetAddress> streetList = [];
  // Expanded tile index: -1 -> all closed
  List<int> selected = [-1, -1, -1];

  Future<List<PresetAddress>?> _fetchLocationPreset(
    PresetAddressType locationType, {
    String? parentCode,
  }) async {
    var res = await Api().get(
      context: context,
      path: '/api/location/${locationType.toString()}',
      queries: {
        locationType.toParentCode(): parentCode,
      },
    );
    if (res?.data?['location'].isNotEmpty) {
      return res?.data?['location']
          .where(
            (city) => city['name'] != null,
          )
          .map<PresetAddress>(
            (city) => PresetAddress(
              name: Translation.fromFieldName('name', city).get(SupportedLocale.zhHk),
              type: locationType,
              countryCode: int.tryParse(city['country_code'].toString()),
              provinceCode: int.tryParse(locationType == PresetAddressType.province
                  ? city['code'].toString()
                  : city['province_code'].toString()),
              cityCode: int.tryParse(
                locationType == PresetAddressType.city ? city['code'].toString() : city['city_code'].toString(),
              ),
              areaCode: int.tryParse(
                locationType == PresetAddressType.area ? city['code'].toString() : city['area_code'].toString(),
              ),
              streetCode: int.tryParse(
                locationType == PresetAddressType.street ? city['code'].toString() : 'null',
              ),
            ),
          )
          .toList();
    }
    return [];
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      provinceList = await _fetchLocationPreset(
            PresetAddressType.province,
            parentCode: widget.countryCode.toString(),
          ) ??
          [];
      setState(() {});
    });
    _selectedOptions.addAll(widget.initialOptions);
    super.initState();
  }

  @override
  void dispose() {
    widget.onClosed?.call(_selectedOptions..clear());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_outlined, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          L10n.of(context)!.selectLocation,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Column(
            children: [
              ListView.builder(
                key: Key('builder ${selected[0].toString()}'),
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: provinceList.length,
                itemBuilder: (context, pIndex) {
                  return ExpansionTile(
                    key: Key(pIndex.toString()),
                    shape: const Border(),
                    collapsedShape: const Border(),
                    initiallyExpanded: pIndex == selected[0],
                    title: _optionButton(provinceList[pIndex], pIndex == selected[0]),
                    collapsedIconColor: AppColor.paragraph.withOpacity(0.7),
                    onExpansionChanged: (expanded) async {
                      if (expanded) {
                        cityList.clear();
                        cityList = await _fetchLocationPreset(
                              PresetAddressType.city,
                              parentCode: provinceList[pIndex].provinceCode.toString(),
                            ) ??
                            [];
                        setState(() {
                          selected[0] = pIndex;
                          selected[1] = -1;
                          selected[2] = -1;
                        });
                      } else {
                        setState(() {
                          selected = [-1, -1, -1];
                        });
                      }
                    },
                    children: [
                      ListView.builder(
                        key: Key('builder ${selected[1].toString()}'),
                        shrinkWrap: true,
                        padding: const EdgeInsets.only(left: 20),
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: cityList.length,
                        itemBuilder: (context, cIndex) {
                          return cityList.isNotEmpty
                              ? ExpansionTile(
                                  key: Key(cIndex.toString()),
                                  shape: const Border(),
                                  collapsedShape: const Border(),
                                  initiallyExpanded: cIndex == selected[1],
                                  title: _optionButton(cityList[cIndex], cIndex == selected[1]),
                                  collapsedIconColor: AppColor.paragraph.withOpacity(0.7),
                                  onExpansionChanged: (expanded) async {
                                    if (expanded) {
                                      areaList.clear();
                                      areaList = await _fetchLocationPreset(
                                            PresetAddressType.area,
                                            parentCode: cityList[cIndex].cityCode.toString(),
                                          ) ??
                                          [];
                                      setState(() {
                                        selected[1] = cIndex;
                                        selected[2] = -1;
                                      });
                                    } else {
                                      setState(() {
                                        selected[1] = -1;
                                        selected[2] = -1;
                                      });
                                    }
                                  },
                                  children: [
                                    ListView.builder(
                                      key: Key('builder ${selected[2].toString()}'),
                                      shrinkWrap: true,
                                      padding: const EdgeInsets.only(left: 20),
                                      physics: const NeverScrollableScrollPhysics(),
                                      itemCount: areaList.length,
                                      itemBuilder: (context, aIndex) {
                                        if (widget.countryCode != 3) {
                                          return areaList.isNotEmpty
                                              ? Theme(
                                                  data: ThemeData(
                                                    splashColor: Colors.transparent,
                                                    highlightColor: Colors.transparent,
                                                  ),
                                                  child: ExpansionTile(
                                                    collapsedIconColor: Colors.transparent,
                                                    iconColor: Colors.transparent,
                                                    shape: const Border(),
                                                    collapsedShape: const Border(),
                                                    key: Key(aIndex.toString()),
                                                    title: _optionButton(areaList[aIndex], true),
                                                  ),
                                                )
                                              : Container();
                                        } else {
                                          return areaList.isNotEmpty
                                              ? ExpansionTile(
                                                  key: Key(aIndex.toString()),
                                                  shape: const Border(),
                                                  collapsedShape: const Border(),
                                                  initiallyExpanded: aIndex == selected[2],
                                                  title: _optionButton(areaList[aIndex], aIndex == selected[2]),
                                                  collapsedIconColor: AppColor.paragraph.withOpacity(0.7),
                                                  onExpansionChanged: (expanded) async {
                                                    if (expanded) {
                                                      streetList.clear();
                                                      streetList = await _fetchLocationPreset(
                                                            PresetAddressType.street,
                                                            parentCode: areaList[aIndex].areaCode.toString(),
                                                          ) ??
                                                          [];
                                                      setState(() {
                                                        selected[2] = aIndex;
                                                      });
                                                    } else {
                                                      setState(() {
                                                        selected[2] = -1;
                                                      });
                                                    }
                                                  },
                                                  children: [
                                                    ListView.builder(
                                                      shrinkWrap: true,
                                                      padding: const EdgeInsets.only(left: 20),
                                                      physics: const NeverScrollableScrollPhysics(),
                                                      itemCount: streetList.length,
                                                      itemBuilder: (context, sIndex) {
                                                        return streetList.isNotEmpty
                                                            ? Theme(
                                                                data: ThemeData(
                                                                  splashColor: Colors.transparent,
                                                                  highlightColor: Colors.transparent,
                                                                ),
                                                                child: ExpansionTile(
                                                                  collapsedIconColor: Colors.transparent,
                                                                  iconColor: Colors.transparent,
                                                                  shape: const Border(),
                                                                  collapsedShape: const Border(),
                                                                  key: Key(sIndex.toString()),
                                                                  title: _optionButton(streetList[sIndex], true),
                                                                ),
                                                              )
                                                            : Container();
                                                      },
                                                    )
                                                  ],
                                                )
                                              : Container();
                                        }
                                      },
                                    )
                                  ],
                                )
                              : Container();
                        },
                      )
                    ],
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  PresetCityOptionButton _optionButton(PresetAddress address, bool focus) {
    return PresetCityOptionButton(
      option: address,
      focus: focus,
      isSelected: _selectedOptions.contains(address),
      canSelect: (isSelected) => isSelected || _selectedOptions.length < widget.max,
      onPressed: (isSelected, option) async {
        if (isSelected && option != null) {
          _selectedOptions.add(option);
        } else {
          _selectedOptions.remove(option);
        }
        widget.onChanged?.call(_selectedOptions);
      },
    );
  }
}
