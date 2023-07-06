import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:logger/logger.dart';

import '../../../../services/google_map_api.dart';
import '../../../../services/location.dart';
import 'place_search_box.dart';

var logger = GetIt.instance.get<Logger>();

class OrderMap extends StatefulWidget {
  const OrderMap({super.key, this.onAddressChanged});

  final void Function(GoogleAddress address)? onAddressChanged;

  @override
  State<OrderMap> createState() => OrderMapState();
}

class OrderMapState extends State<OrderMap> {
  late GoogleMapController _mapController;

  /// Whether the camera movement should be ignore (i.e. don't invoke `rGeocoding`)
  bool _ignoreCameraMove = false;
  LatLng _cameraLatLnt = const LatLng(22.3027, 114.1772);

  Future<void> input(String location) async {
    textSearch(location).then((addresses) {
      widget.onAddressChanged?.call(addresses.first);
      _moveCamera(
          false,
          CameraUpdate.newLatLng(
              LatLng(addresses.first.latitude!, addresses.first.longitude!)));
    });
  }

  Future<void> moveCurrentPosition() async {
    getCurrentPosition().then((position) {
      if (position == null) return;
      _moveCamera(
        true,
        CameraUpdate.newLatLngZoom(
            LatLng(position.latitude, position.longitude), 16.0),
      );
    });
  }

  /// A wrapper function for `GoogleMapController.moveCamera()`
  ///
  /// As place search will trigger camera movement which then trigger the
  /// invocation of `onAddressChanged`, this function will update the state's internal varible(s)
  /// to prevent incorrect address updates.
  Future<void> _moveCamera(
      bool updateLocation, CameraUpdate cameraUpdate) async {
    _ignoreCameraMove = !updateLocation;
    await _mapController.moveCamera(cameraUpdate);

    // NOTE: Awaiting `moveCamera()` DOES NOT guarantee `_onCameraIdle` is invoked.
    // NOTE: I.e. `_onCameraIdle()` could be invoked after this function call.
  }

  /// Callback function for `GoogleMap` `onCameraIdle`
  ///
  /// If [_ignoreCameraMove] if `true`, `onAddressChanged` will be called.\
  /// Otherwise, change [_ignoreCameraMove] to `false`;
  void _onCameraIdle() {
    if (_ignoreCameraMove) {
      _ignoreCameraMove = false;
      return;
    }

    rGeocoding(_cameraLatLnt).then((codings) {
      widget.onAddressChanged?.call(codings.first);
    });
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Although the state is already built, but _mapController may not been returned from GoogleMap widget.
      // Need to add delays to wait for the initialization.
      Timer(const Duration(milliseconds: 800), moveCurrentPosition);
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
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
          scrollGesturesEnabled: true,
          gestureRecognizers: {
            Factory<OneSequenceGestureRecognizer>(
                () => EagerGestureRecognizer()),
          },
          onCameraMove: (position) {
            _cameraLatLnt = position.target;
          },
          onCameraIdle: _onCameraIdle,
        ),
        Positioned.fill(
          top: 5.0,
          child: Align(
            alignment: Alignment.topCenter,
            child: SizedBox(
              width: MediaQuery.of(context).size.width - 60.0,
              child: PlaceSearchBox(
                  minListHeight: 50.0,
                  maxListHeight: 150.0,
                  onSelected: (address) {
                    _moveCamera(
                      false,
                      CameraUpdate.newLatLngZoom(
                        LatLng(address.latitude!, address.longitude!),
                        16.0,
                      ),
                    ).then((_) {
                      debugPrint(address.toString());
                      widget.onAddressChanged?.call(address);
                    });
                  }),
            ),
          ),
        ),
        Center(
          child: Image.asset('assets/images/myicon.png', height: 40),
        ),
      ],
    );
  }
}
