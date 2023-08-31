import 'package:deal/config/definition.dart';
import 'package:deal/enums/supported_locale.dart';
import 'package:deal/models/order.dart';
import 'package:deal/utils/price_estimate.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:get_time_ago/get_time_ago.dart';

import '../../../models/user.dart';

GetIt _getIt = GetIt.instance;

class DealRecord extends StatefulWidget {
  final Order deal;
  final Function()? onTap;
  const DealRecord({
    super.key,
    required this.deal,
    this.onTap,
  });

  @override
  State<DealRecord> createState() => _DealRecordState();
}

class _DealRecordState extends State<DealRecord> {
  User user = _getIt.get<User>();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        color: Colors.transparent,
        height: 180,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 0),
              child: SizedBox(
                height: 150,
                child: Row(
                  children: [
                    Column(
                      children: [
                        // Image
                        Container(
                          height: 120,
                          width: 120,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: NetworkImage(
                                widget.deal.thumbUrl.toString(),
                              ),
                              fit: BoxFit.cover,
                            ),
                            borderRadius: BorderRadius.circular(5),
                            border: Border.all(
                              color: AppColor.paragraph.withOpacity(0.2),
                              width: 1,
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
                          width: MediaQuery.of(context).size.width * 0.58,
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
                          height: 10,
                        ),
                        // Title
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.58,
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
                          width: MediaQuery.of(context).size.width * 0.58,
                          child: Wrap(
                            runSpacing: 5,
                            spacing: 5,
                            children: [
                              for (var category in widget.deal.categories) ...[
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
                          height: 12,
                        ),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.58,
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              // Location
                              SizedBox(
                                width: MediaQuery.of(context).size.width * 0.38,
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
                                                padding: const EdgeInsets.only(
                                                    top: 3.0),
                                                child: ColorFiltered(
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
                                              )
                                            : const Padding(
                                                padding:
                                                    EdgeInsets.only(top: 3.5),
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
                                            overflow: TextOverflow.ellipsis,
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
      ),
    );
  }
}
