import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../enums/preset_address_type.dart';
import '../../enums/supported_locale.dart';
import '../../l10n/l10n.dart';
import '../../models/address.dart';
import '../../models/translation.dart';
import '../../services/api.dart';

import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import 'component/preset_address_option_button.dart';

class PresetAddressSelectionScreen extends StatefulWidget {
  const PresetAddressSelectionScreen({
    super.key,
    required this.countryCode,
    required this.max,
    this.initialValue,
    this.onChanged,
  });

  final int countryCode;

  /// Maximum amount of selection
  final int max;

  final PresetAddress? initialValue;

  final Function(PresetAddress? options)? onChanged;

  @override
  State<PresetAddressSelectionScreen> createState() => _PresetAddressSelectionScreenState();
}

class _PresetAddressSelectionScreenState extends State<PresetAddressSelectionScreen> {
  PresetAddress? _selectedOptions;
  List<PresetAddress> provinceList = [];
  List<PresetAddress> cityList = [];
  List<PresetAddress> areaList = [];
  List<PresetAddress> streetList = [];
  // Expanded tile index: -1 -> all closed
  List<int> selected = [-1, -1, -1];
  Map<PresetAddressType, int> initialCode = {
    PresetAddressType.province: -1,
    PresetAddressType.city: -1,
    PresetAddressType.area: -1,
  };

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
      context.loaderOverlay.show();
      provinceList = await _fetchLocationPreset(
            PresetAddressType.province,
            parentCode: widget.countryCode.toString(),
          ) ??
          [];
      if (widget.initialValue != null) {
        cityList = await _fetchLocationPreset(
              PresetAddressType.city,
              parentCode: widget.initialValue!.provinceCode.toString(),
            ) ??
            [];
        initialCode[PresetAddressType.province] = widget.initialValue!.provinceCode!;
        PresetAddressType type = widget.initialValue!.type;
        if (type == PresetAddressType.city || type == PresetAddressType.area || type == PresetAddressType.street) {
          areaList = await _fetchLocationPreset(
                PresetAddressType.area,
                parentCode: widget.initialValue!.cityCode.toString(),
              ) ??
              [];
          initialCode[PresetAddressType.city] = widget.initialValue!.cityCode!;
          if (type == PresetAddressType.area || type == PresetAddressType.street) {
            streetList = await _fetchLocationPreset(
                  PresetAddressType.street,
                  parentCode: widget.initialValue!.areaCode.toString(),
                ) ??
                [];
            initialCode[PresetAddressType.area] = widget.initialValue!.areaCode!;
          }
        }
      }
      setState(() {
        _selectedOptions = widget.initialValue;
      });
      if (context.mounted) context.loaderOverlay.hide();
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      onWillPop: () async {
        widget.onChanged?.call(_selectedOptions);
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primary,
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_outlined, color: Colors.white),
            onPressed: () {
              widget.onChanged?.call(_selectedOptions);
              Navigator.of(context).pop();
            },
          ),
          title: Text(
            L10n.of(context)!.selectLocation,
            style: const TextStyle(fontSize: 18.0, color: Colors.white),
          ),
          centerTitle: true,
        ),
        floatingActionButton: Container(
          margin: const EdgeInsets.only(bottom: 30),
          width: 300,
          child: FloatingActionButton.extended(
            onPressed: () {
              widget.onChanged?.call(_selectedOptions);
              Navigator.of(context).pop();
            },
            label: Text(
              L10n.of(context)!.confirm,
              style: const TextStyle(color: Colors.white),
            ),
            heroTag: null,
            elevation: 0,
            highlightElevation: 0,
            backgroundColor: AppColor.primary.withOpacity(0.7),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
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
                    return ListTileTheme(
                      dense: true,
                      child: ExpansionTile(
                        key: Key(pIndex.toString()),
                        shape: const Border(),
                        collapsedShape: const Border(),
                        initiallyExpanded: pIndex == selected[0] ||
                            provinceList[pIndex].provinceCode == initialCode[PresetAddressType.province],
                        title: _optionButton(provinceList[pIndex], index: pIndex),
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
                          Padding(
                            padding: const EdgeInsets.only(left: 30.0),
                            child: ExpansionTile(
                              collapsedIconColor: Colors.transparent,
                              iconColor: Colors.transparent,
                              shape: const Border(),
                              collapsedShape: const Border(),
                              key: Key('${pIndex}_all'),
                              title: _optionButton(provinceList[pIndex], index: pIndex, all: true),
                            ),
                          ),
                          ListView.builder(
                            key: Key('builder ${selected[1].toString()}'),
                            shrinkWrap: true,
                            padding: const EdgeInsets.only(left: 30),
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: cityList.length,
                            itemBuilder: (context, cIndex) {
                              return cityList.isNotEmpty
                                  ? ExpansionTile(
                                      key: Key(cIndex.toString()),
                                      shape: const Border(),
                                      collapsedShape: const Border(),
                                      initiallyExpanded: cIndex == selected[1] ||
                                          cityList[cIndex].cityCode == initialCode[PresetAddressType.city],
                                      title: _optionButton(cityList[cIndex], index: cIndex),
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
                                        Padding(
                                          padding: const EdgeInsets.only(left: 30.0),
                                          child: ExpansionTile(
                                            collapsedIconColor: Colors.transparent,
                                            iconColor: Colors.transparent,
                                            shape: const Border(),
                                            collapsedShape: const Border(),
                                            key: Key('${cIndex}_all'),
                                            title: _optionButton(cityList[cIndex], index: cIndex, all: true),
                                          ),
                                        ),
                                        ListView.builder(
                                          key: Key('builder ${selected[2].toString()}'),
                                          shrinkWrap: true,
                                          padding: const EdgeInsets.only(left: 30),
                                          physics: const NeverScrollableScrollPhysics(),
                                          itemCount: areaList.length,
                                          itemBuilder: (context, aIndex) {
                                            if (widget.countryCode != 3) {
                                              return areaList.isNotEmpty
                                                  ? ExpansionTile(
                                                      childrenPadding: EdgeInsets.zero,
                                                      collapsedIconColor: Colors.transparent,
                                                      iconColor: Colors.transparent,
                                                      shape: const Border(),
                                                      collapsedShape: const Border(),
                                                      key: Key(aIndex.toString()),
                                                      title: _optionButton(areaList[aIndex]),
                                                    )
                                                  : Container();
                                            } else {
                                              return areaList.isNotEmpty
                                                  ? ExpansionTile(
                                                      key: Key(aIndex.toString()),
                                                      shape: const Border(),
                                                      collapsedShape: const Border(),
                                                      initiallyExpanded: aIndex == selected[2] ||
                                                          areaList[aIndex].areaCode ==
                                                              initialCode[PresetAddressType.area],
                                                      title: _optionButton(areaList[aIndex], index: aIndex),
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
                                                        Padding(
                                                          padding: const EdgeInsets.only(left: 30.0),
                                                          child: ExpansionTile(
                                                            collapsedIconColor: Colors.transparent,
                                                            iconColor: Colors.transparent,
                                                            shape: const Border(),
                                                            collapsedShape: const Border(),
                                                            key: Key('${aIndex}_all'),
                                                            title: _optionButton(areaList[aIndex],
                                                                index: aIndex, all: true),
                                                          ),
                                                        ),
                                                        ListView.builder(
                                                          shrinkWrap: true,
                                                          padding: const EdgeInsets.only(left: 30),
                                                          physics: const NeverScrollableScrollPhysics(),
                                                          itemCount: streetList.length,
                                                          itemBuilder: (context, sIndex) {
                                                            return streetList.isNotEmpty
                                                                ? ExpansionTile(
                                                                    collapsedIconColor: Colors.transparent,
                                                                    iconColor: Colors.transparent,
                                                                    shape: const Border(),
                                                                    collapsedShape: const Border(),
                                                                    key: Key(sIndex.toString()),
                                                                    title: _optionButton(streetList[sIndex]),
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
                      ),
                    );
                  },
                ),
                const SizedBox(
                  height: 80,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  PresetAddressOptionButton _optionButton(PresetAddress address, {int? index, bool all = false}) {
    return PresetAddressOptionButton(
      key: ValueKey(DateTime.now().millisecondsSinceEpoch),
      option: address,
      isSelected: _selectedOptions == address,
      all: all,
      canSelect: (isSelected) => true,
      onPressed: (isSelected, option) async {
        if (isSelected && option != null) {
          if (!all) {
            switch (option.type) {
              case PresetAddressType.country:
              // no country option
              case PresetAddressType.province:
                cityList.clear();
                cityList = await _fetchLocationPreset(
                      PresetAddressType.city,
                      parentCode: address.provinceCode.toString(),
                    ) ??
                    [];
                selected[0] = index ?? -1;
                selected[1] = -1;
                selected[2] = -1;
                break;
              case PresetAddressType.city:
                areaList.clear();
                areaList = await _fetchLocationPreset(
                      PresetAddressType.area,
                      parentCode: address.cityCode.toString(),
                    ) ??
                    [];
                selected[1] = index ?? -1;
                selected[2] = -1;
                break;
              case PresetAddressType.area:
                if (widget.countryCode == 3) {
                  streetList.clear();
                  streetList = await _fetchLocationPreset(
                        PresetAddressType.street,
                        parentCode: address.areaCode.toString(),
                      ) ??
                      [];
                  selected[2] = index ?? -1;
                }
                break;
              case PresetAddressType.street:
              // no need to handle expansion
            }
          }
          setState(() {
            _selectedOptions = option;
          });
        } else {
          setState(() {
            _selectedOptions = null;
          });
        }
      },
    );
  }
}
