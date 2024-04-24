import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';
import '../../../exceptions/google_map_api_disabled_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../main.dart';
import '../../../models/address.dart';
import '../../../models/optional.dart';
import '../../../models/order_address.dart';
import '../../../services/google_map_api.dart';
import '../../../styles/color.dart';
import '../../../utils/toast.dart';
import '../../../widgets/preset_address/preset_address_selection_screen.dart';
import '../../../widgets/toggle_formfield.dart';
import '../models/new_order.dart';

import 'map/map_address_select_screen.dart';
import 'titled_form_field.dart';

class AddressSelectionButton extends StatefulWidget {
  final NewOrder order;
  final void Function(NewOrder order)? onChanged;
  final BuildContext context;
  const AddressSelectionButton({
    super.key,
    required this.context,
    required this.order,
    this.onChanged,
  });

  @override
  State<AddressSelectionButton> createState() => _AddressSelectionButtonState();
}

class _AddressSelectionButtonState extends State<AddressSelectionButton> {
  final TextEditingController _locationController = TextEditingController();
  Address? _selectedAddress;
  bool isAny = false;
  bool isPresetAddress = false;
  bool isMapAddress = false;
  LatLng? mapAddressCoordinate;

  NewOrder _getOrder() {
    return widget.order.copyWith(
      address: Optional(_selectedAddress),
    );
  }

  PresetAddress? _initialValue() {
    if (_selectedAddress != null && _selectedAddress is PresetAddress) {
      return _selectedAddress as PresetAddress;
    } else if (widget.order.address != null && widget.order.address is OrderAddress) {
      OrderAddress orderAddress = widget.order.address as OrderAddress;
      if (orderAddress.googleMapId == null) {
        return orderAddress.toPresetAddress();
      }
    }
    return null;
  }

