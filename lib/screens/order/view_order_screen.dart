import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:easy_image_viewer/easy_image_viewer.dart';
import 'package:get_it/get_it.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:images_picker/images_picker.dart';
import 'package:intl/intl.dart';

import 'package:deal/config/definition.dart';
import 'package:deal/enums/supported_locale.dart';
import 'package:deal/models/order.dart';
import 'package:deal/styles/text.dart';
import 'package:deal/utils/price_estimate.dart';

import '../../../../services/location.dart';
import '../../../../utils/toast.dart' as toast;
import '../../../models/user.dart';
import '../../models/address.dart';

import 'widgets/view_order_map/view_order_map.dart';

GetIt _getIt = GetIt.instance;

bool _ignoreCameraMove = false;
LatLng _cameraLatLnt = const LatLng(22.3027, 114.1772);

User user = _getIt.get<User>();

class ViewOrderScreen extends StatefulWidget {
  const ViewOrderScreen({super.key, required this.order});
  final Order order;

  @override
  State<ViewOrderScreen> createState() => _ViewOrderScreenState();
}

class _ViewOrderScreenState extends State<ViewOrderScreen> {
  final Map<String, Marker> _markers = {};
  late GoogleMapController _mapController;

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final GlobalKey<OrderMapState> _mapKey = GlobalKey<OrderMapState>();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  Address? _selectedAddress;
  int _currentPage = 0;
  final CarouselController _carouselController = CarouselController();

  @override
  void initState() {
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
            _ios,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.of(context).pop();

            Navigator.pop(context);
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
        width: MediaQuery.of(context).size.width * 0.8,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 0, 0, 30),
          child: FloatingActionButton.extended(
            backgroundColor: Colors.blue.withAlpha(168),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
            label: const Text(
              '提出申請',
              style: TextStyle(color: Colors.white),
            ),
            onPressed: () {},
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(
              height: 200,
              child: Stack(
                children: [
                  if (widget.order.thumbUrl != null) ...[
                    Positioned.fill(
                      child: Image.network(
                        widget.order.thumbUrl.toString(),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ],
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
                Container(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(12, 12, 12, 0),
                    child: Row(
                      children: [
                        Text('任務費'),
                        SizedBox(
                          width: 5,
                        ),
                        UnderlineText(
                          text: '\$${widget.order.price}',
                          style: TextStyle(
                            fontSize: 23,
                            color: AppColor.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                Container(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(12, 12, 12, 0),
                    child: Row(
                      children: [
                        if (widget.order.address != null) ...[
                          Icon(Icons.location_on, color: Colors.grey),
                          Text(
                            '荃灣',
                            style: TextStyle(
                              fontSize: 18,
                              color: AppColor.primary,
                            ),
                          ),
                        ],
                      ],
                    ),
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
                  SizedBox(width: 8),
                  if (widget.order.details != null) ...[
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceEvenly,
                                children: [
                                  IconButton(
                                    onPressed: () {
                                      _carouselController.previousPage();
                                    },
                                    icon: const Icon(
                                      Icons.arrow_back_ios,
                                      color: Colors.white,
                                    ),
                                  ),
                                  SizedBox(
                                    width: MediaQuery.of(context).size.width *
                                        0.72,
                                    child: CarouselSlider(
                                      carouselController: _carouselController,
                                      items: [
                                        for (var img in widget.order.imageUrls)
                                          Image.network(
                                            img.toString(),
                                            fit: BoxFit.contain,
                                          ),
                                      ],
                                      options: CarouselOptions(
                                        height:
                                            MediaQuery.of(context).size.height *
                                                0.6,
                                        initialPage: img.key,
                                        viewportFraction: 1,
                                      ),
                                    ),
                                  ),
                                  IconButton(
                                    onPressed: () {
                                      _carouselController.nextPage();
                                    },
                                    icon: const Icon(
                                      Icons.arrow_forward_ios,
                                      color: Colors.white,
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
            if (widget.order.address != null) ...[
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
                    Flexible(
                      child: Text(
                        widget.order.address?.fullAddress
                                .get(SupportedLocale.zhHk) ??
                            '',
                        style: TextStyle(color: AppColor.primary),
                        softWrap: true,
                      ),
                    ),
                    const Text(
                      '區',
                      style: TextStyle(color: AppColor.primary),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: SizedBox(
                  height: 400,
                  width: MediaQuery.of(context).size.width,
                  child: ViewOrderMap(
                    key: _mapKey,
                    onAddressChanged: (address) {
                      setState(() {
                        _selectedAddress = address;
                        _locationController.text = address.name;
                      });
                    },
                    order: widget.order,
                  ),
                ),
              ),
            ] else ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: Row(
                  children: [
                    Text(
                      '任何位置',
                      style: TextStyle(color: AppColor.paragraph),
                    ),
                  ],
                ),
              )
            ],
            const SizedBox(
              height: 100,
            )
          ],
        ),
      ),
    );
  }
}
