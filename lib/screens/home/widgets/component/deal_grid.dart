import 'package:flutter/material.dart';

import '../../../../config/definition.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/order.dart';
import '../../../../styles/color.dart';
import '../../../../utils/common.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/package.dart';
import '../../../../widgets/colored_corner.dart';

const double kHomeMasonryHorizontalPadding = 6;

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
    final contentW = MediaQuery.sizeOf(context).width - kHomeMasonryHorizontalPadding * 2;
    final width = contentW * 0.42;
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
          // Minimize size to make it appears that it is not rendered
          size: isPriceUpdated ? 45 : 0,
          content: Text.rich(
            TextSpan(
              text: isPriceUpdated ? L10n.of(context)!.extra : '',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.white,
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
                            image: appNetworkImage(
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
                  if(JBJSettings.displayOrderDate)...[
                    Container(
                      padding: isPriceUpdated && noImage ? const EdgeInsets.only(top: 8) : EdgeInsets.zero,
                      width: width,
                      child: Text(
                        timeAgoDisplay(order.updateTime),
                        style: const TextStyle(
                          fontSize: 10,
                        ),
                        textAlign: TextAlign.end,
                      ),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                  ],
                  SizedBox(
                    width: width,
                    child: Text(
                      order.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: noImage ? 20 : 17,
                      ),
                      maxLines: noImage ? 3 : 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(
                    height: 5,
                  ),
                  if (order.details != null && noImage) ...[
                    SizedBox(
                      width: width,
                      child: Text(
                        order.details!,
                        style: TextStyle(fontSize: 12, color: AppColor.paragraph),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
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
                              AppColor.primary,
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
                            color: AppColor.primary,
                            size: 14,
                          ),
                        ],
                        const SizedBox(
                          width: 3,
                        ),
                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: SizedBox(
                            width: width * 0.72,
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
                    LayoutBuilder(
                      builder: (context, constraints) {
                        const double iconW = 16;
                        const double nameLeadingPad = 2;
                        const double middleGap = 2;
                        final double splitBudget =
                            constraints.maxWidth - iconW - nameLeadingPad - middleGap;
                        final double maxNameW = splitBudget * 5.0 / 13.0;

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Icon(
                              Icons.person_sharp,
                              color: AppColor.paragraph,
                              size: 16,
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: nameLeadingPad),
                              child: ConstrainedBox(
                                constraints: BoxConstraints(maxWidth: maxNameW),
                                child: Text(
                                  order.owner?.username ?? '',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColor.paragraph,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  softWrap: false,
                                ),
                              ),
                            ),
                            SizedBox(width: middleGap),
                            Expanded(
                              child: order.price < 10000
                                  ? Align(
                                alignment: Alignment.centerRight,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerRight,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        ('${getCurrencySymbol()}${currency.format(order.price)}').split('.')[0],
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                          color: AppColor.secondary,
                                        ),
                                      ),
                                      if (('${getCurrencySymbol()}${currency.format(order.price)}').split('.').length > 1)
                                        Text(
                                          '.${('${getCurrencySymbol()}${currency.format(order.price)}').split('.')[1]}',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColor.secondary,
                                            height: 1.5,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              )
                                  : Align(
                                alignment: Alignment.centerRight,
                                child: Text(
                                  priceFormat(
                                    context: context,
                                    price: order.price,
                                    locale: AppLocalization.currentLocale!,
                                  ),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: AppColor.secondary,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ),
                          ],
                        );
                      },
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
