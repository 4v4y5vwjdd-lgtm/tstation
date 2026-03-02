import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../models/order.dart';
import '../screens/order/widgets/map/fullmap_screen.dart';
import '../styles/color.dart';
import '../utils/dialog.dart';
import '../utils/location.dart';
import '../utils/misc.dart';

/// The map that's shown in ViewOrderScreen
class ViewOrderMap extends StatefulWidget {
  const ViewOrderMap({
    super.key,
    required this.order,
  });
  final Order order;

  @override
  State<ViewOrderMap> createState() => ViewOrderMapState();
}

class ViewOrderMapState extends State<ViewOrderMap> {
  Map<String, Marker> _markers = {};
  late GoogleMapController _mapController;

  Future<void> moveCurrentPosition({required bool updateLocation}) async {
    await getCurrentPosition().then((position) {
      if (position == null) return;
      moveCamera(updateLocation, position.latitude, position.longitude, 16.0);
    }).onError((error, stackTrace) {
      if (context.mounted) locationServiceDisabledDialog(context);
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
    return _mapController.moveCamera(CameraUpdate.zoomBy(amount));
  }

  /// A wrapper function for `GoogleMapController.moveCamera()`
  ///
  /// As place search will trigger camera movement which then trigger the
  /// invocation of `onAddressChanged`, this function will update the state's internal varible(s)
  /// to prevent incorrect address updates.
  Future<void> moveCamera(bool updateLocation, double lat, double long, double zoom) async {
    await _mapController.moveCamera(CameraUpdate.newLatLngZoom(LatLng(lat, long), zoom));

    // NOTE: Awaiting `moveCamera()` DOES NOT guarantee `_onCameraIdle` is invoked.
    // NOTE: I.e. `_onCameraIdle()` could be invoked after this function call.
  }

  @override
  void initState() {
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
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => FullMapScreen(
              order: widget.order,
              orderMarker: _markers['1']!,
            ),
          ),
        );
      },
      child: Stack(
        children: [
          GoogleMap(
            onMapCreated: (GoogleMapController controller) {
              _mapController = controller;
              _generateMarkers().then((markers) {
                if (mounted) {
                  setState(() {
                    _markers = markers;
                  });
                }
              });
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
            // onCameraIdle: _onCameraIdle,
          ),
          Positioned.fill(
            top: 20.0,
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
                  icon: const Icon(Icons.zoom_out_map),
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FullMapScreen(
                          order: widget.order,
                          orderMarker: _markers['1']!,
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<Map<String, Marker>> _generateMarkers() async {
    Map<String, Marker> markers = {};
    Map<String, dynamic> data = {
      'id': '1',
      'position': LatLng(widget.order.address!.latitude!, widget.order.address!.longitude!),
      'assetPath': 'assets/images/dealicon.png',
      'infoWindow': InfoWindow(title: '${getCurrencySymbol()}${widget.order.price.toString()}')
    };

    markers['1'] = Marker(
      markerId: const MarkerId('1'),
      position: data['position'],
      infoWindow: data['infoWindow'],
      icon: BitmapDescriptor.fromBytes(await getBytesFromAsset(data['assetPath'], 80)),
    );
    return markers;
  }

  Future<Uint8List> getBytesFromAsset(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(), targetWidth: width);
    ui.FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
  }
}
