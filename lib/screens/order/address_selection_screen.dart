import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import 'package:deal/services/google_map_api.dart';
import 'package:deal/widgets/place_search_box.dart';
import 'package:deal/widgets/preset_address/preset_province_dropdown.dart';

import '../../config/definition.dart';
import '../../models/map_address.dart';
import '../../styles/text.dart';
import '../../utils/toast.dart' as toast;
import '../../widgets/preset_address/preset_address_selection.dart';
import '../../widgets/toggle_formfield.dart';

import 'models/new_order.dart';
import 'widgets/order_map/order_map.dart';
import 'widgets/titled_form_field.dart';

final _msgLog = GetIt.instance.get<Logger>(instanceName: 'msgLogger');

class AddressSelectionScreen extends StatefulWidget {
  const AddressSelectionScreen({
    super.key,
    required this.order,
    this.onClosed,
  });

  final NewOrder order;
  final void Function(NewOrder order)? onClosed;

  @override
  State<AddressSelectionScreen> createState() => _AddressSelectionScreenState();
}

class _AddressSelectionScreenState extends State<AddressSelectionScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<OrderMapState> _mapKey = GlobalKey<OrderMapState>();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  OrderAddress? _selectedAddress;
  int _radius = 0;

  NewOrder _getOrder() {
    return widget.order.copyWith(
      radius: _radius,
      address: _selectedAddress,
    );
  }

  void _onScreenClose() {
    widget.onClosed?.call(_getOrder());
    Navigator.of(context).pop();
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_outlined, color: Colors.white),
          onPressed: _onScreenClose,
        ),
        title: const Text(
          '任務起點',
          style: TextStyle(fontSize: 18.0, color: Colors.white),
        ),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding:
                const EdgeInsets.symmetric(vertical: 6.0, horizontal: 18.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.all(8.0),
                    child: Text('選擇任務地區或搜尋地點'),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8.0),
                          child: OutlinedButton(
                            style: const ButtonStyle(
                              side: MaterialStatePropertyAll(
                                  BorderSide(color: AppColor.primary)),
                            ),
                            onPressed: () => Navigator.of(context).pop(),
                            child: const Text(
                              '任何地方',
                              style: TextStyle(fontSize: 12.0),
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
                            onPressed: () => _searchFocusNode.requestFocus(),
                            icon: const Icon(Icons.search),
                            label: const Text(
                              '地圖搜尋',
                              style: TextStyle(fontSize: 12.0),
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
                            onPressed: () => _mapKey.currentState
                                ?.moveCurrentPosition(updateLocation: true),
                            icon: const Icon(Icons.location_on),
                            label: const Text(
                              '現在位置',
                              style: TextStyle(fontSize: 12.0),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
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
                            _mapKey.currentState?.zoomCamera(-3.7);
                            return;
                          }

                          _searchController.text = '';
                          _mapKey.currentState?.moveCamera(
                              false,
                              addresses.first.latitude,
                              addresses.first.longitude,
                              10.0);
                        });

                        setState(() {
                          _selectedAddress = address.first;
                          _locationController.text = _selectedAddress!.name;
                        });
                      },
                    ),
                  ),
                  SizedBox(
                    height: 450,
                    width: MediaQuery.of(context).size.width,
                    child: OrderMap(
                      key: _mapKey,
                      searchBox: PlaceSearchBox(
                        textEditingController: _searchController,
                        focusNode: _searchFocusNode,
                        minListHeight: 50.0,
                        maxListHeight: 150.0,
                        onSelected: (address) {
                          _mapKey.currentState?.moveCamera(
                              false, address.latitude, address.longitude, 16.0);

                          setState(() {
                            _selectedAddress = address;
                            _locationController.text = address.name;
                          });
                        },
                      ),
                      onAddressChanged: (address) {
                        _msgLog.d(address.toString());

                        setState(() {
                          _selectedAddress = address;
                          _locationController.text = address.name;
                        });
                      },
                    ),
                  ),
                  TitledTextFormField(
                    title: const Text('已選地點'),
                    field: TextFormField(
                      style: const TextStyle(color: AppColor.primary),
                      decoration: const InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          errorBorder: UnderlineInputBorder(),
                          hintText: '尚未選擇任務地址',
                          hintStyle: TextStyle(color: Colors.grey)),
                      readOnly: true,
                      enabled: true,
                      controller: _locationController,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      validator: (value) => value == '' ? '必填' : null,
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
                              style:
                                  TextStyle(color: AppColor.hint, fontSize: 11),
                            ),
                          ]),
                        ),
                        initialValue: _radius != 0,
                        onChanged: (value) {
                          _radius = value! ? 800 : 0;
                        },
                      ),
                    ),
                  const SizedBox(height: 35.0) // Add space for sticky button
                ],
              ),
            ),
          ),
          Positioned.fill(
            bottom: 0.0,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(vertical: 6.0, horizontal: 18.0),
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _onScreenClose,
                  style: TextButton.styleFrom(foregroundColor: Colors.black),
                  child: const WhiteText('繼續'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
