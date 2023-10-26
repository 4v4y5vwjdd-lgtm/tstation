import 'package:flutter/material.dart';

import 'package:get_time_ago/get_time_ago.dart';

import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';
import '../../../models/order.dart';
import '../../../styles/color.dart';
import '../../../styles/text.dart';
import '../../../utils/misc.dart';

class SearchResultTile extends StatelessWidget {
  const SearchResultTile({super.key, required this.order});

  final Order order;

  @override
  Widget build(BuildContext context) {
    GetTimeAgo.setDefaultLocale(
      AppLocalization.currentLocale == SupportedLocale.en
          ? 'en'
          : AppLocalization.currentLocale == SupportedLocale.zhCn
              ? 'zh'
              : 'zh_tr',
    );
    return Container(
      width: MediaQuery.of(context).size.width,
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 8.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text(
                  GetTimeAgo.parse(order.createTime),
                  style: const TextStyle(fontSize: 10.0),
                ),
              ],
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    width: 80,
                    height: 80,
                    child: order.thumbUrl == null
                        ? Image.asset('assets/images/icon_200.png')
                        : ClipRRect(
                            borderRadius: BorderRadius.circular(4.0),
                            child: Image.network(
                              order.thumbUrl.toString(),
                              fit: BoxFit.cover,
                            ),
                          ),
                  ),
                  const SizedBox(
                    height: 15,
                  ),
                  Text.rich(
                    TextSpan(
                      children: [
                        WidgetSpan(
                          child: Icon(
                            Icons.person,
                            size: 13.0,
                            color: AppColor.paragraph,
                          ),
                        ),
                        const WidgetSpan(
                          child: SizedBox(
                            width: 3,
                          ),
                        ),
                        TextSpan(
                          text: order.ownerUsername,
                          style: TextStyle(
                            fontSize: 11.0,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ],
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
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
                                      size: 13,
                                      color: AppColor.secondary,
                                    ),
                                  ),
                                  TextSpan(
                                    text: order.address?.fullAddress.get(SupportedLocale.zhHk) ?? '任何地方',
                                    style: const TextStyle(
                                      color: AppColor.primary,
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.only(left: 5.0),
                            child: UnderlineText(
                              text: priceEstimate(
                                price: order.price,
                                locale: Localizations.localeOf(context).toString(),
                                context: context,
                              ),
                              style: const TextStyle(
                                color: AppColor.primary,
                                fontSize: 20,
                              ),
                              color: AppColor.secondary,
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
        ],
      ),
    );
  }
}
