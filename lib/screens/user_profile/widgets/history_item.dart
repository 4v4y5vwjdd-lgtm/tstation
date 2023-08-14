import 'package:deal/config/definition.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../models/user.dart';

GetIt _getIt = GetIt.instance;

class HistoryItem extends StatefulWidget {
  final String image;
  final String date;
  final String title;
  final String hashtags;
  final String location;
  final String price;
  const HistoryItem({
    super.key,
    required this.image,
    required this.date,
    required this.title,
    required this.hashtags,
    required this.location,
    required this.price,
  });

  @override
  State<HistoryItem> createState() => _HistoryItemState();
}

class _HistoryItemState extends State<HistoryItem> {
  User user = _getIt.get<User>();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.22,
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
                            child: Image.asset(
                              widget.image,
                              fit: BoxFit.cover,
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
                              user.username,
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
                                widget.date,
                                style: const TextStyle(
                                  fontSize: 10,
                                ),
                                textAlign: TextAlign.end,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(
                          height: 8,
                        ),
                        // Title
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.6,
                          child: Text(
                            widget.title,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        // Hashtags
                        Text(
                          widget.hashtags,
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(
                          height: 10,
                        ),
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
                                      ColorFiltered(
                                        colorFilter: const ColorFilter.mode(
                                          AppColor.secondary,
                                          BlendMode.srcIn,
                                        ),
                                        child: Image.asset(
                                          'assets/images/circle-dot.png',
                                          height: 12,
                                        ),
                                      ),
                                      Text(
                                        widget.location,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColor.primary,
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
    );
  }
}
