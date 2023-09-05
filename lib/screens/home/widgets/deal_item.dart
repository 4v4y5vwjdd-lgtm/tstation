import 'package:flutter/material.dart';

import 'package:get_time_ago/get_time_ago.dart';

import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';
import '../../../models/order.dart';
import '../../../models/order_preset_address.dart';
import '../../../styles/text.dart';
import '../../../utils/price_estimate.dart';

class DealItem extends StatelessWidget {
  const DealItem({
    super.key,
    required this.order,
    required this.isLast,
    this.onTap,
  });

  final Order order;
  final bool isLast;
  final void Function()? onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        // Render for GestureDetector
        color: Colors.transparent,
        child: Column(
          children: [
            Row(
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
                              GetTimeAgo.parse(order.createTime,
                                  pattern: 'dd-MM-yyyy'),
                              style: const TextStyle(
                                fontSize: 15,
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
            Row(
              children: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
                      child: SizedBox(
                        width: MediaQuery.of(context).size.width * 0.9,
                        child: Text(
                          order.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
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
                              Container(
                                height: 100,
                                width: 100,
                                decoration: BoxDecoration(
                                  image: DecorationImage(
                                    image: NetworkImage(
                                      order.thumbUrl.toString(),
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
                                      order.categories.length, (index) {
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
                                        order.categories[index].name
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
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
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
                                    order.ownerUsername,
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
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  // Location
                                  Column(
                                    children: [
                                      Row(
                                        children: [
                                          // No circle dot icon in flutter default library
                                          if (order.address?.radius != 0 &&
                                              order.address != null) ...[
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
                                              child: FutureBuilder(
                                                  future: order.address
                                                      ?.getApproximateAddress(),
                                                  builder: (context, snapshot) {
                                                    if (order.address == null) {
                                                      return const Text('任何地址',
                                                          style: TextStyle(
                                                              color: AppColor
                                                                  .primary));
                                                    }
                                                    if (snapshot
                                                            .connectionState !=
                                                        ConnectionState.done) {
                                                      return const CircularProgressIndicator
                                                          .adaptive();
                                                    }
                                                    if (snapshot.hasError) {
                                                      return Text(
                                                        '未能顯示',
                                                        style: const TextStyle(
                                                            color: AppColor
                                                                .primary),
                                                      );
                                                    } else {
                                                      return Text(
                                                        snapshot.data!.name.get(
                                                            SupportedLocale
                                                                .zhHk),
                                                        style: const TextStyle(
                                                            color: AppColor
                                                                .primary),
                                                      );
                                                    }
                                                  }),
                                            ),
                                          )
                                        ],
                                      ),
                                    ],
                                  ),
                                  // Price
                                  UnderlineText(
                                    text: priceEstimate(order.price),
                                    style: const TextStyle(
                                      color: AppColor.primary,
                                    ),
                                    color: AppColor.secondary,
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
            const SizedBox(
              height: 20,
            ),
            if (!isLast) ...[
              const Divider(
                thickness: 1.1,
              ),
            ]
          ],
        ),
      ),
    );
  }
}
