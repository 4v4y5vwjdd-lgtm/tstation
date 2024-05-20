import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../config/definition.dart';
import '../../enums/preset_address_type.dart';
import '../../exceptions/location_disabled_exception.dart';
import '../../exceptions/location_perm_exception.dart';
import '../../l10n/l10n.dart';
import '../../models/address.dart';
import '../../services/local_storage.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/dialog.dart';
import '../../utils/location.dart';
import '../../utils/toast.dart';
import '../../widgets/custom_search_delegate.dart';
import '../../widgets/layout_box.dart';
import '../../widgets/navigation.dart';
import 'widget/location_option_button.dart';

class LocationScreen extends StatefulWidget {
  const LocationScreen({super.key});

  @override
  State<LocationScreen> createState() => _LocationScreenState();
}

class _LocationScreenState extends State<LocationScreen> {
  List<PresetAddress> _popularAreaList = [];
  List<PresetAddress> _provinceList = [];
  List<PresetAddress> _allList = [];
  List<PresetAddress> _relatedList = [];
  PresetAddress? _selectedOption;
  PresetAddress? _country;
  bool _isFetching = true;
  LocalStorage lstorage = GetIt.instance.get<LocalStorage>();
  final TextEditingController _controller = TextEditingController();

  final bodyKey = GlobalKey();
  final floatingButtonKey = GlobalKey();
  bool covered = false;

  final ScrollController _scrollController = ScrollController();

  void _onPressed(PresetAddress value) {
    setState(() {
      if (!(_selectedOption == value)) {
        _selectedOption = value;
      } else {
        _selectedOption = _allList.where((e) => e.typeToCode() == _selectedOption?.parentCode()).firstOrNull;
      }
      _onOptionChanged();
    });
  }

  Timer? _debounce;
  final int _debouncetime = 250;

  void _onOptionChanged() async {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(Duration(milliseconds: _debouncetime), () async {
      if (_selectedOption != null) {
        _relatedList =
            await fetchLocationPreset(PresetAddressType.city, parentCode: _selectedOption!.provinceCode.toString()) ??
                [];
      } else {
        _relatedList = [];
      }
      setState(() {});
    });
  }

