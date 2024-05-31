import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../../../exceptions/google_map_api_disabled_exception.dart';
import '../../../../exceptions/location_disabled_exception.dart';
import '../../../../exceptions/location_perm_exception.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/address.dart';
import '../../../../services/google_map_api.dart';
import '../../../../utils/dialog.dart';
import '../../../../utils/location.dart';
import '../../../../utils/toast.dart';
import '../../../../widgets/place_search_box.dart';

var logger = GetIt.instance.get<Logger>();

/// The map when creating order
class CreateOrderMap extends StatefulWidget {
  const CreateOrderMap({
    super.key,
    this.onAddressChanged,
    this.searchBox,
    this.initialValue,
  });

  final void Function(MapAddress address)? onAddressChanged;

  final PlaceSearchBox? searchBox;
  final LatLng? initialValue;

  @override
  State<CreateOrderMap> createState() => CreateOrderMapState();
}

class CreateOrderMapState extends State<CreateOrderMap> {
  late GoogleMapController _mapController;

  /// Whether the camera movement should be ignore (i.e. don't invoke `rGeocoding`)
  bool _ignoreCameraMove = false;
  LatLng _cameraLatLnt = const LatLng(22.3027, 114.1772);

  Future<void> moveCurrentPosition({
    required bool updateLocation,
    required BuildContext context,
  }) async {
    await getCurrentPosition().then((position) {
      if (position == null) return;
      moveCamera(updateLocation, position.latitude, position.longitude, 16.0);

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
    await _mapController.moveCamera(CameraUpdate.newLatLngZoom(LatLng(lat, long), zoom)).then((value) {
      _cameraLatLnt = LatLng(lat, long);
    });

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

    rGeocoding(
      _cameraLatLnt,
      language: Localizations.localeOf(context).toString(),
    ).then((codings) {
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
    _ignoreCameraMove = true; // ignore the GoogleMap.initialCameraPosition movement
    // context.loaderOverlay.show();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      // Although the state and the widget is already built, but _mapController may not been returned from GoogleMap widget.
      // Need to add delays to wait for the initialization.
      if (widget.initialValue != null) {
        context.loaderOverlay.show();
        Timer(const Duration(milliseconds: 750), () {
          moveCamera(true, widget.initialValue!.latitude, widget.initialValue!.longitude, 16.0);
          context.loaderOverlay.hide();
        });
      }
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
              child: widget.searchBox,
            ),
          ),
        ),
        Positioned(
          bottom: 100,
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
                  context.loaderOverlay.show();
                  await moveCurrentPosition(
                    context: context,
                    updateLocation: true,
                  );
                },
              ),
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