  @override
  void initState() {
    _selectedAddress = widget.order.address;
    if (widget.order.address != null) {
      final orderAddress = widget.order.address as OrderAddress;
      final latitude = orderAddress.latitude;
      final longitude = orderAddress.longitude;

      if (latitude != null && longitude != null) {
        mapAddressCoordinate = LatLng.fromJson([latitude, longitude]);
      }
    }

    if (_selectedAddress == null) {
      isAny = true;
    } else {
      final selectedAddress = _selectedAddress as OrderAddress;
      final hasAddressDetails = selectedAddress.streetCode != null ||
          selectedAddress.areaCode != null ||
          selectedAddress.cityCode != null ||
          selectedAddress.provinceCode != null;

      if (hasAddressDetails && selectedAddress.googleMapId == null) {
        isPresetAddress = true;
      } else if (selectedAddress.googleMapId != null) {
        isMapAddress = true;
      }
    }
    _locationController.text = _getOrder().address?.name.get(
              AppLocalization.currentLocale,
            ) ??
        '';
    super.initState();
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(
            L10n.of(context)!.location,
            style: TextStyle(
              fontSize: 15,
              color: AppColor.title,
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: isAny ? AppColor.primary : Colors.transparent,
                    side: BorderSide(color: AppColor.primary),
                    splashFactory: NoSplash.splashFactory,
                  ),
                  onPressed: () {
                    setState(() {
                      isAny = !isAny;
                      isPresetAddress = false;
                      isMapAddress = false;

                      _selectedAddress = null;
                      _locationController.text = isAny ? L10n.of(context)!.anyLocation : '';
                      widget.onChanged?.call(_getOrder());
                    });
                  },
                  child: Text(
                    L10n.of(context)!.anyLocation,
                    style: TextStyle(
                      color: isAny ? Colors.white : AppColor.primary,
                      fontSize: 13.0,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: isPresetAddress ? AppColor.primary : Colors.transparent,
                    side: BorderSide(color: AppColor.primary),
                    splashFactory: NoSplash.splashFactory,
                  ),
                  onPressed: () {
                    setState(() {
                      isAny = false;
                      isPresetAddress = true;
                      isMapAddress = false;

                      _locationController.text = '';
                    });
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => PresetAddressSelectionScreen(
                          countryCode: int.tryParse(AppLocalization.currentCountryCode!)!,
                          max: 1,
                          initialValue: _initialValue(),
                          onChanged: (options) {
                            if (options == null) {
                              return;
                            }
                            textSearch(options.name.get(AppLocalization.currentLocale!)).then((addresses) {
                              double lat = addresses.first.latitude;
                              double lng = addresses.first.longitude;
                              setState(() {
                                _selectedAddress = options.copyWith(
                                  latitude: Optional(lat),
                                  longitude: Optional(lng),
                                );

                                _locationController.text = _selectedAddress!.name.get(AppLocalization.currentLocale!);
                                widget.onChanged?.call(_getOrder());
                              });
                            }).onError((error, stackTrace) {
                              if (error.runtimeType is GoogleMapApiDisabledException) {
                                AppToast.alert(L10n.of(context)!.googleServiceException);
                                return;
                              }
                              print(error);
                              print(stackTrace);
                              AppToast.warn(L10n.of(navigatorKey.currentContext!)!.addressNotFound);
                            });
                          },
                        ),
                      ),
                    );
                  },
                  child: Text(
                    L10n.of(context)!.region,
                    style: TextStyle(
                      color: isPresetAddress ? Colors.white : AppColor.primary,
                      fontSize: 13.0,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    backgroundColor: isMapAddress ? AppColor.primary : Colors.transparent,
                    side: BorderSide(color: AppColor.primary),
                    splashFactory: NoSplash.splashFactory,
                  ),
                  onPressed: () {
                    setState(() {
                      _locationController.text = '';
                      _selectedAddress = null;
                    });
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) {
                          return MapAddressSelectScreen(
                            order: _getOrder(),
                            initialValue: mapAddressCoordinate,
                            onClosed: (order) {
                              setState(() {
                                _selectedAddress = order.address;
                                _locationController.text = order.address?.name ?? '';
                                widget.onChanged?.call(_getOrder());

                                isAny = false;
                                isPresetAddress = false;
                                isMapAddress = _selectedAddress != null;
                              });
                            },
                          );
                        },
                      ),
                    );
                  },
                  child: Text(
                    L10n.of(context)!.mapSearch,
                    style: TextStyle(
                      color: isMapAddress ? Colors.white : AppColor.primary,
                      fontSize: 13.0,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (!isAny) ...[
          TitledTextFormField(
            title: Text(L10n.of(context)!.selectedLocation),
            field: TextFormField(
              style: TextStyle(
                color: AppColor.primary,
                fontSize: 14,
              ),
              autovalidateMode: AutovalidateMode.onUserInteraction,
              decoration: InputDecoration(
                isDense: true,
                border: InputBorder.none,
                errorBorder: const UnderlineInputBorder(
                  borderSide: BorderSide(color: Colors.red),
                ),
                hintText: L10n.of(context)!.locNotYetSelected,
                hintStyle: const TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),
              readOnly: true,
              enabled: true,
              controller: _locationController,
              validator: (value) => value == '' ? L10n.of(context)!.required : null,
            ),
            spacing: 0.0,
            padding: const EdgeInsets.symmetric(vertical: 8.0),
          ),
        ] else ...[
          const SizedBox(
            height: 10,
          ),
        ],
        if (_selectedAddress.runtimeType == MapAddress ||
            (_selectedAddress.runtimeType == OrderAddress && (_selectedAddress as OrderAddress).googleMapId != null))
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: ToggleFormField(
              title: Text.rich(
                TextSpan(children: [
                  TextSpan(text: L10n.of(context)!.specifyRange),
                  TextSpan(
                    text: '\n${L10n.of(context)!.mapRange800}',
                    style: TextStyle(color: AppColor.paragraph, fontSize: 11),
                  ),
                ]),
              ),
              initialValue: _selectedAddress.runtimeType == OrderAddress
                  ? ((_selectedAddress as OrderAddress).radius != 0)
                  : ((_selectedAddress as MapAddress).radius != 0),
              onChanged: (value) {
                setState(() {
                  _selectedAddress = _selectedAddress.runtimeType == OrderAddress
                      ? (_selectedAddress as OrderAddress).copyWith(radius: value! ? 800 : 0)
                      : (_selectedAddress as MapAddress).copyWith(radius: value! ? 800 : 0);
                  widget.onChanged?.call(_getOrder());
                });
              },
            ),
          ),
      ],
    );
  }
}
