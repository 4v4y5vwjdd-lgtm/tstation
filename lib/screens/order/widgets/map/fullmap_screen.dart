import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../../../exceptions/google_map_api_disabled_exception.dart';
import '../../../../exceptions/location_disabled_exception.dart';
import '../../../../exceptions/location_perm_exception.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/address.dart';
import '../../../../models/order.dart';
import '../../../../services/google_map_api.dart';
import '../../../../styles/color.dart';
import '../../../../utils/dialog.dart';
import '../../../../utils/location.dart';
import '../../../../utils/toast.dart';
import '../../../../widgets/place_search_box.dart';

var logger = GetIt.instance.get<Logger>();

/// Full screen map
class FullMapScreen extends StatefulWidget {
  const FullMapScreen({
    super.key,
    this.onAddressChanged,
    this.searchBox,
    required this.order,
    required this.orderMarker,
  });
  final Order order;
  final Marker orderMarker;

  final void Function(Address address)? onAddressChanged;

  final PlaceSearchBox? searchBox;

  @override
  State<FullMapScreen> createState() => FullMapScreenState();
}

class FullMapScreenState extends State<FullMapScreen> {
  final Map<String, Marker> _markers = {};
  late GoogleMapController _mapController;
  bool isVisible = true;
  bool noCurrentPosition = true;

  /// Whether the camera movement should be ignore (i.e. don't invoke `rGeocoding`)
  bool _ignoreCameraMove = false;
  LatLng _cameraLatLnt = const LatLng(22.3027, 114.1772);

  Future<void> moveCurrentPosition({required bool updateLocation}) async {
    if (noCurrentPosition) context.loaderOverlay.show();
    await getCurrentPosition().then((position) {
      if (position == null) return;
      moveCamera(updateLocation, position.latitude, position.longitude, 16.0);
      setState(() {
        noCurrentPosition = false;
      });
      context.loaderOverlay.hide();
    }).onError((error, stackTrace) {
      context.loaderOverlay.hide();
      if (error is LocationDisabledException) {
        locationServiceDisabledDialog(context);
      }
      if (error is LocationPermException) {
        AppToast.alert(L10n.of(context)!.locationDenied);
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
  Future<void> moveCamera(bool updateLocation, double lat, double long, double zoom) async {
    _ignoreCameraMove = !updateLocation;

    await _mapController.moveCamera(CameraUpdate.newLatLngZoom(LatLng(lat, long), zoom));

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
    }).onError((error, stackTrace) {
      if (error.runtimeType is TypeError) {
        // map key does not exists
        AppToast.info(L10n.of(context)!.googleServiceException);
        return;
      }
      if (error.runtimeType is GoogleMapApiDisabledException) {
        AppToast.alert(L10n.of(context)!.googleServiceException);
        return;
      }
      AppToast.info(L10n.of(context)!.unknownError);
    });
  }

  @override
  void initState() {
    _ignoreCameraMove = false; // ignore the GoogleMap.initialCameraPosition movement
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Although the state and the widget is already built, but _mapController may not been returned from GoogleMap widget.
      // Need to add delays to wait for the initialization.
      Timer(const Duration(seconds: 1), () {
        moveCamera(false, widget.order.address!.latitude!, widget.order.address!.longitude!, 15.0);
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
    return CustomWillPopScope(
      onWillPop: () async {
        if (mounted) {
          setState(() {
            isVisible = false;
          });
        }
        return true;
      },
      child: Visibility(
        visible: isVisible,
        child: Scaffold(
          body: Stack(
            children: [
              GoogleMap(
                onMapCreated: (GoogleMapController controller) {
                  _mapController = controller;
                  _generateMarkers();
                },
                compassEnabled: true,
                initialCameraPosition: CameraPosition(
                  target: LatLng(widget.order.address!.latitude!, widget.order.address!.longitude!),
                  zoom: 15.0,
                ),
                myLocationEnabled: false,
                myLocationButtonEnabled: false,
                zoomControlsEnabled: true,
                scrollGesturesEnabled: true,
                markers: _markers.values.toSet(),
                circles: {
                  Circle(
                    circleId: const CircleId('1'),
                    center: LatLng(widget.order.address!.latitude!, widget.order.address!.longitude!),
                    radius: widget.order.address!.radius!.toDouble(),
                    strokeWidth: 2,
                    strokeColor: AppColor.secondary,
                    fillColor: AppColor.secondary.withOpacity(0.2),
                  )
                },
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
              Positioned(
                bottom: 105,
                right: 11.0,
                child: Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    height: 40.0,
                    width: 40.0,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.18),
                          spreadRadius: 1,
                          blurRadius: 2,
                          offset: const Offset(0, 0),
                        ),
                      ],
                      borderRadius: const BorderRadius.all(Radius.circular(5.0)),
                    ),
                    child: TextButton(
                      child: Image.asset('assets/images/myicon.png'),
                      onPressed: () async {
                        await moveCurrentPosition(updateLocation: false);
                      },
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 150,
                right: 11.0,
                child: Align(
                  alignment: Alignment.topRight,
                  child: Container(
                    height: 40.0,
                    width: 40.0,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.8),
                      borderRadius: const BorderRadius.all(Radius.circular(5.0)),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.18),
                          spreadRadius: 1,
                          blurRadius: 2,
                          offset: const Offset(0, 0),
                        ),
                      ],
                    ),
                    child: TextButton(
                      child: Image.asset('assets/images/dealicon.png'),
                      onPressed: () {
                        _mapController.animateCamera(
                          CameraUpdate.newLatLng(
                            LatLng(widget.order.address!.latitude!, widget.order.address!.longitude!),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                top: 70.0,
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
                      icon: const Icon(Icons.zoom_in_map),
                      onPressed: () {
                        setState(() {
                          isVisible = false;
                        });
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _generateMarkers() async {
    _markers['1'] = widget.orderMarker;
    setState(() {});
    try {
      final currentposition = await getCurrentPosition();

      if (!mounted) return;
      Map<String, dynamic> data = {
        'id': '2',
        'position': LatLng(currentposition!.latitude, currentposition.longitude),
        'assetPath': 'assets/images/myicon.png',
        'infoWindow': InfoWindow(title: L10n.of(context)!.yourLocation)
      };

      Uint8List markerIconBytes = await getBytesFromAsset(data['assetPath'], 80);
      BitmapDescriptor markerIcon = BitmapDescriptor.fromBytes(markerIconBytes);

      _markers['2'] = Marker(
        markerId: const MarkerId('2'),
        position: data['position'],
        infoWindow: data['infoWindow'],
        icon: markerIcon,
        zIndex: 1,
      );
      setState(() {});
    } on LocationServiceDisabledException {
      if (mounted) locationServiceDisabledDialog(context);
    }
  }

  Future<Uint8List> getBytesFromAsset(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(), targetWidth: width);
    ui.FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
  }
}
