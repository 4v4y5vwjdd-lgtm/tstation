import 'package:deal/config/definition.dart';
import 'package:flow_builder/flow_builder.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../services/google_map_api.dart';
import '../../../services/location.dart';
import '../../../widgets/toggle_formfield.dart';
import '../models/new_order.dart';
import 'order_map/place_search_box.dart';
import 'titled_form_field.dart';

class Page2Form extends StatefulWidget {
  const Page2Form({super.key});

  @override
  State<Page2Form> createState() => _Page2FormState();
}

class _Page2FormState extends State<Page2Form> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late GoogleMapController _mapController;
  final TextEditingController _locationController = TextEditingController();
  bool _isFixedLocation = true;

  /// Whether the camera movement should be ignore (i.e. don't invoke `rGeocoding`)
  bool _ignoreCameraMove = false;
  LatLng _cameraLatLnt = const LatLng(22.3027, 114.1772); // HK's center coord

  void _nextPressed() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    context.flow<NewOrder>().update((newOrder) => newOrder.copyWith());
  }

  /// A wrapper function for `GoogleMapController.moveCamera()`
  ///
  /// As place search will trigger camera movement which then trigger the
  /// invocation of `rGeocoding`,\
  /// this function will update the state's internal varible(s) to prevent
  /// unecessary changes on the order's location.
  void _moveCamera(bool updateLocation, CameraUpdate cameraUpdate) {
    _ignoreCameraMove = !updateLocation;
    _mapController.moveCamera(cameraUpdate);
    _ignoreCameraMove = false;
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      getCurrentPosition().then((position) {
        if (position == null) return;
        _moveCamera(
          true,
          CameraUpdate.newLatLngZoom(
              LatLng(position.latitude, position.longitude), 16.0),
        );
      }).catchError((_) => null);
    });
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 450,
              width: MediaQuery.of(context).size.width,
              padding: const EdgeInsets.all(8.0),
              child: Stack(
                children: [
                  GoogleMap(
                    onMapCreated: (GoogleMapController controller) {
                      _mapController = controller;
                    },
                    compassEnabled: true,
                    initialCameraPosition: CameraPosition(
                      target: _cameraLatLnt,
                      zoom: 12.0,
                    ),
                    myLocationEnabled: true,
                    myLocationButtonEnabled: true,
                    onCameraMove: (position) {
                      _cameraLatLnt = position.target;
                    },
                    onCameraIdle: () {
                      if (_ignoreCameraMove) {
                        _ignoreCameraMove = false;
                        return;
                      }

                      rGeocoding(_cameraLatLnt).then((codings) {
                        _locationController.text = codings.first.name;
                      });
                    },
                  ),
                  Positioned.fill(
                    top: 5.0,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width - 70.0,
                        child: PlaceSearchBox(
                            minListHeight: 50.0,
                            maxListHeight: 150.0,
                            onSelected: (address) {
                              _locationController.text = address.name;
                              _moveCamera(
                                false,
                                CameraUpdate.newLatLngZoom(
                                  LatLng(address.latitude!, address.longitude!),
                                  16.0,
                                ),
                              );
                            }),
                      ),
                    ),
                  ),
                  Center(
                    child: Image.asset('assets/images/myicon.png', height: 40),
                  ),
                ],
              ),
            ),
            TitledTextFormField.apad8(
              title: Text('已選地點'),
              field: TextFormField(
                controller: _locationController,
                style: const TextStyle(color: AppColor.primary),
                readOnly: true,
                enabled: true,
              ),
            ),
            ToggleFormField(
              title: Text(
                '指定範圍 ',
                style: TextStyle(color: AppColor.primary),
              ),
              initialValue: _isFixedLocation,
              onChanged: (value) => _isFixedLocation = value!,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ElevatedButton(
                  onPressed: Navigator.of(context).pop,
                  style: TextButton.styleFrom(foregroundColor: Colors.black),
                  child: Text('上一頁'),
                ),
                ElevatedButton(
                  onPressed: _nextPressed,
                  style: TextButton.styleFrom(foregroundColor: Colors.black),
                  child: Text('下一步'),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }
}
