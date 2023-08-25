import 'package:flutter/material.dart';

import 'package:intl/intl.dart';

import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';
import '../../../models/order.dart';

class SearchResultTile extends StatelessWidget {
  const SearchResultTile({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 1.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 1.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  DateFormat('yyyy-MM-dd').format(order.createTime),
                  style: const TextStyle(fontSize: 13.0),
                ),
              ],
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 80,
                height: 80,
                child: order.thumbUrl == null
                    ? const Placeholder()
                    : ClipRRect(
                        borderRadius: BorderRadius.circular(4.0),
                        child: Image.network(
                          order.thumbUrl.toString(),
                          fit: BoxFit.cover,
                        ),
                      ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.title,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18.0,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 30.0),
                      // TODO: no hardcode width
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text.rich(
                              overflow: TextOverflow.ellipsis,
                              TextSpan(
                                children: [
                                  const WidgetSpan(
                                    child: Icon(
                                      Icons.location_on,
                                      size: 19.0,
                                      color: AppColor.secondary,
                                    ),
                                  ),
                                  TextSpan(
                                    text: order.address?.fullAddress
                                            .get(SupportedLocale.zhHk) ??
                                        '任何地方',
                                    style: const TextStyle(
                                      color: AppColor.primary,
                                      fontSize: 18.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.only(left: 5.0),
                            constraints: const BoxConstraints(maxWidth: 60.0),
                            child: Text(
                              '\$ ${order.price.toString()}',
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.transparent,
                                fontSize: 20.0,
                                shadows: [
                                  Shadow(
                                      color: AppColor.primary,
                                      offset: Offset(0, -2))
                                ],
                                decoration: TextDecoration.underline,
                                decorationColor: AppColor.secondary,
                                decorationThickness: 2,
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
          Padding(
            padding: const EdgeInsets.only(top: 1.0, left: 1.0),
            child: Text.rich(
              TextSpan(
                children: [
                  const WidgetSpan(
                    child: Icon(Icons.person, size: 14.0),
                  ),
                  TextSpan(
                    text: order.ownerUsername,
                    style: const TextStyle(fontSize: 13.0),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
