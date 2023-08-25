import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:get_time_ago/get_time_ago.dart';

import 'package:deal/config/definition.dart';
import 'package:deal/enums/supported_locale.dart';
import 'package:deal/screens/order/view_order_screen.dart';
import 'package:deal/styles/text.dart';
import 'package:deal/utils/price_estimate.dart';

import '../../../models/order.dart';
import '../../../models/user.dart';

GetIt _getIt = GetIt.instance;

class ListItem5 extends StatefulWidget {
  final Order order;

  const ListItem5({super.key, required this.order});

  @override
  State<ListItem5> createState() => _ListItemState();
}

class _ListItemState extends State<ListItem5> {
  User user = _getIt.get<User>();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ViewOrderScreen(order: widget.order),
          ),
        );
      },
      child: Container(
        // Render for GestureDetector
        color: Colors.transparent,
        child: Column(
          children: [
            SizedBox(
              height: 25,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                        child: SizedBox(
                          child: Row(
                            children: [
                              Text(
                                GetTimeAgo.parse(widget.order.createTime),
                                style: const TextStyle(
                                  fontSize: 10,
                                ),
                                textAlign: TextAlign.end,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Row(
              children: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.9,
                        child: Text(
                          widget.order.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 23,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 110,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Image
                              ClipRRect(
                                borderRadius: BorderRadius.circular(5),
                                child: SizedBox(
                                  height: 70,
                                  width: 70,
                                  child: widget.order.thumbUrl != null
                                      ? Image.network(
                                          widget.order.thumbUrl.toString(),
                                          fit: BoxFit.cover,
                                        )
                                      : Image.asset(
                                          'assets/images/icon_200.png'),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          width: 8,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Hashtags
                            Expanded(
                              child: SizedBox(
                                width: MediaQuery.of(context).size.width * 0.62,
                                child: Wrap(
                                  runSpacing: 8,
                                  children: List.generate(
                                      widget.order.categories.length, (index) {
                                    return Container(
                                      decoration: BoxDecoration(
                                        color: AppColor.secondary,
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                        horizontal: 8,
                                      ),
                                      margin: const EdgeInsets.only(right: 8),
                                      child: Text(
                                        widget.order.categories[index].name
                                            .get(SupportedLocale.zhHk),
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 12,
                                        ),
                                      ),
                                    );
                                  }),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 110,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              const SizedBox(
                                height: 5,
                              ),
                              //username
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.person_sharp,
                                    color: AppColor.paragraph,
                                    size: 20,
                                  ),
                                  Text(
                                    widget.order.ownerUsername,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColor.paragraph,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          width: 8,
                        ),
                        Container(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Hashtags
                              Container(
                                width: MediaQuery.of(context).size.width * 0.6,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Location
                                    Column(
                                      children: [
                                        Row(
                                          children: [
                                            // No circle dot icon in flutter default library
                                            if (widget.order.address?.radius !=
                                                    0 &&
                                                widget.order.address !=
                                                    null) ...[
                                              ColorFiltered(
                                                colorFilter:
                                                    const ColorFilter.mode(
                                                  AppColor.secondary,
                                                  BlendMode.srcIn,
                                                ),
                                                child: Image.asset(
                                                  'assets/images/circle-dot.png',
                                                  height: 12,
                                                ),
                                              ),
                                            ] else ...[
                                              const Icon(
                                                Icons.location_pin,
                                                color: AppColor.secondary,
                                                size: 14,
                                              ),
                                            ],

                                            const SizedBox(
                                              width: 2,
                                            ),
                                            Padding(
                                              padding: const EdgeInsets.only(
                                                  bottom: 2),
                                              child: SizedBox(
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.25,
                                                child: Text(
                                                  widget.order.address == null
                                                      ? '任何位置'
                                                      : widget.order.address!
                                                          .fullAddress
                                                          .get(SupportedLocale
                                                              .zhHk),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 12,
                                                    color: AppColor.primary,
                                                  ),
                                                ),
                                              ),
                                            )
                                          ],
                                        ),
                                      ],
                                    ),
                                    // Price
                                    Column(
                                      children: [
                                        UnderlineText(
                                          text:
                                              priceEstimate(widget.order.price),
                                          style: const TextStyle(
                                            fontSize: 23,
                                            color: AppColor.primary,
                                          ),
                                        ),
                                      ],
                                    )
                                  ],
                                ),
                              )
                            ],
                          ),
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
