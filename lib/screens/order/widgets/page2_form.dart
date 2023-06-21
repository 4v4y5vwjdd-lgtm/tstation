import 'package:flow_builder/flow_builder.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../services/location.dart';
import '../models/new_order.dart';

class Page2Form extends StatefulWidget {
  const Page2Form({super.key});

  @override
  State<Page2Form> createState() => _Page2FormState();
}

class _Page2FormState extends State<Page2Form> {
  final _formKey = GlobalKey<FormState>();

  late GoogleMapController mapController;

  void _nextPressed() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    context.flow<NewOrder>().update((newOrder) => newOrder.copyWith());
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      getCurrentPosition().then((position) {
        if (position == null) return;
        mapController.moveCamera(CameraUpdate.newLatLngZoom(
            LatLng(position.latitude, position.longitude), 16.0));
      }).catchError((_) => null);
    });
  }

  @override
  void dispose() {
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
                      mapController = controller;
                    },
                    compassEnabled: true,
                    initialCameraPosition: const CameraPosition(
                      target: LatLng(22.3027, 114.1772),
                      zoom: 12.0,
                    ),
                  ),
                  Center(
                    child: Image.asset('assets/images/myicon.png', height: 40),
                  ),
                ],
              ),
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
            )
          ],
        ),
      ),
    );
  }
}
