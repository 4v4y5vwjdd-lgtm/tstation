import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../services/location.dart';
import 'place_search_box.dart';

class OrderMap extends StatefulWidget {
  const OrderMap({super.key});

  @override
  State<OrderMap> createState() => _OrderMapState();
}

class _OrderMapState extends State<OrderMap> {
  late GoogleMapController _mapController;

  /// Whether the camera movement should be ignore (i.e. don't invoke `rGeocoding`)
  bool _ignoreCameraMove = false;
  LatLng _cameraLatLnt = const LatLng(22.3027, 114.1772); // HK's center coord

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      getCurrentPosition().then((position) {
        if (position == null) return;
        // _moveCamera(
        //   true,
        //   CameraUpdate.newLatLngZoom(
        //       LatLng(position.latitude, position.longitude), 16.0),
        // );
      }).catchError((_) => null);
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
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

              // rGeocoding(_cameraLatLnt).then((codings) {
              //   _locationController.text = codings.first.name;
              // });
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
                      // _locationController.text = address.name;
                      // _moveCamera(
                      //   false,
                      //   CameraUpdate.newLatLngZoom(
                      //     LatLng(address.latitude!, address.longitude!),
                      //     16.0,
                      //   ),
                      // );
                    }),
              ),
            ),
          ),
          Center(
            child: Image.asset('assets/images/myicon.png', height: 40),
          ),
        ],
      ),
    );
  }
}
