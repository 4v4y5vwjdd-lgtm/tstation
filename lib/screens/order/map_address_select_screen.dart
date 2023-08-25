import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../../../services/google_map_api.dart';
import '../../../widgets/place_search_box.dart';
import '../../config/definition.dart';
import '../../models/address.dart';
import '../../styles/text.dart';
import '../../utils/toast.dart' as toast;
import '../../widgets/preset_address/preset_address_selection.dart';
import '../../widgets/toggle_formfield.dart';

import 'models/new_order.dart';
import 'widgets/order_map/order_map.dart';
import 'widgets/titled_form_field.dart';

final _msgLog = GetIt.instance.get<Logger>(instanceName: 'msgLogger');

class MapAddressSelectScreen extends StatefulWidget {
  const MapAddressSelectScreen({
    super.key,
    required this.order,
    this.onClosed,
  });

  final NewOrder order;
  final void Function(NewOrder order)? onClosed;

  @override
  State<MapAddressSelectScreen> createState() => _MapAddressSelectScreenState();
}

class _MapAddressSelectScreenState extends State<MapAddressSelectScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<OrderMapState> _mapKey = GlobalKey<OrderMapState>();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Address? _selectedAddress;

  NewOrder _getOrder() {
    return widget.order.copyWith(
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
                  const SizedBox(height: 45.0) // Add space for sticky button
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
                    const EdgeInsets.symmetric(vertical: 0.0, horizontal: 18.0),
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
