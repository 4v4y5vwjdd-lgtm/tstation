import 'dart:async';

import 'package:deal/services/google_map_api.dart';
import 'package:deal/services/location.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../../../../utils/toast.dart' as toast;

class HistoryItemEditScreen extends StatefulWidget {
  const HistoryItemEditScreen({super.key});

  @override
  State<HistoryItemEditScreen> createState() => HistoryItemEditScreenState();
}

class HistoryItemEditScreenState extends State<HistoryItemEditScreen> {
  late final GoogleMapController _mapController;

  /// Whether the camera movement should be ignore (i.e. don't invoke `rGeocoding`)
  bool _ignoreCameraMove = false;

  Future<void> moveCurrentPosition({required bool updateLocation}) async {
    await getCurrentPosition().then((position) {
      if (position == null) return;
      moveCamera(updateLocation, position.latitude, position.longitude, 16.0);
    }).onError((error, stackTrace) {
      toast.info(error.toString());
      if (kDebugMode) {
        // fake position for debuging
        moveCamera(updateLocation, 22.3027, 114.1772, 16.0);
      }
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

    rGeocoding(_cameraLatLnt);
  }

  LatLng _cameraLatLnt = const LatLng(22.3039, 114.239);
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
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        centerTitle: true,
      ),
      body: Stack(children: [
        Center(
          child: SizedBox(
            width: 300,
            height: 300,
            child: GoogleMap(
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
          ),
        ),
        Center(
          child: Image.asset('assets/images/myicon.png', height: 40),
        ),
      ]),
    );
  }
}
