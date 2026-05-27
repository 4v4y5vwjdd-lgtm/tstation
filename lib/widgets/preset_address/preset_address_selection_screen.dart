import 'dart:async';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../config/definition.dart';
import '../../enums/preset_address_type.dart';
import '../../exceptions/location_disabled_exception.dart';
import '../../exceptions/location_perm_exception.dart';
import '../../l10n/l10n.dart';
import '../../models/address.dart';
import '../../screens/settings/widget/location_option_button.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/dialog.dart';
import '../../utils/location.dart';
import '../../utils/misc.dart';
import '../../utils/toast.dart';
import '../custom_search_delegate.dart';
import '../layout_box.dart';
import '../toggle_formfield.dart';

// Purpose of the page on submit
enum SubmitType {
  order,
  appLocation,
  /// 首頁「區域」：地區選擇 + 800 米範圍開關，底部按鈕為「搜尋」。
  homeAreaSearch,
}

class PresetAddressSelectionScreen extends StatefulWidget {
  const PresetAddressSelectionScreen({
    super.key,
    required this.countryCode,
    required this.max,
    this.initialValue,
    this.presetList,
    this.onChanged,
    this.onSubmit,
    this.submitType = SubmitType.order,
  });

  final String countryCode;

  /// Maximum amount of selection
  final int max;
  final SubmitType submitType;

  final PresetAddress? initialValue;
  final List<PresetAddress>? presetList;

  final Function(PresetAddress? options)? onChanged;
  final FutureOr<void> Function(
      PresetAddress? options, {
      double radiusMeters,
      })? onSubmit;

  @override
  State<PresetAddressSelectionScreen> createState() => _PresetAddressSelectionScreenState();
}
final _logger = GetIt.instance.get<Logger>();
class _PresetAddressSelectionScreenState extends State<PresetAddressSelectionScreen> {
  PresetAddress? _selectedOption;
  List<PresetAddress> _popularAreaList = [];
  List<PresetAddress> _allList = [];
  PresetAddress? _country;
  List<PresetAddress?> _countries = [];
  bool _isFetching = true;
  final Map<PresetAddressType, List<PresetAddress>> _address = {
    PresetAddressType.province: [],
    PresetAddressType.city: [],
    PresetAddressType.area: [],
    PresetAddressType.street: [],
  };
  final ScrollController _scrollController = ScrollController();
  bool _dealRange800 = false;

  bool get _isHomeAreaSearch => widget.submitType == SubmitType.homeAreaSearch;

  bool get _showsAppLocationHeader =>
      widget.submitType == SubmitType.appLocation ||
          widget.submitType == SubmitType.homeAreaSearch;

  void _onPressed(PresetAddress addr) {
    setState(() {
      if (!(_selectedOption == addr)) {
        _selectedOption = addr;
      } else {
        _selectedOption = _allList.where((e) => e.typeToCode() == _selectedOption?.parentCode()).firstOrNull;
      }
      _onOptionChanged(addr.type.toChildrenType());
    });
  }

  Timer? _debounce;
  final int _debouncetime = 250;

  /// Debounce time used to space out the repeated API call
  Future<void> _onOptionChanged(PresetAddressType? childType) async {
    if (_debounce?.isActive ?? false) _debounce?.cancel();
    _debounce = Timer(Duration(milliseconds: _isFetching ? 0 : _debouncetime), () async {
      if (childType == PresetAddressType.street) {
        _address[PresetAddressType.street] = await fetchLocationPreset(
          PresetAddressType.street,
          parentCode: _selectedOption?.areaCode.toString(),
        ) ??
            [];
      }
      if (_selectedOption != null) {
        _address[PresetAddressType.city] = _allList
            .where(
              (e) => e.parentCode() == _selectedOption!.provinceCode,
        )
            .toList();
        _address[PresetAddressType.area] = _allList
            .where(
              (e) => e.parentCode() == _selectedOption!.cityCode,
        )
            .toList();
      }
      setState(() {});
    });
  }

  /// 当前 App 国家/地区（首页区域搜索默认「全香港」等）。
  PresetAddress? _countryForCurrentApp() {
    for (final country in _countries) {
      if (country != null &&
          country.countryCode.toString() == widget.countryCode) {
        return country;
      }
    }
    return _countries.isNotEmpty ? _countries.first : null;
  }

