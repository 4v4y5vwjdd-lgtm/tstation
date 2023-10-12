import 'package:flutter/material.dart';
import '../../../../services/google_map_api.dart';
import '../../../../widgets/preset_address/preset_province_dropdown.dart';
import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../models/address.dart';
import '../../../models/optional.dart';
import '../../../models/order_address.dart';
import '../../../styles/color.dart';
import '../../../utils/toast.dart' as toast;
import '../../../widgets/toggle_formfield.dart';
import '../map_address_select_screen.dart';
import '../models/new_order.dart';

import 'titled_form_field.dart';

class AddressSelectionButton extends StatefulWidget {
  final NewOrder order;
  final void Function(NewOrder order)? onChanged;
  final bool initMapAddress;
  final BuildContext context;
  const AddressSelectionButton({
    super.key,
    required this.order,
    this.onChanged,
    required this.context,
    required this.initMapAddress,
  });

  @override
  State<AddressSelectionButton> createState() => _AddressSelectionButtonState();
}

class _AddressSelectionButtonState extends State<AddressSelectionButton> {
  final TextEditingController _locationController = TextEditingController();
  bool _showCityDropDown = false;
  Address? _selectedAddress;

  NewOrder _getOrder() {
    return widget.order.copyWith(
      address: Optional(_selectedAddress),
    );
  }

  @override
  void initState() {
    _selectedAddress = widget.order.address;
    _locationController.text = _getOrder().address?.name.get(
              AppLocalization.currentLocale(widget.context),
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
    final word = L10n.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Text(word!.chooseLocation),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: OutlinedButton(
                  style: const ButtonStyle(
                    side: MaterialStatePropertyAll(BorderSide(color: AppColor.primary)),
                  ),
                  onPressed: () {
                    setState(() {
                      _selectedAddress = null;
                      _locationController.text = word.anyLocation;
                      print(_getOrder());
                      widget.onChanged?.call(_getOrder());

                      _showCityDropDown = false;
                    });
                  },
                  child: Text(
                    word.anyLocation,
                    style: const TextStyle(fontSize: 14.0),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: OutlinedButton(
                  style: const ButtonStyle(
                    side: MaterialStatePropertyAll(BorderSide(color: AppColor.primary)),
                  ),
                  onPressed: () {
                    setState(() {
                      _locationController.text = '';
                      _showCityDropDown = true;
                    });
                  },
                  child: Text(
                    word.region,
                    style: const TextStyle(fontSize: 14.0),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: OutlinedButton.icon(
                  style: const ButtonStyle(
                    side: MaterialStatePropertyAll(BorderSide(color: AppColor.primary)),
                  ),
                  onPressed: () {
                    setState(() {
                      _locationController.text = '';
                      _showCityDropDown = false;
                    });

                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) {
                          return MapAddressSelectScreen(
                            order: _getOrder(),
                            onClosed: (order) {
                              setState(() {
                                _selectedAddress = order.address;
                                _locationController.text = order.address!.name;
                                widget.onChanged?.call(_getOrder());
                              });
                            },
                          );
                        },
                      ),
                    );
                  },
                  icon: const Icon(
                    Icons.search,
                    size: 18,
                  ),
                  label: Text(
                    word.mapSearch,
                    style: const TextStyle(fontSize: 14.0),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (_showCityDropDown)
          SizedBox(
            height: 60.0,
            child: PresetProvinceDropdown(
              max: 1,
              exitOnMax: true,
              showCount: false,
              forgetOnExit: true,
              onChanged: (address) {
                textSearch(address.first.name).then((addresses) {
                  if (addresses.isEmpty) {
                    toast.warn(word.addressNotFound);
                    return;
                  }

                  setState(() {
                    _selectedAddress = address.first.copyWith(
                      countryId: const Optional(null),
                      provinceId: const Optional(null),
                      regionId: const Optional(null),
                    );

                    _locationController.text = _selectedAddress!.name;
                    widget.onChanged?.call(_getOrder());
                  });
                }).onError((error, stackTrace) {
                  toast.warn(word.addressNotFound);
                });
              },
            ),
          ),
        TitledTextFormField(
          title: Text(word.selectedLocation),
          field: TextFormField(
            style: const TextStyle(
              color: AppColor.primary,
              fontSize: 14,
            ),
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              errorBorder: const UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.red),
              ),
              hintText: word.locNotYetSelected,
              hintStyle: const TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
            readOnly: true,
            enabled: true,
            controller: _locationController,
            validator: (value) => value == '' ? word.required : null,
          ),
          spacing: 0.0,
          padding: const EdgeInsets.symmetric(vertical: 8.0),
        ),
        if (_selectedAddress.runtimeType == MapAddress ||
            (_selectedAddress.runtimeType == OrderAddress && (_selectedAddress as OrderAddress).placeId != null))
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: ToggleFormField(
              title: Text.rich(
                TextSpan(children: [
                  TextSpan(text: word.specifyRange),
                  TextSpan(
                    text: '\n${word.mapRange800}',
                    style: const TextStyle(color: AppColor.hint, fontSize: 11),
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
                  print(_getOrder());
                });
              },
            ),
          ),
      ],
    );
  }
}
