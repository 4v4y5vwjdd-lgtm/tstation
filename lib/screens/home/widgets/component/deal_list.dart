import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:timeago/timeago.dart' as timeago;

import '../../../../config/definition.dart';
import '../../../../enums/supported_locale.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/order.dart';
import '../../../../styles/box_decoration.dart';
import '../../../../styles/color.dart';
import '../../../../styles/text.dart';
import '../../../../utils/misc.dart';
import '../../../../widgets/colored_corner.dart';

class DealList extends StatelessWidget {
  final Order order;
  final void Function()? onTap;
  const DealList({
    super.key,
    required this.order,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    int priceHistoryLength = order.priceHistory.length;
    bool isPriceUpdated = priceHistoryLength > 1 && order.priceHistory[priceHistoryLength - 2]['price']! < order.price;
    final bool noImage = order.thumbUrls.isEmpty && order.imageUrls.isEmpty;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(5),
        decoration: roundedBoxWithShadow,
        child: ColoredCorner(
          /// Minimize size to make it appears that it is not rendered
          size: isPriceUpdated ? 45 : 0,
          content: Text.rich(
            TextSpan(
              text: isPriceUpdated ? L10n.of(context)!.extra : '',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: AppColor.paragraph,
              ),
            ),
          ),
          color: AppColor.secondary,
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Column(
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                        child: Row(
                          children: [
                            Text(
                              DateTime.now().difference(order.updateTime) >= const Duration(days: 7)
                                  ? DateFormat('yyyy-MM-dd').format(order.updateTime)
                                  : timeago.format(
                                      order.updateTime,
                                      locale: AppLocalization.currentLocale == SupportedLocale.en
                                          ? 'en'
                                          : AppLocalization.currentLocale == SupportedLocale.zhCn
                                              ? 'zh_CN'
                                              : 'zh',
                                    ),
                              style: const TextStyle(
                                fontSize: 9,
                              ),
                              textAlign: TextAlign.end,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(
                height: noImage ? null : 140,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(12, 5, 12, 0),
                  child: Row(
                    children: [
                      noImage
                          ? Container()
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Container(
                                  height: 100,
                                  width: 100,
                                  decoration: BoxDecoration(
                                    image: DecorationImage(
                                      image: order.thumbUrls.isEmpty && order.imageUrls.isEmpty
                                          ? const AssetImage('assets/images/default_post_icon.png')
                                          : NetworkImage(
                                              order.thumbUrls.isEmpty
                                                  ? order.imageUrls[0].toString()
                                                  : order.thumbUrls[0].toString(),
                                            ) as ImageProvider,
                                      fit: BoxFit.cover,
                                    ),
                                    borderRadius: BorderRadius.circular(5),
                                    border: Border.all(
                                      color: AppColor.paragraph.withOpacity(0.2),
                                      width: 1,
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  width: 100,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(
                                        Icons.person_sharp,
                                        color: AppColor.paragraph,
                                        size: 16,
                                      ),
                                      Flexible(
                                        child: Text(
                                          order.ownerUsername,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColor.paragraph,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                      const SizedBox(
                        width: 8,
                      ),
                      Flexible(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (noImage) ...[
                                  Row(
                                    children: [
                                      SizedBox(
                                        width: MediaQuery.of(context).size.width * 0.85,
                                        child: Text(
                                          order.title,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w500,
                                            fontSize: 20,
                                          ),
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ] else ...[
                                  SizedBox(
                                    width: MediaQuery.of(context).size.width * 0.7,
                                    child: Text(
                                      order.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w500,
                                        fontSize: 17,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                                if (order.categories.isNotEmpty) ...[
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  SizedBox(
                                    width: noImage ? null : MediaQuery.of(context).size.width * 0.7,
                                    child: Wrap(
                                      runSpacing: 4,
                                      children: List.generate(
                                        order.categories.length,
                                        (index) {
                                          return Container(
                                            decoration: BoxDecoration(
                                              color: AppColor.secondary,
                                              borderRadius: BorderRadius.circular(5),
                                            ),
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 4,
                                              horizontal: 6,
                                            ),
                                            margin: const EdgeInsets.only(right: 4),
                                            child: Text(
                                              order.categories[index].name.get(
                                                AppLocalization.currentLocale ?? SupportedLocale.en,
                                              ),
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: AppColor.paragraph,
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                            if (noImage) ...[
                              Padding(
                                padding: const EdgeInsets.fromLTRB(0, 8, 0, 5),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.person_sharp,
                                      color: AppColor.paragraph,
                                      size: 16,
                                    ),
                                    Text(
                                      order.ownerUsername,
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColor.paragraph,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      softWrap: false,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    // No circle dot icon in flutter default library
                                    if (order.address?.radius != 0 && order.address != null) ...[
                                      ColorFiltered(
                                        colorFilter: ColorFilter.mode(
                                          AppColor.secondary,
                                          BlendMode.srcIn,
                                        ),
                                        child: Image.asset(
                                          'assets/images/circle-dot.png',
                                          height: 12,
                                        ),
                                      ),
                                    ] else ...[
                                      Icon(
                                        Icons.location_pin,
                                        color: AppColor.secondary,
                                        size: 14,
                                      ),
                                    ],
                                    const SizedBox(
                                      width: 3,
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.only(bottom: 2),
                                      child: SizedBox(
                                        width: MediaQuery.of(context).size.width * 0.25,
                                        child: Text(
                                          order.approxAddress ?? L10n.of(context)!.anyLocation,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: AppColor.primary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          softWrap: false,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                order.price < 10000
                                    ? Row(
                                        children: [
                                          UnderlineText(
                                            text: ('\$${currency.format(order.price)}').split('.')[0],
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: AppColor.primary,
                                            ),
                                            color: AppColor.secondary,
                                          ),
                                          if (('\$${currency.format(order.price)}').split('.').length > 1)
                                            UnderlineText(
                                              text: '.${('\$${currency.format(order.price)}').split('.')[1]}',
                                              style: TextStyle(
                                                fontSize: 12,
                                                color: AppColor.primary,
                                                height: 1.65,
                                              ),
                                              color: AppColor.secondary,
                                            ),
                                        ],
                                      )
                                    : UnderlineText(
                                        text: priceFormat(
                                          context: context,
                                          price: order.price,
                                          locale: Localizations.localeOf(context).toString(),
                                        ),
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: AppColor.primary,
                                        ),
                                        color: AppColor.secondary,
                                      )
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(
                height: 15,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
