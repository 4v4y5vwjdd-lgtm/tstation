import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'package:deal/config/definition.dart';
import 'package:deal/models/order.dart';

import '../../../../services/google_map_api.dart';
import '../../../models/user.dart';
import '../../../models/user.dart';

import 'models/new_order.dart';
import 'widgets/order_map/order_map.dart';
import 'widgets/titled_form_field.dart';

GetIt _getIt = GetIt.instance;

bool _ignoreCameraMove = false;
LatLng _cameraLatLnt = const LatLng(22.3027, 114.1772);

User user = _getIt.get<User>();

class Order {
  final Uri? image;
  final String date;
  final String title;
  final String location;
  final String price;
  final String username;
  final String details;
  final double latitude;
  final double longitude;
  final bool locationLimitation;

  Order({
    required this.image,
    required this.date,
    required this.title,
    required this.location,
    required this.price,
    required this.username,
    required this.details,
    required this.latitude,
    required this.longitude,
    required this.locationLimitation,
  });
}

class ViewOrderScreen extends StatefulWidget {
  const ViewOrderScreen({super.key, required this.order});
  final Order order;

  @override
  State<ViewOrderScreen> createState() => _ViewOrderScreenState();
}

class _ViewOrderScreenState extends State<ViewOrderScreen> {
  late Order order;

  @override
  void initState() {
    super.initState();
    order = widget.order;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: Icon(Icons.arrow_back),
            onPressed: () {},
          ),
          title: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Align(
                alignment: Alignment.center,
                child: Padding(
                  padding: const EdgeInsets.only(right: 50),
                  child: Image.asset(
                    'assets/images/icon_100.png',
                    width: 40,
                    height: 40,
                  ),
                ),
              )
            ],
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
        floatingActionButton: Container(
          width: 300,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(0, 0, 0, 20),
            child: FloatingActionButton.extended(
                backgroundColor: Colors.blue.withOpacity(0.8),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(5)),
                label: Text(
                  '提出申請',
                  style: TextStyle(color: Colors.white),
                ),
                onPressed: () {}),
          ),
        ),
        body: SingleChildScrollView(
          child: Column(children: [
            SizedBox(
              height: 200,
              child: Stack(
                children: [
                  Positioned.fill(
                      child: Image.network(
                    order.image.toString(),
                    fit: BoxFit.cover,
                  )),
                  Positioned(
                      bottom: 0,
                      left: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColor.primary.withOpacity(0.8),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          order.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ))
                ],
              ),
            ),
            Container(
              height: 5,
              color: AppColor.secondary,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: Row(
                    children: [
                      const Text('任務費'),
                      const SizedBox(
                        width: 5,
                      ),
                      Text(
                        order.price,
                        style: const TextStyle(
                          fontSize: 23,
                          color: AppColor.primary,
                          decoration: TextDecoration.underline,
                          decorationColor: AppColor.secondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: Row(
                    children: [
                      if (order.location != '') ...[
                        const Icon(Icons.location_on, color: Colors.grey),
                        Text(
                          order.location,
                          style: const TextStyle(
                            fontSize: 18,
                            color: AppColor.primary,
                          ),
                        ),
                      ],
                    ],
                  ),
                )
              ],
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Text(
                    order.date,
                    style: TextStyle(color: AppColor.paragraph),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: AppColor.primary,
                      borderRadius: BorderRadius.circular(5),
                    ),
                    padding: const EdgeInsets.symmetric(
                      vertical: 4,
                      horizontal: 8,
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.person_sharp,
                          color: Colors.white,
                          size: 20,
                        ),
                        Text(
                          order.username,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    '内容',
                    style: TextStyle(color: AppColor.paragraph),
                  ),
                  const SizedBox(width: 8),
                  if (order.details != '') ...[
                    Expanded(
                      child: Text(
                        order.details,
                        style: const TextStyle(color: AppColor.primary),
                        softWrap: true,
                      ),
                    ),
                  ] else ...[
                    const Text(
                      '沒有提供',
                      style: TextStyle(color: AppColor.primary),
                    ),
                  ]
                ],
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: SizedBox(
                        height: 100,
                        width: 100,
                        child: Image.network(
                          order.image.toString(),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: SizedBox(
                        height: 100,
                        width: 100,
                        child: Image.network(
                          order.image.toString(),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(5),
                      child: SizedBox(
                        height: 100,
                        width: 100,
                        child: Image.network(
                          order.image.toString(),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.start,
                children: [
                  Text(
                    '起點',
                    style: TextStyle(color: AppColor.paragraph),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    order.location,
                    style: const TextStyle(color: AppColor.primary),
                  ),
                  const Text(
                    '區',
                    style: TextStyle(color: AppColor.primary),
                  ),
                ],
              ),
            ),
            if (order.latitude != 0.0 && order.longitude != 0.0) ...[
              SizedBox(
                height: 300,
                width: MediaQuery.of(context).size.width,
                child: GoogleMap(
                  compassEnabled: true,
                  initialCameraPosition: CameraPosition(
                    target: LatLng(order.latitude, order.longitude),
                    zoom: 15.0,
                  ),
                  markers: <Marker>{
                    Marker(
                      markerId: const MarkerId('marker1'),
                      position: LatLng(order.latitude, order.longitude),
                      infoWindow: const InfoWindow(title: 'Marker 1'),
                    ),
                  },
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
                ),
              ),
            ] else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: Row(
                  children: [
                    Text(
                      '沒有位置',
                      style: TextStyle(color: AppColor.paragraph),
                    ),
                  ],
                ),
              )
            ]
          ]),
        ));
  }
}
