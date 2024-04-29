import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../config/definition.dart';
import '../../enums/preset_address_type.dart';
import '../../l10n/l10n.dart';
import '../../models/address.dart';

import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/location.dart';
import '../../utils/misc.dart';
import '../custom_search_delegate.dart';
import 'component/preset_address_option_button.dart';

class PresetAddressSelectionScreen extends StatefulWidget {
  const PresetAddressSelectionScreen({
    super.key,
    required this.countryCode,
    required this.max,
    this.initialValue,
    this.presetList,
    this.onChanged,
  });

  final int countryCode;

  /// Maximum amount of selection
  final int max;

  final PresetAddress? initialValue;
  final List<PresetAddress>? presetList;

  final Function(PresetAddress? options)? onChanged;

  @override
  State<PresetAddressSelectionScreen> createState() => _PresetAddressSelectionScreenState();
}

class _PresetAddressSelectionScreenState extends State<PresetAddressSelectionScreen> {
  PresetAddress? _selectedOption;
  List<PresetAddress> provinceList = [];
  List<PresetAddress> cityList = [];
  List<PresetAddress> areaList = [];
  List<PresetAddress> streetList = [];
  List<PresetAddress> allList = [];
  // Expanded tile index: -1 -> all closed
  List<int> selected = [-1, -1, -1];
  Map<PresetAddressType, int> initialCode = {
    PresetAddressType.province: -1,
    PresetAddressType.city: -1,
    PresetAddressType.area: -1,
  };
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      CustomSearchDelegate.searchList =
          widget.presetList ?? await fetchAllPresets(countryCode: AppLocalization.currentCountryCode) ?? [];
      allList = CustomSearchDelegate.searchList;
      provinceList = allList.where((e) => e.type == PresetAddressType.province).toList();
      if (widget.initialValue != null) {
        cityList = allList
            .where((e) => e.type == PresetAddressType.city)
            .where((e) => e.provinceCode == widget.initialValue!.provinceCode)
            .toList();
        initialCode[PresetAddressType.province] = widget.initialValue!.provinceCode!;
        PresetAddressType type = widget.initialValue!.type;
        if (type == PresetAddressType.city || type == PresetAddressType.area || type == PresetAddressType.street) {
          areaList = allList
              .where((e) => e.type == PresetAddressType.area)
              .where((e) => e.cityCode == widget.initialValue!.cityCode)
              .toList();
          initialCode[PresetAddressType.city] = widget.initialValue!.cityCode!;
          if (type == PresetAddressType.area || type == PresetAddressType.street) {
            streetList = allList
                .where((e) => e.type == PresetAddressType.street)
                .where((e) => e.areaCode == widget.initialValue!.areaCode)
                .toList();
            initialCode[PresetAddressType.area] = widget.initialValue!.areaCode!;
          }
        }
      }
      setState(() {
        _selectedOption = widget.initialValue;
      });
      if (mounted) context.loaderOverlay.hide();
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      onWillPop: () async {
        widget.onChanged?.call(_selectedOption);
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primary,
          elevation: 0.0,
          leadingWidth: 0,
          automaticallyImplyLeading: false,
          leading: Container(),
          title: Row(
            children: [
              TextButton(
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding: EdgeInsets.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                onPressed: () {
                  widget.onChanged?.call(_selectedOption);
                  Navigator.of(context).pop();
                },
                child: const Icon(
                  Icons.arrow_back_ios,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              const SizedBox(
                width: 15,
              ),
              SizedBox(
                width: MediaQuery.of(context).size.width * 0.78,
                child: TextFormField(
                  keyboardType: TextInputType.none,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  controller: _controller,
                  onTap: () async {
                    await showSearch(
                      context: context,
                      delegate: CustomSearchDelegate(
                        hintText: L10n.of(context)!.searchArea,
                        onPressed: (addr) async {
                          setState(() {
                            _selectedOption = addr;
                          });
                          widget.onChanged?.call(_selectedOption);
                          closeKeyboard();
                          Navigator.of(context).pop();
                          Navigator.of(context).pushReplacement(
                            MaterialPageRoute(
                              builder: (context) => PresetAddressSelectionScreen(
                                presetList: allList,
                                countryCode: int.tryParse(AppLocalization.currentCountryCode!)!,
                                max: 1,
                                initialValue: _selectedOption,
                                onChanged: (options) {
                                  widget.onChanged?.call(options);
                                },
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                  autofocus: false,
                  decoration: InputDecoration(
                    fillColor: Colors.white,
                    filled: true,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      vertical: 8.0,
                      horizontal: 15.0,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20.0),
                    ),
                    hintText: L10n.of(context)!.searchArea,
                    hintStyle: TextStyle(
                      color: AppColor.paragraph,
                    ),
                  ),
                  style: const TextStyle(fontSize: 15.0),
                ),
              ),
            ],
          ),
          centerTitle: true,
        ),
        floatingActionButton: Container(
          margin: const EdgeInsets.only(bottom: 30),
          width: 300,
          child: FloatingActionButton.extended(
            onPressed: () {
              widget.onChanged?.call(_selectedOption);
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
                            cityList = allList
                                .where((e) => e.type == PresetAddressType.city)
                                .where((e) => e.provinceCode == provinceList[pIndex].provinceCode)
                                .toList();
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
                                          areaList = allList
                                              .where((e) => e.type == PresetAddressType.area)
                                              .where((e) => e.cityCode == cityList[cIndex].cityCode)
                                              .toList();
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
                                                          streetList = allList
                                                              .where((e) => e.type == PresetAddressType.street)
                                                              .where((e) => e.areaCode == areaList[aIndex].areaCode)
                                                              .toList();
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
      isSelected: _selectedOption == address,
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
                cityList = allList
                    .where((e) => e.type == PresetAddressType.city)
                    .where((e) => e.provinceCode == address.provinceCode)
                    .toList();
                selected[0] = index ?? -1;
                selected[1] = -1;
                selected[2] = -1;
                break;
              case PresetAddressType.city:
                areaList.clear();
                areaList = allList
                    .where((e) => e.type == PresetAddressType.area)
                    .where((e) => e.cityCode == address.cityCode)
                    .toList();
                selected[1] = index ?? -1;
                selected[2] = -1;
                break;
              case PresetAddressType.area:
                if (widget.countryCode == 3) {
                  streetList.clear();
                  streetList = allList
                      .where((e) => e.type == PresetAddressType.street)
                      .where((e) => e.areaCode == address.areaCode)
                      .toList();
                  selected[2] = index ?? -1;
                }
                break;
              case PresetAddressType.street:
              // no need to handle expansion
            }
          }
          setState(() {
            _selectedOption = option;
          });
        } else {
          setState(() {
            _selectedOption = null;
          });
        }
      },
    );
  }
}
