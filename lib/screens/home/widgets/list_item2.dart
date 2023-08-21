import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';

import 'package:deal/config/definition.dart';

import '../../../models/user.dart';

GetIt _getIt = GetIt.instance;

class ListItem2 extends StatefulWidget {
  final String image;
  final String date;
  final String title;
  final String hashtags;
  final String location;
  final String price;
  final bool locationLimitation;
  const ListItem2({
    super.key,
    required this.image,
    required this.date,
    required this.title,
    required this.hashtags,
    required this.location,
    required this.price,
    required this.locationLimitation,
  });

  @override
  State<ListItem2> createState() => _ListItemState();
}

class _ListItemState extends State<ListItem2> {
  User user = _getIt.get<User>();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        // Navigator.of(context).push(
        //   MaterialPageRoute(
        //     builder: (context) => const HistoryItemEditScreen(),
        //   ),
        // );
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
                child: SizedBox(
                  height: 130,
                  child: Row(
                    children: [
                      Container(
                        width: 110,
                        height: 200,
                        child: Column(
                          children: [
                            // Image
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(5),
                                  child: SizedBox(
                                    height: 70,
                                    width: 70,
                                    child: Image.asset(
                                      widget.image,
                                      fit: BoxFit.cover,
                                    ),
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
                            Text(
                              widget.hashtags,
                              style: TextStyle(
                                color: AppColor.paragraph,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(
                              height: 30,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.person_sharp,
                                  color: AppColor.paragraph,
                                  size: 20,
                                ),
                                Text(
                                  user.username,
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColor.paragraph,
                                  ),
                                ),
                              ],
                            ),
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
                                          Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 2),
                                            child: Text(
                                              widget.location,
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: AppColor.primary,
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
                                      Text(
                                        '\$${widget.price}',
                                        style: TextStyle(
                                          fontSize: 23,
                                          color: AppColor.primary,
                                          decoration: TextDecoration.underline,
                                          decorationColor: AppColor.secondary,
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
    );
  }
}
