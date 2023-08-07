import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:logger/logger.dart';

import '../../../../models/map_address.dart';
import '../../../../services/google_map_api.dart';
import '../../../../services/location.dart';
import '../../../../utils/toast.dart' as toast;

import 'place_search_box.dart';

var logger = GetIt.instance.get<Logger>();

class OrderMap extends StatefulWidget {
  const OrderMap({
    super.key,
    this.onAddressChanged,
    this.textEditingController,
    this.focusNode,
  });

  final void Function(OrderAddress address)? onAddressChanged;

  /// Editing controller for the location search box
  final TextEditingController? textEditingController;

  /// FocusNode for the location search box
  final FocusNode? focusNode;

  @override
  State<OrderMap> createState() => OrderMapState();
}

class OrderMapState extends State<OrderMap> {
  late GoogleMapController _mapController;

  /// Whether the camera movement should be ignore (i.e. don't invoke `rGeocoding`)
  bool _ignoreCameraMove = false;
  LatLng _cameraLatLnt = const LatLng(22.3027, 114.1772);

  Future<void> moveCurrentPosition({required bool updateLocation}) async {
    await getCurrentPosition().then((position) {
      if (position == null) return;
      moveCamera(updateLocation, position.latitude, position.longitude, 16.0);
    }).onError((error, stackTrace) {
      toast.info(error.toString());
    });
  }

  /// A wrapper function for `GoogleMapController.moveCamera(CameraUpdate.zoomBy(amount))`
  ///
  /// Zoom in/out the camera by [amount].
  Future<void> zoomCamera(double amount) {
    _ignoreCameraMove = true;
    return _mapController.moveCamera(CameraUpdate.zoomBy(amount));
  }

  /// A wrapper function for `GoogleMapController.moveCamera()`
  ///
  /// As place search will trigger camera movement which then trigger the
  /// invocation of `onAddressChanged`, this function will update the state's internal varible(s)
  /// to prevent incorrect address updates.
  Future<void> moveCamera(
      bool updateLocation, double lat, double long, double zoom) async {
    _ignoreCameraMove = !updateLocation;

    await _mapController
        .moveCamera(CameraUpdate.newLatLngZoom(LatLng(lat, long), zoom));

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
    _ignoreCameraMove =
        true; // ignore the GoogleMap.initialCameraPosition movement
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Although the state and the widget is already built, but _mapController may not been returned from GoogleMap widget.
      // Need to add delays to wait for the initialization.
      Timer(const Duration(milliseconds: 1000), () {
        moveCurrentPosition(updateLocation: false);
      });
    });

    super.initState();
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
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
          myLocationEnabled: false,
          myLocationButtonEnabled: false,
          scrollGesturesEnabled: true,
          gestureRecognizers: {
            Factory<OneSequenceGestureRecognizer>(
              () => EagerGestureRecognizer(),
            ),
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
                  textEditingController: widget.textEditingController,
                  focusNode: widget.focusNode,
                  onSelected: (address) {
                    moveCamera(false, address.latitude, address.longitude, 16.0)
                        .then((_) {
                      widget.onAddressChanged?.call(address);
                    });
                  }),
            ),
          ),
        ),
        Positioned.fill(
          top: 285.0,
          right: 10.0,
          child: Align(
            alignment: Alignment.topRight,
            child: Container(
              height: 40.0,
              width: 40.0,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.8),
                borderRadius: const BorderRadius.all(Radius.circular(8.0)),
              ),
              child: IconButton(
                  icon: const Icon(Icons.location_on),
                  onPressed: () async {
                    await moveCurrentPosition(updateLocation: true);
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