  Future<bool> update({required String countryCode}) async{
    try{
      final popularFuture =  fetchLocationPreset(
        PresetAddressType.province,
        parentCode: countryCode,
        popular: true,
      );
      if(widget.presetList == null){
        final allListFuture = fetchAllPresets(countryCode: countryCode);
        _allList = await allListFuture ?? [];
      }
      _popularAreaList = await popularFuture ?? [];
      _address[PresetAddressType.province] = _allList.where((e) => e.type == PresetAddressType.province).toList();
      return true;
    }catch(e){
      _logger.e(e.toString());
      return false;
    }
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      final countryFuture = fetchCountry();
      final allListFuture = fetchAllPresets(countryCode: widget.countryCode);
      _countries = await countryFuture ?? [];
      _allList = widget.presetList ?? await allListFuture ?? [];
      _address[PresetAddressType.province] = _allList.where((e) => e.type == PresetAddressType.province).toList();
      _popularAreaList = await fetchLocationPreset(
        PresetAddressType.province,
        parentCode: widget.countryCode,
        popular: true,
      ) ??
          [];

      _country = _countries.firstOrNull;
      // 首页区域搜索：每次默认「全香港」，不读取设置里保存的地区。
      if (_isHomeAreaSearch) {
        _selectedOption = _countryForCurrentApp();
      } else if (AppLocalization.locationMap != null &&
          widget.submitType == SubmitType.appLocation) {
        _selectedOption = _allList
            .where((e) => e.type == PresetAddressType.area)
            .where((e) => e.areaCode.toString() == AppLocalization.locationMap!['area_code'].toString())
            .firstOrNull;
        _selectedOption ??= _allList
            .where((e) => e.type == PresetAddressType.city)
            .where((e) => e.cityCode.toString() == AppLocalization.locationMap!['city_code'].toString())
            .firstOrNull;
        _selectedOption ??= _allList
            .where((e) => e.type == PresetAddressType.province)
            .where((e) => e.provinceCode.toString() == AppLocalization.locationMap!['province_code'].toString())
            .firstOrNull;
        _onOptionChanged(PresetAddressType.street);
        await Future.delayed(const Duration(milliseconds: 500));
        PresetAddress? str = _address[PresetAddressType.street]
            ?.where(
              (e) => e.streetCode.toString() == AppLocalization.locationMap!['street_code'].toString(),
        )
            .firstOrNull;
        if (str != null) {
          _selectedOption = str;
        }
      }
      setState(() {
        if (!_isHomeAreaSearch && widget.initialValue != null) {
          _selectedOption = widget.initialValue;
          _onOptionChanged(_selectedOption!.type.toChildrenType());
        }
        _isFetching = false;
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
                  onTap: () async {
                    context.loaderOverlay.show();
                    if (!context.mounted) return;
                    context.loaderOverlay.hide();
                    await showSearch(
                      context: context,
                      delegate: CustomSearchDelegate(
                        hintText: L10n.of(context)!.searchArea,
                        onPressed: (addr) async {
                          setState(() {
                            _selectedOption = addr;
                          });
                          _onOptionChanged(_selectedOption!.type.toChildrenType());
                          widget.onChanged?.call(_selectedOption);
                          closeKeyboard();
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
        floatingActionButton: Container(
          margin: const EdgeInsets.only(bottom: 30),
          width: 300,
          child: FloatingActionButton.extended(
            onPressed: () async {
              if (widget.onSubmit != null) {
                await widget.onSubmit?.call(
                  _selectedOption,
                  radiusMeters: _dealRange800 ? 800.0 : 0.0,
                );
              } else {
                widget.onChanged?.call(_selectedOption);
                Navigator.of(context).pop();
              }
            },
            label: Text(
              _isHomeAreaSearch
                  ? L10n.of(context)!.search
                  : L10n.of(context)!.confirm,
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
            controller: _scrollController,
            child: _isFetching
                ? Container()
                : Padding(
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
                          crossAxisAlignment: CrossAxisAlignment.center,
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
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.5,
                              child: Text(
                                _showsAppLocationHeader
                                    ? '${L10n.of(context)!.currentSelection}: ${_selectedOption != null ? _selectedOption!.name.get(AppLocalization.currentLocale!) : L10n.of(context)!.all2 + _country!.name.get(AppLocalization.currentLocale!)}'
                                    : '${L10n.of(context)!.currentSelection}: ${_selectedOption != null ? _selectedOption!.name.get(AppLocalization.currentLocale!) : '無'}',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColor.title,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 2,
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
                                _onOptionChanged(_selectedOption!.type.toChildrenType());
                              });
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
                                L10n.of(context)!.useCurrentLocation,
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
                              if (_showsAppLocationHeader) SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    ..._countries.map((country) {
                                      return Container(
                                        margin: const EdgeInsets.only(right: 8, bottom: 5),
                                        height: 35.0,
                                        child: LocationOptionButton(
                                          option: country!,
                                          onPressed: (country) async{
                                            if(_isFetching || country == _selectedOption)return;
                                            setState(() {
                                              _isFetching =true;
                                            });
                                            context.loaderOverlay.show();
                                            final success = await update(countryCode: country.countryCode.toString());
                                            if(context.mounted){
                                              context.loaderOverlay.hide();
                                              setState(() {
                                                _isFetching = false;
                                                if(success){
                                                  _selectedOption = country;
                                                  _onOptionChanged(_selectedOption?.type.toChildrenType());
                                                }
                                              });
                                            }
                                          },
                                          selected: _selectedOption == country,
                                        ),
                                      );
                                    }),
                                  ],
                                ),
                              ),
                              /*Container(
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
                                      ),*/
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
                                          selected: _selectedOption?.provinceCode == province.provinceCode,
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                              if (_selectedOption != null && _address[PresetAddressType.city]!.isNotEmpty) ...[
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 5.0),
                                  child: Text(
                                    '相關城市',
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
                                      for (var city in _address[PresetAddressType.city]!)
                                        Container(
                                          margin: const EdgeInsets.only(right: 5),
                                          height: 35.0,
                                          child: LocationOptionButton(
                                            option: city,
                                            onPressed: _onPressed,
                                            selected: _selectedOption?.cityCode == city.cityCode,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                              if ([PresetAddressType.city, PresetAddressType.area, PresetAddressType.street].contains(_selectedOption?.type) &&
                                  _address[PresetAddressType.area]!.isNotEmpty) ...[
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
                                      for (var area in _address[PresetAddressType.area]!)
                                        Container(
                                          margin: const EdgeInsets.only(right: 5),
                                          height: 35.0,
                                          child: LocationOptionButton(
                                            option: area,
                                            onPressed: _onPressed,
                                            selected: _selectedOption?.areaCode == area.areaCode,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                              if ((_selectedOption?.type == PresetAddressType.area || _selectedOption?.type == PresetAddressType.street) &&
                                  _address[PresetAddressType.street]!.isNotEmpty) ...[
                                Padding(
                                  padding: const EdgeInsets.symmetric(vertical: 5.0),
                                  child: Text(
                                    '相關街道',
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
                                      for (var street in _address[PresetAddressType.street]!)
                                        Container(
                                          margin: const EdgeInsets.only(right: 5),
                                          height: 35.0,
                                          child: LocationOptionButton(
                                            option: street,
                                            onPressed: _onPressed,
                                            selected: _selectedOption?.streetCode == street.streetCode,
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
                          for (PresetAddress province in _address[PresetAddressType.province] ?? [])
                            GestureDetector(
                              onTap: () {
                                _onPressed(province);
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
                                            province.name.get(AppLocalization.currentLocale!),
                                            style: const TextStyle(
                                              fontSize: 14,
                                            ),
                                          ),
                                          if (_selectedOption?.provinceCode == province.provinceCode)
                                            Icon(
                                              Symbols.check,
                                              color: AppColor.primary,
                                              size: 20,
                                            )
                                        ],
                                      ),
                                    ),
                                    Divider(
                                      color: _address[PresetAddressType.province]!.last != province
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
                  ),
                  if (_isHomeAreaSearch) ...[
                    const SizedBox(height: 20),
                    LayoutBox(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
                        child: ToggleFormField(
                          title: Text.rich(
                            TextSpan(
                              children: [
                                TextSpan(
                                  text: L10n.of(context)!.specifyRange,
                                  style: const TextStyle(fontSize: 15),
                                ),
                                TextSpan(
                                  text:
                                  '\n${L10n.of(context)!.mapRangeSearch}',
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          initialValue: _dealRange800,
                          onChanged: (value) {
                            setState(() => _dealRange800 = value ?? false);
                          },
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
