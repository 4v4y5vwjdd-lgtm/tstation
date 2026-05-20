import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';

import '../../../enums/verify_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/text.dart';
import '../../../utils/common.dart';
import '../../../utils/deal.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../../../widgets/composes/expand_info_text.dart';

GetIt _getIt = GetIt.instance;

class DealRecord extends StatelessWidget {
  final Order order;
  final bool enableApplicantCount;
  final bool disableDate;
  final bool disableUsername;
  final bool enableReminder;
  final String? displayStatus;
  final Color? priceColor;
  final Function()? onTap;
  final List<Function()?>? buttonsOnPressed;
  final List<Color>? buttonsColors;
  final List<String>? buttonsTexts;
  final List<bool>? buttonOutlined;
  final bool showBorder;
  final bool inactive;
  final DateTime? customTime;
  final Function()? onLongPress;

  /// 他人资料页列表：隐藏任务正文描述（[`Order.details`]），避免与精简展示重复或泄露过多文案。
  final bool hideListingDetails;

  /// 他人资料页访客：仅展示发布标题、发布者用户名、日期、成交价（无地点/图/申请人信息等）。
  final bool partnerProfileVisitorMinimal;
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
    this.priceColor,
    this.hideListingDetails = false,
    this.partnerProfileVisitorMinimal = false,
  });

  @override
  Widget build(BuildContext context) {
    User user = _getIt.get<User>();
    bool noImage = order.imageUrls.isEmpty;
    if (partnerProfileVisitorMinimal) {
      final DateTime? ct = customTime;
      final bool noReviewPlaceholder = ct != null &&
          ct.year == 1980 &&
          ct.month == 1 &&
          ct.day == 1;
      final String dateLabel = disableDate
          ? ''
          : (ct != null
          ? (noReviewPlaceholder
          ? L10n.of(context)!.noReview
          : timeAgoDisplay(ct))
          : timeAgoDisplay(order.updateTime));
      return Opacity(
        opacity: inactive ? 0.6 : 1,
        child: GestureDetector(
          onTap: inactive ? null : onTap,
          onLongPress: () => onLongPress?.call(),
          child: Container(
            margin: showBorder ? const EdgeInsets.all(8) : null,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              boxShadow: showBorder
                  ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 5,
                  offset: const Offset(0, 2),
                ),
              ]
                  : null,
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      CircleAvatar(
                        radius: 16,
                        backgroundImage:
                        appNetworkImage(order.owner?.avatar ?? ''),
                        onBackgroundImageError: (_, __) {},
                        backgroundColor: Colors.grey.shade200,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          order.owner?.username ?? '',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (!disableDate)
                        Text(
                          dateLabel,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    order.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColor.title,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text(
                      formatPrice2(price: order.price),
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: priceColor ?? AppColor.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }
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
                color: Colors.grey.withValues(alpha: 0.18),
                spreadRadius: 1,
                blurRadius: 2,
                offset: const Offset(0, 0),
              ),
            ]
                : null,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 8, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: ([VerifyStatus.checking, VerifyStatus.warning].contains(order.verify) || displayStatus != null)
                      ? MainAxisAlignment.spaceBetween
                      : MainAxisAlignment.end,
                  children: [
                    if ([VerifyStatus.checking, VerifyStatus.warning].contains(order.verify) && displayStatus == null)
                      ExpandableInfoText(
                        text: order.verify == VerifyStatus.checking
                            ? L10n.of(context)!.underReview
                            : L10n.of(context)!.dealWarnedEdit,
                        popupText:  order.warningComment ?? '',
                        textStyle: TextStyle(
                          color: AppColor.warning,
                          fontSize: 12,
                        ),
                        popupTextStyle: TextStyle(
                          color: AppColor.primary,
                          fontSize: 14,
                        ),
                      ),
                    if (!disableDate)
                      Text(
                        customTime != null
                            ? customTime == DateTime(1980, 1, 1, 0, 0)
                            ? L10n.of(context)!.noReview
                            : timeAgoDisplay(customTime!)
                            : timeAgoDisplay(order.updateTime),
                        style: const TextStyle(
                          fontSize: 10,
                        ),
                        strutStyle: const StrutStyle(
                          height: 1,
                        ),
                      ),
                    if (displayStatus != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 5),
                        child: UnderlineText(
                          text: displayStatus!,
                          style: TextStyle(
                            color: AppColor.primary,
                            fontSize: 16,
                          ),
                          color: AppColor.secondary,
                        ),
                      ),
                  ],
                ),
                if (!disableDate || [VerifyStatus.checking, VerifyStatus.warning].contains(order.verify))
                  const SizedBox(
                    height: 5,
                  ),
                Row(
                  mainAxisAlignment: noImage ? MainAxisAlignment.start : MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (noImage) ...[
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
                            if (order.details != null && !hideListingDetails) ...[
                              SizedBox(
                                width: MediaQuery.of(context).size.width * 0.9,
                                child: Text(
                                  order.details!,
                                  style: TextStyle(fontSize: 12, color: AppColor.paragraph),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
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
                                      order.owner?.username ?? '',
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
                                          AppColor.primary,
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
                                        color: AppColor.primary,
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
                                  formatPrice2(
                                    price: order.price,
                                  ),
                                  style: TextStyle(
                                    fontSize: 16,
                                    color: priceColor ?? AppColor.secondary,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ] else ...[
                            const SizedBox(
                              height: 5,
                            ),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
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
                                              : appNetworkImage(
                                            order.thumbUrls.isEmpty ? order.imageUrls[0].toString() : order.thumbUrls[0].toString(),
                                          ),
                                          fit: BoxFit.cover,
                                        ),
                                        borderRadius: BorderRadius.circular(5),
                                        border: Border.all(
                                          color: AppColor.paragraph.withValues(alpha: 0.2),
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
                                                order.owner?.username ?? '',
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
                                Expanded(child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Title
                                    /*SizedBox(
                                      width: MediaQuery.of(context).size.width * 0.6,
                                      child:
                                    ),*/
                                    Text(
                                      order.title,
                                      style: const TextStyle(
                                        fontSize: 17,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    if (order.details != null && !hideListingDetails) ...[
                                      const SizedBox(
                                        height: 5,
                                      ),
                                      SizedBox(
                                        width: MediaQuery.of(context).size.width * 0.6,
                                        child: Text(
                                          order.details!,
                                          style: TextStyle(fontSize: 12, color: AppColor.paragraph),
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                    const SizedBox(
                                      height: 5,
                                    ),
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
                                                      AppColor.primary,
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
                                                    color: AppColor.primary,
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
                                              formatPrice2(
                                                price: order.price,
                                              ),
                                              style: TextStyle(
                                                fontSize: 16,
                                                color: priceColor ?? AppColor.secondary,
                                                fontWeight: FontWeight.w600,
                                              ),
                                              textAlign: TextAlign.end,
                                            ),
                                          )
                                        ],
                                      ),
                                    ),
                                    order.statusId == 14 && order.remindedTime != null && order.owner?.id == user.id && enableReminder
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
                                  ],
                                )),
                              ],
                            ),
                          ],
                          if (buttonsOnPressed != null) ...[
                            const SizedBox(
                              height: 15,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                if (applied(order.applicantsId, user.id) && order.finalApplicant != null && order.finalApplicant!.id != user.id) ...[
                                  Text(
                                    L10n.of(context)!.waitingCandidate,
                                    style: TextStyle(
                                      color: AppColor.secondary,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 10,
                                  ),
                                ],
                                for (int i = 0; i < buttonsOnPressed!.length; i++) ...[
                                  const SizedBox(
                                    width: 2.5,
                                  ),
                                  OutlinedButton(
                                    onPressed: buttonsOnPressed![i],
                                    style: ButtonStyle(
                                      shape: WidgetStateProperty.all(
                                        RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(5.0),
                                        ),
                                      ),
                                      side: WidgetStateProperty.all(
                                        BorderSide(
                                          color: buttonsColors![i],
                                        ),
                                      ),
                                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                      backgroundColor: (buttonOutlined?[i] ?? true)
                                          ? null
                                          : WidgetStateProperty.all(
                                        buttonsColors![i],
                                      ),
                                      padding: WidgetStateProperty.all(
                                        const EdgeInsets.symmetric(horizontal: 10),
                                      ),
                                      minimumSize: WidgetStateProperty.all(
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
                                  i == 0 && buttonsOnPressed!.length == 3
                                      ? Expanded(child: Container())
                                      : const SizedBox(
                                    width: 2.5,
                                  ),
                                ],
                              ],
                            )
                          ],
                        ],
                      ),
                    ),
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
