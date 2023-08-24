import 'package:deal/styles/text.dart';
import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';

import 'package:deal/config/definition.dart';
import 'package:deal/screens/order/view_order_screen.dart';

import '../../../models/user.dart';

GetIt _getIt = GetIt.instance;

class ListItem5 extends StatefulWidget {
  final Uri? image;
  final String date;
  final String title;
  final List<String> hashtags;
  final String? location;
  final String price;
  final String username;
  final String? details;
  final bool locationLimitation;
  final double latitude;
  final double longitude;
  const ListItem5({
    super.key,
    required this.image,
    required this.date,
    required this.title,
    required this.hashtags,
    required this.location,
    required this.price,
    required this.username,
    required this.details,
    required this.latitude,
    required this.longitude,
    required this.locationLimitation,
  });

  @override
  State<ListItem5> createState() => _ListItemState();
}

String truncateText(String text, int maxLength) {
  if (text.length <= maxLength) {
    return text;
  } else {
    final truncatedText = text.substring(0, maxLength);
    return '$truncatedText...';
  }
}

class _ListItemState extends State<ListItem5> {
  User user = _getIt.get<User>();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Order order = Order(
          image: widget.image,
          date: widget.date,
          title: widget.title,
          location: widget.location ?? '',
          price: widget.price,
          username: widget.username,
          details: widget.details ?? '',
          latitude: widget.latitude,
          longitude: widget.longitude,
          locationLimitation: widget.locationLimitation,
        );
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => ViewOrderScreen(order: order),
          ),
        );
      },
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
                              widget.date,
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
                        widget.title,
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
                              child: widget.image != null
                                  ? Image.network(
                                      widget.image.toString(),
                                      fit: BoxFit.cover,
                                    )
                                  : Image.asset(
                                      'assets/images/icon_100.png',
                                    ),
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
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.62,
                          child: Wrap(
                            spacing: 5,
                            runSpacing: 5,
                            children:
                                List.generate(widget.hashtags.length, (index) {
                              final hashtag = widget.hashtags[index];
                              return Container(
                                decoration: BoxDecoration(
                                  color: AppColor.primary,
                                  borderRadius: BorderRadius.circular(5),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                  horizontal: 8,
                                ),
                                child: Text(
                                  hashtag,
                                  style: const TextStyle(
                                    color: AppColor.secondary,
                                    fontSize: 12,
                                  ),
                                ),
                              );
                            }),
                          ),
                        ),
                      ],
                    ),
                  ],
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
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.person_sharp,
                                  color: AppColor.paragraph,
                                  size: 20,
                                ),
                                Text(
                                  widget.username,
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
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Hashtags
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.6,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Location
                                Column(
                                  children: [
                                    Row(
                                      children: [
                                        // No circle dot icon in flutter default library
                                        widget.locationLimitation
                                            ? ColorFiltered(
                                                colorFilter:
                                                    const ColorFilter.mode(
                                                  AppColor.secondary,
                                                  BlendMode.srcIn,
                                                ),
                                                child: Image.asset(
                                                  'assets/images/circle-dot.png',
                                                  height: 12,
                                                ),
                                              )
                                            : const Icon(
                                                Icons.location_pin,
                                                color: AppColor.secondary,
                                                size: 14,
                                              ),
                                        const SizedBox(
                                          width: 2,
                                        ),
                                        SizedBox(
                                          width: MediaQuery.of(context)
                                                  .size
                                                  .width *
                                              0.32,
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 2),
                                            child: Text(
                                              widget.location ?? '',
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColor.primary,
                                              ),
                                              maxLines: 1,
                                              softWrap: false,
                                              overflow: TextOverflow.ellipsis,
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
                                      text: widget.price,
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
    );
  }
}
