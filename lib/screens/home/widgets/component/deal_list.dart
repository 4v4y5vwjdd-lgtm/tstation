import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../../l10n/l10n.dart';
import '../../../../models/order.dart';
import '../../../../models/user.dart';
import '../../../../styles/box_decoration.dart';
import '../../../../styles/color.dart';
import '../../../../styles/text.dart';
import '../../../../utils/misc.dart';
import '../../../../utils/package.dart';
import '../../../../widgets/colored_corner.dart';

class DealList extends StatelessWidget {
  final Order order;
  final bool search;
  final bool showBorder;
  final String? displayStatus;
  final void Function()? onTap;
  const DealList({
    super.key,
    required this.order,
    this.onTap,
    this.search = true,
    this.showBorder = true,
    this.displayStatus,
  });

  @override
  Widget build(BuildContext context) {
    int priceHistoryLength = order.priceHistory.length;
    bool isPriceUpdated = priceHistoryLength > 1 && order.priceHistory[priceHistoryLength - 2]['price']! < order.price;
    final bool noImage = order.thumbUrls.isEmpty && order.imageUrls.isEmpty;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: showBorder ? const EdgeInsets.all(5) : EdgeInsets.zero,
        decoration: showBorder ? roundedBoxWithShadow : null,
        child: ColoredCorner(
          /// Minimize size to make it appears that it is not rendered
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
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                child: Row(
                  mainAxisAlignment: displayStatus != null ? MainAxisAlignment.spaceBetween : MainAxisAlignment.end,
                  children: [
                    Text(
                      timeAgoDisplay(order.updateTime),
                      style: const TextStyle(
                        fontSize: 10,
                      ),
                      textAlign: TextAlign.end,
                    ),
                    displayStatus != null
                        ? Padding(
                            padding: const EdgeInsets.only(left: 5),
                            child: UnderlineText(
                              text: order.statusId == 12 &&
                                      order.applicantsId?.length != null &&
                                      order.applicantsId!.isNotEmpty &&
                                      GetIt.instance.get<User>().id == order.ownerId
                                  ? L10n.of(context)!.toBeAccepted
                                  : displayStatus!.replaceAll(RegExp(r'\.'), ''),
                              style: TextStyle(
                                color: AppColor.primary,
                                fontSize: 16,
                              ),
                              color: AppColor.secondary,
                            ),
                          )
                        : Container(),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 5, 12, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (!noImage) ...[
                      Column(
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
                          const SizedBox(
                            height: 8,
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
                    ],
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (noImage) ...[
                                Row(
                                  children: [
                                    Expanded(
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
                              // if (order.tags?.isNotEmpty ?? false) ...[
                              //   const SizedBox(
                              //     height: 5,
                              //   ),
                              //   SizedBox(
                              //     width: noImage ? null : MediaQuery.of(context).size.width * 0.7,
                              //     child: Wrap(
                              //       runSpacing: 0,
                              //       spacing: 4,
                              //       children: List.generate(
                              //         order.tags!.length,
                              //         (index) {
                              //           return Text(
                              //             '#${order.tags![index].text}',
                              //             style: TextStyle(
                              //               fontSize: 12,
                              //               color: AppColor.secondary,
                              //             ),
                              //             strutStyle: const StrutStyle(
                              //               height: 1.5,
                              //             ),
                              //           );
                              //         },
                              //       ),
                              //     ),
                              //   ),
                              // ],
                              if (order.details != null) ...[
                                const SizedBox(
                                  height: 5,
                                ),
                                SizedBox(
                                  width: noImage ? null : MediaQuery.of(context).size.width * 0.7,
                                  child: Text(
                                    order.details!,
                                    style: TextStyle(fontSize: 12, color: AppColor.paragraph),
                                    maxLines: 3,
                                    overflow: TextOverflow.ellipsis,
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
                          const SizedBox(
                            height: 5,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                        Text(
                                          ('\$${currency.format(order.price)}').split('.')[0],
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            color: AppColor.secondary,
                                          ),
                                        ),
                                        if (('\$${currency.format(order.price)}').split('.').length > 1)
                                          Text(
                                            '.${('\$${currency.format(order.price)}').split('.')[1]}',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w600,
                                              color: AppColor.secondary,
                                              height: 1.5,
                                            ),
                                          ),
                                      ],
                                    )
                                  : Text(
                                      priceFormat(
                                        context: context,
                                        price: order.price,
                                        locale: Localizations.localeOf(context).toString(),
                                      ),
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColor.secondary,
                                      ),
                                    )
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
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
