import 'package:flutter/material.dart';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:logger/logger.dart';

import '../../../../l10n/l10n.dart';
import '../../../../models/address.dart';
import '../../../../models/optional.dart';
import '../../../../styles/color.dart';
import '../../../../styles/text.dart';
import '../../../../widgets/place_search_box.dart';
import '../../models/new_order.dart';
import '../titled_form_field.dart';

import 'create_order_map.dart';

final _msgLog = GetIt.instance.get<Logger>(instanceName: 'msgLogger');

/// 地圖搜尋 page when creating order
class MapAddressSelectScreen extends StatefulWidget {
  const MapAddressSelectScreen({
    super.key,
    required this.order,
    this.onClosed,
    this.initialValue,
  });

  final NewOrder order;
  final void Function(NewOrder order)? onClosed;
  final LatLng? initialValue;

  @override
  State<MapAddressSelectScreen> createState() => _MapAddressSelectScreenState();
}

class _MapAddressSelectScreenState extends State<MapAddressSelectScreen> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<CreateOrderMapState> _mapKey = GlobalKey<CreateOrderMapState>();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  MapAddress? _selectedAddress;
  bool isVisible = true;

  NewOrder _getOrder() {
    return widget.order.copyWith(
      address: Optional(_selectedAddress),
    );
  }

  void _onScreenClose() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      widget.onClosed?.call(_getOrder());
      if (mounted) {
        setState(() {
          isVisible = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _locationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomWillPopScope(
      onWillPop: () async {
        _onScreenClose();
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primary,
          elevation: 0.0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_outlined, color: Colors.white),
            onPressed: () {
              _onScreenClose();
              Navigator.of(context).pop();
            },
          ),
          title: Text(
            L10n.of(context)!.location,
            style: const TextStyle(fontSize: 18.0, color: Colors.white),
          ),
          centerTitle: true,
        ),
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 6.0, horizontal: 18.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Visibility(
                      visible: isVisible,
                      child: SizedBox(
                        height: 450,
                        width: MediaQuery.of(context).size.width,
                        child: CreateOrderMap(
                          key: _mapKey,
                          initialValue: widget.initialValue,
                          searchBox: PlaceSearchBox(
                              textEditingController: _searchController,
                              focusNode: _searchFocusNode,
                              minListHeight: 50.0,
                              maxListHeight: 150.0,
                              backgroundColor: Colors.white.withAlpha(224),
                              type: MapAddress,
                              onSelected: (address) {
                                address as MapAddress;
                                _mapKey.currentState?.moveCamera(false, address.latitude, address.longitude, 16.0);
                                _selectedAddress = address;
                                _locationController.text = address.name;
                              }),
                          onAddressChanged: (address) {
                            _msgLog.d(address.toString());
                            _selectedAddress = address;
                            _locationController.text = address.name;

                            // keep "已選地點" and search box text in sync
                            _searchController.text = address.name;
                          },
                        ),
                      ),
                    ),
                    TitledTextFormField(
                      title: Text(
                        L10n.of(context)!.selectedLocation,
                        style: TextStyle(
                          fontSize: 15,
                          color: AppColor.title,
                        ),
                      ),
                      field: TextFormField(
                        style: TextStyle(color: AppColor.primary),
                        decoration: InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          errorBorder: const UnderlineInputBorder(),
                          hintText: L10n.of(context)!.locNotYetSelected,
                          hintStyle: const TextStyle(
                            color: Colors.grey,
                            fontSize: 15,
                          ),
                        ),
                        readOnly: true,
                        enabled: true,
                        controller: _locationController,
                        autovalidateMode: AutovalidateMode.onUserInteraction,
                        validator: (value) => value == '' ? L10n.of(context)!.required : null,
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
                  padding: const EdgeInsets.symmetric(vertical: 0.0, horizontal: 18.0),
                  width: double.infinity,
                  child: FloatingActionButton.extended(
                    onPressed: () {
                      _onScreenClose();
                      Navigator.of(context).pop();
                    },
                    heroTag: null,
                    elevation: 0,
                    highlightElevation: 0,
                    backgroundColor: AppColor.primary,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                    label: WhiteText(
                      L10n.of(context)!.proceed,
                      style: const TextStyle(
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
