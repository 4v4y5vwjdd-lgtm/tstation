import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';

import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/text.dart';
import '../../../utils/deal.dart';
import '../../../utils/misc.dart';

GetIt _getIt = GetIt.instance;

class DealRecord extends StatelessWidget {
  final Order order;
  final bool enableApplicantCount;
  final bool disableDate;
  final bool disableUsername;
  final bool enableReminder;
  final String? displayStatus;
  final Function()? onTap;
  final List<Function()>? buttonsOnPressed;
  final List<Color>? buttonsColors;
  final List<String>? buttonsTexts;
  final List<bool>? buttonOutlined;
  final bool showBorder;
  final bool inactive;
  final DateTime? customTime;
  final Function()? onLongPress;
  const DealRecord({
    super.key,
    required this.order,
    this.enableApplicantCount = false,
    this.disableDate = false,
    this.disableUsername = false,
    this.enableReminder = false,
    this.displayStatus,
    this.onTap,
    this.buttonsOnPressed,
    this.buttonsColors,
    this.buttonsTexts,
    this.buttonOutlined,
    this.showBorder = false,
    this.inactive = false,
    this.onLongPress,
    this.customTime,
  });

  @override
  Widget build(BuildContext context) {
    User user = _getIt.get<User>();
    bool noImage = order.imageUrls.isEmpty;
    return Opacity(
      opacity: inactive ? 0.6 : 1,
      child: GestureDetector(
        onTap: inactive ? null : onTap,
        onLongPress: () {
          onLongPress?.call();
        },
        child: Container(
          margin: showBorder ? const EdgeInsets.all(8) : null,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(5),
            boxShadow: showBorder
                ? [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.18),
                      spreadRadius: 1,
                      blurRadius: 2,
                      offset: const Offset(0, 0),
                    ),
                  ]
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: displayStatus != null ? MainAxisAlignment.spaceBetween : MainAxisAlignment.end,
                  children: [
                    if (!disableDate)
                      Text(
                        customTime != null
                            ? customTime == DateTime(1980, 1, 1, 0, 0)
                                ? '尚未有評價'
                                : timeAgoDisplay(customTime!)
                            : timeAgoDisplay(order.updateTime),
                        style: const TextStyle(
                          fontSize: 10,
                        ),
                        strutStyle: const StrutStyle(
                          height: 1,
                        ),
                      ),
                    displayStatus != null
                        ? Padding(
                            padding: const EdgeInsets.only(left: 5),
                            child: UnderlineText(
                              text: order.statusId == 12 &&
                                      order.applicantsId?.length != null &&
                                      order.applicantsId!.isNotEmpty &&
                                      user.id == order.ownerId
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
                if (!disableDate)
                  const SizedBox(
                    height: 5,
                  ),
                Row(
                  mainAxisAlignment: noImage ? MainAxisAlignment.start : MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (!noImage) ...[
                      Column(
                        children: [
                          // Image
                          Container(
                            height: 100,
                            width: 100,
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: order.imageUrls.isEmpty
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
                            height: 10,
                          ),
                          // Username
                          if (!disableUsername)
                            SizedBox(
                              width: 100,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.person_sharp,
                                    color: AppColor.paragraph,
                                    size: 20,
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
                      Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          // Title
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.6,
                            child: Text(
                              order.title,
                              style: const TextStyle(
                                fontSize: 17,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          // Categories
                          if (order.categories.isNotEmpty) ...[
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.6,
                              child: Wrap(
                                runSpacing: 2.5,
                                spacing: 5,
                                children: [
                                  for (var category in order.categories) ...[
                                    Text(
                                      '#${category.name.get(AppLocalization.currentLocale ?? SupportedLocale.en)}',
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
                              height: 5,
                            ),
                          ],
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.6,
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Location
                                SizedBox(
                                  width: MediaQuery.of(context).size.width * 0.34,
                                  child: Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // No circle dot icon in flutter default library
                                      order.address?.radius != 0 && order.address != null
                                          ? Padding(
                                              padding: const EdgeInsets.only(top: 3.0),
                                              child: ColorFiltered(
                                                colorFilter: ColorFilter.mode(
                                                  AppColor.secondary,
                                                  BlendMode.srcIn,
                                                ),
                                                child: Image.asset(
                                                  'assets/images/circle-dot.png',
                                                  height: 12,
                                                ),
                                              ),
                                            )
                                          : Padding(
                                              padding: const EdgeInsets.only(top: 3.5),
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
                                    ],
                                  ),
                                ),
                                // Price
                                Expanded(
                                  child: Text(
                                    priceFormat(
                                      context: context,
                                      price: order.price,
                                      locale: Localizations.localeOf(context).toString(),
                                    ),
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: AppColor.paragraph,
                                    ),
                                    textAlign: TextAlign.end,
                                  ),
                                )
                              ],
                            ),
                          ),
                          order.statusId == 14 && order.reminded && order.ownerId == user.id && enableReminder
                              ? Container(
                                  padding: const EdgeInsets.only(top: 10),
                                  width: MediaQuery.of(context).size.width * 0.62,
                                  child: Text(
                                    L10n.of(context)!.doerComplete,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColor.primary,
                                    ),
                                    textAlign: TextAlign.end,
                                  ),
                                )
                              : Container(),
                          const SizedBox(
                            height: 15,
                          ),
                          if (buttonsOnPressed != null) ...[
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.62,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  for (int i = 0; i < buttonsOnPressed!.length; i++) ...[
                                    const SizedBox(
                                      width: 2.5,
                                    ),
                                    OutlinedButton(
                                      onPressed: buttonsOnPressed![i],
                                      style: ButtonStyle(
                                        shape: MaterialStateProperty.all(
                                          RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(5.0),
                                          ),
                                        ),
                                        padding: MaterialStateProperty.all(
                                          const EdgeInsets.symmetric(horizontal: 10),
                                        ),
                                        minimumSize: MaterialStateProperty.all(
                                          const Size(0, 30),
                                        ),
                                        side: MaterialStateProperty.all(
                                          BorderSide(
                                            color: buttonsColors![i],
                                          ),
                                        ),
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        backgroundColor: (buttonOutlined?[i] ?? true)
                                            ? null
                                            : MaterialStateProperty.all(
                                                buttonsColors![i],
                                              ),
                                      ),
                                      child: Text(
                                        capitalize(buttonsTexts![i]),
                                        style: TextStyle(
                                          color: (buttonOutlined?[i] ?? true) ? buttonsColors![i] : Colors.white,
                                          fontSize: 13,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 2.5,
                                    ),
                                  ],
                                ],
                              ),
                            )
                          ],
                        ],
                      ),
                    ],
                    if (noImage) ...[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              order.title,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 20,
                              ),
                              maxLines: 2,
                              softWrap: false,
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            if (order.categories.isNotEmpty) ...[
                              SizedBox(
                                width: MediaQuery.of(context).size.width * 0.9,
                                child: Wrap(
                                  runSpacing: 2.5,
                                  spacing: 5,
                                  children: [
                                    for (var category in order.categories) ...[
                                      Text(
                                        '#${category.name.get(AppLocalization.currentLocale ?? SupportedLocale.en)}',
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
                                height: 5,
                              ),
                            ],
                            if (!disableUsername)
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.person_sharp,
                                    color: AppColor.paragraph,
                                    size: 20,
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
                            const SizedBox(
                              height: 5,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Location
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    // No circle dot icon in flutter default library
                                    order.address?.radius != 0 && order.address != null
                                        ? Padding(
                                            padding: const EdgeInsets.only(top: 3.0),
                                            child: ColorFiltered(
                                              colorFilter: ColorFilter.mode(
                                                AppColor.secondary,
                                                BlendMode.srcIn,
                                              ),
                                              child: Image.asset(
                                                'assets/images/circle-dot.png',
                                                height: 12,
                                              ),
                                            ),
                                          )
                                        : Padding(
                                            padding: const EdgeInsets.only(top: 3.5),
                                            child: Icon(
                                              Icons.location_pin,
                                              color: AppColor.secondary,
                                              size: 14,
                                            ),
                                          ),
                                    const SizedBox(
                                      width: 2,
                                    ),
                                    Flexible(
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
                                  ],
                                ),
                                Text(
                                  priceFormat(
                                    context: context,
                                    price: order.price,
                                    locale: Localizations.localeOf(context).toString(),
                                  ),
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: AppColor.paragraph,
                                  ),
                                ),
                              ],
                            ),
                            if (buttonsOnPressed != null) ...[
                              const SizedBox(
                                height: 5,
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  for (int i = 0; i < buttonsOnPressed!.length; i++) ...[
                                    const SizedBox(
                                      width: 2.5,
                                    ),
                                    OutlinedButton(
                                      onPressed: buttonsOnPressed![i],
                                      style: ButtonStyle(
                                        shape: MaterialStateProperty.all(
                                          RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(5.0),
                                          ),
                                        ),
                                        side: MaterialStateProperty.all(
                                          BorderSide(
                                            color: buttonsColors![i],
                                          ),
                                        ),
                                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                        backgroundColor: (buttonOutlined?[i] ?? true)
                                            ? null
                                            : MaterialStateProperty.all(
                                                buttonsColors![i],
                                              ),
                                        padding: MaterialStateProperty.all(
                                          const EdgeInsets.symmetric(horizontal: 10),
                                        ),
                                        minimumSize: MaterialStateProperty.all(
                                          const Size(0, 30),
                                        ),
                                      ),
                                      child: Text(
                                        capitalize(buttonsTexts![i]),
                                        style: TextStyle(
                                          color: (buttonOutlined?[i] ?? true) ? buttonsColors![i] : Colors.white,
                                          fontSize: 13,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 2.5,
                                    ),
                                  ],
                                ],
                              )
                            ],
                          ],
                        ),
                      ),
                    ]
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
