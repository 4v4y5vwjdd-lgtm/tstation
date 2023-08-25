import 'package:deal/config/definition.dart';
import 'package:deal/enums/supported_locale.dart';
import 'package:deal/models/order.dart';
import 'package:deal/screens/order/view_order_screen.dart';
import 'package:deal/utils/price_estimate.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:get_time_ago/get_time_ago.dart';

import '../../../models/user.dart';

GetIt _getIt = GetIt.instance;

class DealRecord extends StatefulWidget {
  final Order deal;
  const DealRecord({
    super.key,
    required this.deal,
  });

  @override
  State<DealRecord> createState() => _DealRecordState();
}

class _DealRecordState extends State<DealRecord> {
  User user = _getIt.get<User>();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ViewOrderScreen(order: widget.deal),
          ),
        );
      },
      child: Container(
        color: Colors.transparent,
        height: 180,
        child: Column(
          children: [
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: SizedBox(
                    height: 150,
                    child: Row(
                      children: [
                        Column(
                          children: [
                            // Image
                            ClipRRect(
                              borderRadius: BorderRadius.circular(5),
                              child: SizedBox(
                                height: 120,
                                width: 120,
                                child: widget.deal.thumbUrl != null
                                    ? Image.network(
                                        widget.deal.thumbUrl.toString(),
                                        fit: BoxFit.cover,
                                      )
                                    : Image.asset(
                                        'assets/images/icon_100.png',
                                      ),
                              ),
                            ),
                            const SizedBox(
                              height: 8,
                            ),
                            // Username
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.person_sharp,
                                  color: AppColor.paragraph,
                                  size: 20,
                                ),
                                Text(
                                  widget.deal.ownerUsername,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColor.paragraph,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        const SizedBox(
                          width: 8,
                        ),
                        // Date
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.6,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text(
                                    GetTimeAgo.parse(widget.deal.createTime),
                                    style: const TextStyle(
                                      fontSize: 10,
                                    ),
                                    textAlign: TextAlign.end,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            // Title
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.6,
                              child: Text(
                                widget.deal.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            // Categories
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.6,
                              child: Wrap(
                                runSpacing: 2,
                                spacing: 5,
                                children: [
                                  for (var category
                                      in widget.deal.categories) ...[
                                    Text(
                                      '#${category.name.zhHk}',
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ]
                                ],
                              ),
                            ),
                            const SizedBox(
                              height: 10,
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.6,
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  // Location
                                  SizedBox(
                                    width: MediaQuery.of(context).size.width *
                                        0.38,
                                    child: Column(
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            // No circle dot icon in flutter default library
                                            widget.deal.address?.radius != 0 &&
                                                    widget.deal.address != null
                                                ? Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            top: 3.0),
                                                    child: ColorFiltered(
                                                      colorFilter:
                                                          const ColorFilter
                                                              .mode(
                                                        AppColor.secondary,
                                                        BlendMode.srcIn,
                                                      ),
                                                      child: Image.asset(
                                                        'assets/images/circle-dot.png',
                                                        height: 12,
                                                      ),
                                                    ),
                                                  )
                                                : const Padding(
                                                    padding: EdgeInsets.only(
                                                        top: 3.5),
                                                    child: Icon(
                                                      Icons.location_pin,
                                                      color: AppColor.secondary,
                                                      size: 14,
                                                    ),
                                                  ),
                                            const SizedBox(
                                              width: 2,
                                            ),
                                            Expanded(
                                              child: Text(
                                                widget.deal.address?.fullAddress
                                                        .get(
                                                      SupportedLocale.zhHk,
                                                    ) ??
                                                    '任何位置',
                                                style: const TextStyle(
                                                  fontSize: 12,
                                                  color: AppColor.primary,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.fade,
                                                softWrap: false,
                                              ),
                                            )
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                  // Price
                                  Column(
                                    children: [
                                      Text(
                                        priceEstimate(widget.deal.price),
                                        style: TextStyle(
                                          fontSize: 15,
                                          color: AppColor.paragraph,
                                        ),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const Divider(
              thickness: 1.1,
            ),
          ],
        ),
      ),
    );
  }
}
