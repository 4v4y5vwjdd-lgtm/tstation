import 'dart:async';
import 'dart:ui' as ui;

import 'package:carousel_slider/carousel_slider.dart';
import 'package:deal/screens/user_profile/deal_record_screen/created_deal_screen.dart';
import 'package:deal/styles/text.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

import 'package:deal/config/definition.dart';
import 'package:deal/enums/supported_locale.dart';
import 'package:deal/models/order.dart';
import 'package:deal/utils/price_estimate.dart';

import '../../../models/user.dart';

GetIt _getIt = GetIt.instance;

LatLng _cameraLatLnt = const LatLng(22.3027, 114.1772);

User user = _getIt.get<User>();

class DealerPostRecordScreen extends StatefulWidget {
  final Order order;
  const DealerPostRecordScreen({
    super.key,
    required this.order,
  });

  @override
  State<DealerPostRecordScreen> createState() => _DealerPostRecordScreenState();
}

class _DealerPostRecordScreenState extends State<DealerPostRecordScreen> {
  final Map<String, Marker> _markers = {};
  final CarouselController _carouselController = CarouselController();
  late final int numberOfImg;

  @override
  void initState() {
    numberOfImg = widget.order.imageUrls.length;
    _generateMarkers();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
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
      floatingActionButton: SizedBox(
        width: 300,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 40),
          child: FloatingActionButton.extended(
            elevation: 0,
            backgroundColor: AppColor.primary.withOpacity(0.7),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
            label: const Text(
              '確定刊登',
              style: TextStyle(color: Colors.white),
            ),
            onPressed: () async {
              Order.publishDeal(
                id: widget.order.id,
              );
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(
                  builder: (context) => const CreatedDealScreen(tabindex: 1),
                ),
              );
            },
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: 180,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: widget.order.thumbUrl != null
                        ? Image.network(
                            widget.order.thumbUrl.toString(),
                            fit: BoxFit.cover,
                          )
                        : Container(),
                  ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColor.primary.withOpacity(0.8),
                        borderRadius: const BorderRadius.only(
                          topRight: Radius.circular(5),
                        ),
                      ),
                      padding: const EdgeInsets.all(8),
                      child: Text(
                        widget.order.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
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
                        priceEstimate(widget.order.price),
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
                      if (widget.order.address != null) ...[
                        const Icon(Icons.location_on, color: Colors.grey),
                        const Text(
                          '荃灣',
                          style: TextStyle(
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
                    DateFormat('yyyy-MM-dd').format(widget.order.createTime),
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
                          widget.order.ownerUsername,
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
                  if (widget.order.details != '') ...[
                    Expanded(
                      child: Text(
                        widget.order.details ?? '',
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
                  for (var img in widget.order.imageUrls.asMap().entries) ...[
                    GestureDetector(
                      onTap: () {
                        showDialog(
                          barrierColor: Colors.black.withOpacity(0.45),
                          context: context,
                          builder: (context) {
                            return Dialog(
                              alignment: Alignment.center,
                              backgroundColor: Colors.transparent,
                              shadowColor: Colors.transparent,
                              insetPadding:
                                  const EdgeInsets.symmetric(horizontal: 4.0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  IconButton(
                                    splashColor: Colors.transparent,
                                    onPressed: numberOfImg > 1
                                        ? () {
                                            _carouselController.previousPage();
                                          }
                                        : null,
                                    icon: Icon(
                                      Icons.arrow_back_ios,
                                      color: numberOfImg > 1
                                          ? Colors.white
                                          : Colors.transparent,
                                    ),
                                  ),
                                  SizedBox(
                                    width: MediaQuery.of(context).size.width *
                                        0.72,
                                    height: MediaQuery.of(context).size.height *
                                        0.5,
                                    child: Center(
                                      child: CarouselSlider(
                                        carouselController: _carouselController,
                                        items: [
                                          for (var img
                                              in widget.order.imageUrls)
                                            Image.network(
                                              img.toString(),
                                              fit: BoxFit.fitHeight,
                                            ),
                                        ],
                                        options: CarouselOptions(
                                          height: MediaQuery.of(context)
                                                  .size
                                                  .height *
                                              0.5,
                                          initialPage: img.key,
                                          viewportFraction: 1,
                                        ),
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    splashColor: Colors.transparent,
                                    onPressed: numberOfImg > 1
                                        ? () {
                                            _carouselController.nextPage();
                                          }
                                        : null,
                                    icon: Icon(
                                      Icons.arrow_forward_ios,
                                      color: numberOfImg > 1
                                          ? Colors.white
                                          : Colors.transparent,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.only(right: 8.0),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: SizedBox(
                            height: 100,
                            width: 100,
                            child: Image.network(
                              img.value.toString(),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ]
                ],
              ),
            ),
            const SizedBox(
              height: 10,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
              child:
                  widget.order.address?.fullAddress.get(SupportedLocale.zhHk) !=
                          null
                      ? Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              '起點',
                              style: TextStyle(color: AppColor.paragraph),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              widget.order.address!.fullAddress
                                  .get(SupportedLocale.zhHk),
                              style: const TextStyle(color: AppColor.primary),
                            ),
                            const Text(
                              '區',
                              style: TextStyle(color: AppColor.primary),
                            ),
                          ],
                        )
                      : Container(),
            ),
            if (widget.order.address?.latitude != null &&
                widget.order.address?.longitude != null) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                child: SizedBox(
                  height: 300,
                  width: MediaQuery.of(context).size.width,
                  child: GoogleMap(
                    compassEnabled: true,
                    initialCameraPosition: CameraPosition(
                      target: LatLng(widget.order.address!.latitude!,
                          widget.order.address!.longitude!),
                      zoom: 15.0,
                    ),
                    myLocationEnabled: false,
                    myLocationButtonEnabled: false,
                    scrollGesturesEnabled: true,
                    markers: _markers.values.toSet(),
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
            ],
            TextButton(
              style: TextButton.styleFrom(
                splashFactory: NoSplash.splashFactory,
              ),
              onPressed: () {},
              child: UnderlineText(
                text: '更改資料',
                style: TextStyle(
                  color: AppColor.paragraph,
                  fontSize: 14,
                ),
              ),
            ),
            const SizedBox(
              height: 100,
            )
          ],
        ),
      ),
    );
  }

  Future<void> _generateMarkers() async {
    List<Map<String, dynamic>> data = [
      {
        'id': '1',
        'position': LatLng(
            widget.order.address!.latitude!, widget.order.address!.longitude!),
        'assetPath': 'assets/images/dealicon.png',
      }
    ];

    for (int i = 0; i < data.length; i++) {
      Uint8List markerIconBytes = await getBytesFromAsset(
          data[i]['assetPath'], 80); // Adjust image size
      BitmapDescriptor markerIcon = BitmapDescriptor.fromBytes(markerIconBytes);

      _markers[i.toString()] = Marker(
        markerId: MarkerId(i.toString()),
        position: data[i]['position'],
        icon: markerIcon,
      );
      setState(() {});
    }
  }

  Future<Uint8List> getBytesFromAsset(String path, int width) async {
    ByteData data = await rootBundle.load(path);
    ui.Codec codec = await ui.instantiateImageCodec(data.buffer.asUint8List(),
        targetWidth: width);
    ui.FrameInfo fi = await codec.getNextFrame();
    return (await fi.image.toByteData(format: ui.ImageByteFormat.png))!
        .buffer
        .asUint8List();
  }
}