  @override
  void initState() {
    context.loaderOverlay.show();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _popularAreaList = await fetchLocationPreset(
            PresetAddressType.province,
            popular: true,
          ) ??
          [];
      _allList = await fetchLocationPreset(
            PresetAddressType.province,
          ) ??
          []
        ..addAll(await fetchLocationPreset(PresetAddressType.city) ?? []);
      _country = (await fetchLocationPreset(PresetAddressType.country) ?? [])
          .where((e) => e.countryCode.toString() == AppLocalization.currentCountryCode)
          .firstOrNull;
      _provinceList = _allList.where((e) => e.type == PresetAddressType.province).toList();
      if (AppLocalization.locationMap != null) {
        _selectedOption = _allList
            .where((e) => e.type == PresetAddressType.city)
            .where((e) => e.cityCode.toString() == AppLocalization.locationMap!['city_code'].toString())
            .firstOrNull;
        _selectedOption ??= _allList
            .where((e) => e.type == PresetAddressType.province)
            .where((e) => e.provinceCode.toString() == AppLocalization.locationMap!['province_code'].toString())
            .firstOrNull;
        _onOptionChanged();
      }
      _isFetching = false;
      setState(() {});
      if (mounted) context.loaderOverlay.hide();
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
                      type: PresetAddressType.city,
                      hintText: L10n.of(context)!.searchArea,
                      onPressed: (addr) {
                        setState(() {
                          _selectedOption = addr;
                          _onOptionChanged();
                        });
                        Navigator.of(context).pop();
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
      body: _isFetching
          ? Container()
          : Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: MediaQuery.of(context).size.height,
                  width: MediaQuery.of(context).size.width,
                  child: ScrollConfiguration(
                    behavior: DisableScrollGlow(),
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 90),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(bottom: 8.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(bottom: 1.0),
                                        child: Icon(
                                          fill: 1,
                                          Symbols.location_on,
                                          color: AppColor.primary,
                                          size: 16,
                                        ),
                                      ),
                                      const SizedBox(
                                        width: 3,
                                      ),
                                      Text(
                                        '${L10n.of(context)!.currentSelection}: ${_selectedOption != null ? _selectedOption!.name.get(AppLocalization.currentLocale!) : L10n.of(context)!.all2 + _country!.name.get(AppLocalization.currentLocale!)}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColor.title,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                  TextButton(
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      minimumSize: Size.zero,
                                    ),
                                    onPressed: () async {
                                      context.loaderOverlay.show();
                                      await PresetAddress.currentLocation().then((addr) {
                                        setState(() {
                                          _selectedOption = addr;
                                        });
                                        _onOptionChanged();
                                        context.loaderOverlay.hide();
                                      }).onError((error, stackTrace) {
                                        context.loaderOverlay.hide();
                                        if (error is LocationDisabledException) {
                                          locationServiceDisabledDialog(context);
                                        }
                                        if (error is LocationPermException) {
                                          AppToast.alert(L10n.of(context)!.locationDenied);
                                        }
                                      });
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 1.0),
                                          child: Icon(
                                            Symbols.gps_fixed,
                                            color: AppColor.secondary,
                                            size: 16,
                                          ),
                                        ),
                                        const SizedBox(
                                          width: 3,
                                        ),
                                        Text(
                                          '使用目前定位',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w600,
                                            color: AppColor.secondary,
                                          ),
                                        )
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                            LayoutBox(
                              child: Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Row(
                                  children: [
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          margin: const EdgeInsets.only(bottom: 5),
                                          height: 35.0,
                                          child: LocationOptionButton(
                                            option: _country!,
                                            onPressed: (addr) {
                                              setState(() {
                                                _selectedOption = null;
                                              });
                                            },
                                            selected: _selectedOption == null,
                                          ),
                                        ),
                                        Padding(
                                          padding: const EdgeInsets.only(bottom: 5.0),
                                          child: Text(
                                            L10n.of(context)!.popularArea,
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: AppColor.title,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: MediaQuery.of(context).size.width * 0.866,
                                          child: Wrap(
                                            children: [
                                              for (var province in _popularAreaList)
                                                Container(
                                                  margin: const EdgeInsets.only(right: 5),
                                                  height: 35.0,
                                                  child: LocationOptionButton(
                                                    option: province,
                                                    onPressed: _onPressed,
                                                    selected: _selectedOption == province ||
                                                        _selectedOption?.provinceCode == province.provinceCode,
                                                  ),
                                                ),
                                            ],
                                          ),
                                        ),
                                        if (_relatedList.isNotEmpty) ...[
                                          Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 5.0),
                                            child: Text(
                                              '相關地區',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: AppColor.title,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: MediaQuery.of(context).size.width * 0.866,
                                            child: Wrap(
                                              children: [
                                                for (var city in _relatedList)
                                                  Container(
                                                    margin: const EdgeInsets.only(right: 5),
                                                    height: 35.0,
                                                    child: LocationOptionButton(
                                                      option: city,
                                                      onPressed: _onPressed,
                                                      selected: _selectedOption == city,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(
                              height: 20,
                            ),
                            LayoutBox(
                              key: bodyKey,
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 12.0, left: 2),
                                      child: Text(
                                        '所有地區',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: AppColor.title,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    for (var p in _provinceList)
                                      GestureDetector(
                                        onTap: () {
                                          _onPressed(p);
                                          if (_selectedOption != null) {
                                            setState(() {
                                              _scrollController.animateTo(
                                                _scrollController.position.minScrollExtent,
                                                curve: Curves.easeOut,
                                                duration: const Duration(milliseconds: 500),
                                              );
                                            });
                                          }
                                        },
                                        child: Container(
                                          color: Colors.transparent,
                                          height: 40,
                                          child: Column(
                                            children: [
                                              Padding(
                                                padding: const EdgeInsets.symmetric(horizontal: 3.0),
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Text(
                                                      p.name.get(AppLocalization.currentLocale!),
                                                      style: const TextStyle(
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                    if (_selectedOption == p)
                                                      Icon(
                                                        Symbols.check,
                                                        color: AppColor.primary,
                                                        size: 20,
                                                      )
                                                  ],
                                                ),
                                              ),
                                              Divider(
                                                color: _provinceList.last != p
                                                    ? AppColor.paragraph.withOpacity(0.5)
                                                    : Colors.transparent,
                                              )
                                            ],
                                          ),
                                        ),
                                      )
                                  ],
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Positioned(
                  key: floatingButtonKey,
                  bottom: 20,
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.8,
                    child: FloatingActionButton.extended(
                      // Disable scaling animation
                      heroTag: null,
                      elevation: 0,
                      highlightElevation: 0,
                      backgroundColor: AppColor.primary.withOpacity(0.7),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                      label: Text(
                        L10n.of(context)!.confirm,
                        style: const TextStyle(color: Colors.white),
                      ),
                      onPressed: () async {
                        if (_selectedOption != null) {
                          lstorage.write(key: 'location', value: jsonEncode(_selectedOption!.toJson()));
                          lstorage.write(key: 'country', value: _selectedOption!.countryCode.toString());
                          AppLocalization.currentCountryCode = _selectedOption!.countryCode.toString();
                          AppLocalization.locationMap = _selectedOption!.toJson();
                        } else {
                          if (await lstorage.read(key: 'location') != null) {
                            lstorage.delete(key: 'location');
                          }
                          AppLocalization.locationMap = null;
                          if (!context.mounted) return;
                        }
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) => const DealAppLayout(index: 0),
                          ),
                          (route) => false,
                        );
                      },
                    ),
                  ),
                )
              ],
            ),
    );
  }
}
