import 'package:flutter/material.dart';

import '../../../../services/google_map_api.dart';
import '../../../../widgets/preset_address/preset_province_dropdown.dart';
import '../../../models/address.dart';
import '../../../models/optional.dart';
import '../../../styles/color.dart';
import '../../../utils/toast.dart' as toast;
import '../../../widgets/toggle_formfield.dart';
import '../map_address_select_screen.dart';
import '../models/new_order.dart';

import 'titled_form_field.dart';

class AddressSelectionForm extends StatefulWidget {
  const AddressSelectionForm({
    super.key,
    required this.order,
    this.initialValue,
    this.onChanged,
  });

  final NewOrder order;
  final Optional<Address>? initialValue;
  final void Function(NewOrder order)? onChanged;

  @override
  State<AddressSelectionForm> createState() => _AddressSelectionFormState();
}

class _AddressSelectionFormState extends State<AddressSelectionForm> {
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
    _selectedAddress = widget.initialValue?.value;

    if (widget.initialValue != null) {
      if (_selectedAddress == null) {
        _locationController.text = '任何地方';
      } else {
        _locationController.text = _selectedAddress!.name;
      }
    }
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
        const Padding(
          padding: EdgeInsets.only(top: 8.0),
          child: Text('選擇任務地區或搜尋地點'),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: OutlinedButton(
                  style: const ButtonStyle(
                    side: MaterialStatePropertyAll(
                        BorderSide(color: AppColor.primary)),
                  ),
                  onPressed: () {
                    setState(() {
                      _selectedAddress = null;
                      _locationController.text = '任何地方';
                      widget.onChanged?.call(_getOrder());

                      _showCityDropDown = false;
                    });
                  },
                  child: const Text(
                    '任何地方',
                    style: TextStyle(fontSize: 14.0),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: OutlinedButton(
                  style: const ButtonStyle(
                    side: MaterialStatePropertyAll(
                        BorderSide(color: AppColor.primary)),
                  ),
                  onPressed: () {
                    setState(() {
                      _locationController.text = '';
                      _showCityDropDown = true;
                    });
                  },
                  child: const Text(
                    '分區',
                    style: TextStyle(fontSize: 14.0),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(2.0),
                child: OutlinedButton.icon(
                  style: const ButtonStyle(
                    side: MaterialStatePropertyAll(
                        BorderSide(color: AppColor.primary)),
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
                              if (order.address == null) return;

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
                  label: const Text(
                    '地圖搜尋',
                    style: TextStyle(fontSize: 14.0),
                  ),
                ),
              ),
            ),
            // Expanded(
            //   child: Padding(
            //     padding: const EdgeInsets.all(2.0),
            //     child: OutlinedButton.icon(
            //       style: const ButtonStyle(
            //         side: MaterialStatePropertyAll(
            //             BorderSide(color: AppColor.primary)),
            //       ),
            //       onPressed: () => _mapKey.currentState
            //           ?.moveCurrentPosition(updateLocation: true),
            //       icon: const Icon(Icons.location_on),
            //       label: const Text(
            //         '現在位置',
            //         style: TextStyle(fontSize: 12.0),
            //       ),
            //     ),
            //   ),
            // ),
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
                    toast.warn('Address not found.');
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
                  toast.warn('Address not found.');
                });
              },
            ),
          ),
        TitledTextFormField(
          title: const Text('已選地點'),
          field: TextFormField(
            style: const TextStyle(
              color: AppColor.primary,
              fontSize: 14,
            ),
            decoration: const InputDecoration(
              isDense: true,
              border: InputBorder.none,
              errorBorder: UnderlineInputBorder(
                borderSide: BorderSide(color: Colors.red),
              ),
              hintText: '尚未選擇任務地址',
              hintStyle: TextStyle(
                color: Colors.grey,
                fontSize: 14,
              ),
            ),
            readOnly: true,
            enabled: true,
            controller: _locationController,
            validator: (value) => value == '' ? '必選' : null,
          ),
          spacing: 0.0,
          padding: const EdgeInsets.symmetric(vertical: 8.0),
        ),
        if (_selectedAddress.runtimeType == MapAddress)
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: ToggleFormField(
              title: const Text.rich(
                TextSpan(children: [
                  TextSpan(text: '指定範圍'),
                  TextSpan(
                    text: '\n用戶要在你選的地點800米範圍內才可申請',
                    style: TextStyle(color: AppColor.hint, fontSize: 11),
                  ),
                ]),
              ),
              initialValue: (_selectedAddress as MapAddress).radius != 0,
              onChanged: (value) {
                _selectedAddress = (_selectedAddress as MapAddress)
                    .copyWith(radius: value! ? 800 : 0);
                widget.onChanged?.call(_getOrder());
              },
            ),
          ),
      ],
    );
  }
}
