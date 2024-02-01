import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../../config/definition.dart';
import '../../../../enums/supported_locale.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/order.dart';
import '../../../../styles/color.dart';
import '../../../../styles/text.dart';
import '../../../../utils/misc.dart';
import '../../../../widgets/colored_corner.dart';

class DealGrid extends StatelessWidget {
  final Order order;
  final void Function()? onTap;
  const DealGrid({
    super.key,
    required this.order,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width * 0.42;
    final bool noImage = order.thumbUrls.isEmpty && order.imageUrls.isEmpty;
    int priceHistoryLength = order.priceHistory.length;
    bool isPriceUpdated = priceHistoryLength > 1 && order.priceHistory[priceHistoryLength - 2]['price']! < order.price;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(3),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.2),
              spreadRadius: 1,
              blurRadius: 3,
              offset: const Offset(0, 0),
            ),
          ],
        ),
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
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  noImage
                      ? Container()
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              height: width,
                              width: width,
                              margin: const EdgeInsets.only(top: 8),
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  image: NetworkImage(
                                    order.thumbUrls.isEmpty
                                        ? order.imageUrls[0].toString()
                                        : order.thumbUrls[0].toString(),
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
                  const SizedBox(
                    height: 8,
                  ),
                  Container(
                    padding: isPriceUpdated && noImage ? const EdgeInsets.only(top: 8) : EdgeInsets.zero,
                    width: width,
                    child: Text(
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
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  SizedBox(
                    width: width,
                    child: Text(
                      order.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: noImage ? 18 : 15,
                      ),
                      maxLines: noImage ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  if (order.categories.isNotEmpty && noImage) ...[
                    SizedBox(
                      width: width,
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
                    const SizedBox(
                      height: 10,
                    )
                  ],
                ],
              ),
              SizedBox(
                width: width,
                child: Column(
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
                    const SizedBox(
                      height: 5,
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.person_sharp,
                              color: AppColor.paragraph,
                              size: 16,
                            ),
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.18,
                              child: Text(
                                order.ownerUsername,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: AppColor.paragraph,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                softWrap: false,
                              ),
                            ),
                          ],
                        ),
                        order.price < 10000
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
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
                    const SizedBox(
                      height: 10,
                    ),
                  ],
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
