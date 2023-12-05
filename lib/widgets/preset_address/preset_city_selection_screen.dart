import 'package:expandable_tree_menu/expandable_tree_menu.dart';
import 'package:flutter/material.dart';

import '../../enums/preset_address_type.dart';
import '../../enums/supported_locale.dart';
import '../../models/address.dart';
import '../../models/translation.dart';
import '../../services/api.dart';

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
  List<int> selected = [-1, -1, -1];

  Future<List<PresetAddress>?> _fetchLocationPreset(
    PresetAddressType locationType, {
    String? parentCode,
  }) async {
    var res = await Api().get(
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
        title: const Text(
          '選擇區域',
          style: TextStyle(fontSize: 18.0, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            ListView.builder(
              key: Key('builder ${selected[0].toString()}'),
              padding: const EdgeInsets.only(left: 10.0),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: provinceList.length,
              itemBuilder: (context, pIndex) {
                return ExpansionTile(
                  key: Key(pIndex.toString()),
                  initiallyExpanded: pIndex == selected[0],
                  title: Text(provinceList[pIndex].name),
                  onExpansionChanged: ((newState) async {
                    if (newState) {
                      cityList = (await _fetchLocationPreset(
                            PresetAddressType.city,
                            parentCode: provinceList[pIndex].provinceCode.toString(),
                          )) ??
                          [];
                      setState(() {
                        selected[0] = pIndex;
                      });
                    } else {
                      setState(() {
                        selected = [-1, -1, -1];
                      });
                    }
                  }),
                  children: [
                    ListView.builder(
                      key: Key('builder ${selected[1].toString()}'),
                      shrinkWrap: true,
                      padding: const EdgeInsets.only(left: 10),
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: cityList.length,
                      itemBuilder: (context, cIndex) {
                        return ExpansionTile(
                          key: Key(cIndex.toString()),
                          initiallyExpanded: cIndex == selected[1],
                          title: Text(cityList[cIndex].name),
                          onExpansionChanged: ((newState) async {
                            if (newState) {
                              areaList = (await _fetchLocationPreset(
                                    PresetAddressType.area,
                                    parentCode: cityList[cIndex].cityCode.toString(),
                                  )) ??
                                  [];
                              setState(() {
                                selected[1] = cIndex;
                              });
                            } else {
                              setState(() {
                                selected[1] = -1;
                                selected[2] = -1;
                              });
                            }
                          }),
                          children: [
                            ListView.builder(
                              key: Key('builder ${selected[2].toString()}'),
                              shrinkWrap: true,
                              padding: const EdgeInsets.only(left: 10),
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: areaList.length,
                              itemBuilder: (context, aIndex) {
                                if (widget.countryCode != 3) {
                                  return PresetCityOptionButton(
                                    option: areaList[aIndex],
                                    isSelected: _selectedOptions.contains(areaList[aIndex]),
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
                                } else {
                                  return ExpansionTile(
                                    key: Key(aIndex.toString()),
                                    initiallyExpanded: aIndex == selected[2],
                                    title: Text(areaList[aIndex].name),
                                    onExpansionChanged: ((newState) async {
                                      if (newState) {
                                        streetList = (await _fetchLocationPreset(
                                              PresetAddressType.street,
                                              parentCode: areaList[aIndex].areaCode.toString(),
                                            )) ??
                                            [];
                                        setState(() {
                                          selected[2] = aIndex;
                                        });
                                      } else {
                                        setState(() {
                                          selected[2] = -1;
                                        });
                                      }
                                    }),
                                    children: [
                                      ListView.builder(
                                        shrinkWrap: true,
                                        padding: const EdgeInsets.only(left: 10),
                                        physics: const NeverScrollableScrollPhysics(),
                                        itemCount: streetList.length,
                                        itemBuilder: (context, sIndex) {
                                          return PresetCityOptionButton(
                                            option: streetList[sIndex],
                                            isSelected: _selectedOptions.contains(streetList[sIndex]),
                                            canSelect: (isSelected) =>
                                                isSelected || _selectedOptions.length < widget.max,
                                            onPressed: (isSelected, option) async {
                                              if (isSelected && option != null) {
                                                _selectedOptions.add(option);
                                              } else {
                                                _selectedOptions.remove(option);
                                              }
                                              widget.onChanged?.call(_selectedOptions);
                                            },
                                          );
                                        },
                                      )
                                    ],
                                  );
                                }
                              },
                            )
                          ],
                        );
                      },
                    )
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
