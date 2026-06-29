import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';

import '../../../enums/verify_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/partner.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/text.dart';
import '../../../utils/common.dart';
import '../../../utils/deal.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../deal_record/partner_details_screen.dart';
import '../../../widgets/composes/expand_info_text.dart';
import 'mystery_order_detail_card.dart';

GetIt _getIt = GetIt.instance;

class DealRecord extends StatelessWidget {
  final Order order;
  final bool enableApplicantCount;
  final bool disableDate;
  final bool enableReminder;
  final String? displayStatus;
  final Color? priceColor;
  final Function()? onTap;
  final List<Function()?>? buttonsOnPressed;
  final List<Color>? buttonsColors;
  final List<String>? buttonsTexts;
  final List<bool>? buttonOutlined;
  final String? buttonLeadingStatusLabel;
  final bool showBorder;
  final bool inactive;
  final DateTime? customTime;
  final Function()? onLongPress;

  /// 他人资料页列表：隐藏任务正文描述（[`Order.details`]），避免与精简展示重复或泄露过多文案。
  final bool hideListingDetails;

  /// 他人资料页访客：精简列表（标题、对方用户、日期、成交价）。
  final bool partnerProfileVisitorMinimal;

  /// [partnerProfileVisitorMinimal] 时：true=买时间显示接单人；false=卖时间显示发单人。
  final bool partnerProfileIsPost;

  final bool showPartnerAvatar;


  const DealRecord({
    super.key,
    required this.order,
    this.enableApplicantCount = false,
    this.disableDate = false,
    this.enableReminder = false,
    this.displayStatus,
    this.onTap,
    this.buttonsOnPressed,
    this.buttonsColors,
    this.buttonsTexts,
    this.buttonOutlined,
    this.buttonLeadingStatusLabel,
    this.showBorder = false,
    this.inactive = false,
    this.onLongPress,
    this.customTime,
    this.priceColor,
    this.hideListingDetails = false,
    this.partnerProfileVisitorMinimal = false,
    this.partnerProfileIsPost = true,
    this.showPartnerAvatar =false
  });

  static String _withoutEmptyLines(String text) {
    return text
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .join('\n');
  }

  @override
  Widget build(BuildContext context) {
    User user = _getIt.get<User>();
    bool noImage = order.imageUrls.isEmpty && order.thumbUrls.isEmpty;
    final Partner? headerCounterparty = partnerProfileIsPost
        ? order.finalApplicant
        : order.owner;
    if (partnerProfileVisitorMinimal) {
      final Partner? counterparty = headerCounterparty;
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
          child: Padding(
            padding: showBorder
                ? EdgeInsets.symmetric(
              horizontal: MysteryOrderDetailCard.listScreenHorizontalInset,
            )
                : EdgeInsets.zero,
            child: Padding(
              padding: showBorder ? const EdgeInsets.all(8) : EdgeInsets.zero,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: showBorder
                    ? BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 5,
                      offset: const Offset(0, 2),
                    ),
                  ],
                )
                    : null,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        CircleAvatar(
                          radius: 16,
                          backgroundImage:
                          appNetworkImage(counterparty?.avatar ?? ''),
                          onBackgroundImageError: (_, __) {},
                          backgroundColor: Colors.grey.shade200,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            counterparty?.username ?? '',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (!disableDate)
                              Text(
                                dateLabel,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                              ),
                            Text(
                              formatPrice2(price: order.price),
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: priceColor ?? AppColor.secondary,
                              ),
                            ),
                          ],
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
                  ],
                ),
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: ([VerifyStatus.checking, VerifyStatus.warning].contains(order.verify) ||
                      displayStatus != null ||
                      showPartnerAvatar)
                      ? MainAxisAlignment.spaceBetween
                      : MainAxisAlignment.end,
                  children: [
                    if ([VerifyStatus.checking, VerifyStatus.warning].contains(order.verify) &&
                        displayStatus == null &&
                        !showPartnerAvatar)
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

                    if (showPartnerAvatar)
                      Expanded(
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 16,
                              backgroundImage: appNetworkImage(headerCounterparty?.avatar ?? ''),
                              onBackgroundImageError: (_, __) {},
                              backgroundColor: Colors.grey.shade200,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                headerCounterparty?.username ?? '',
                                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      )
                    else if (!disableDate)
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

                    if (showPartnerAvatar && (!disableDate || displayStatus != null))
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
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
                            UnderlineText(
                              text: displayStatus!,
                              style: TextStyle(
                                color: AppColor.primary,
                                fontSize: 16,
                              ),
                              color: AppColor.secondary,
                            ),
                        ],
                      )
                    else if (displayStatus != null)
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
                                  _withoutEmptyLines(order.details!),
                                  style: TextStyle(fontSize: 12, color: AppColor.paragraph),
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                            ],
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
                            const SizedBox(height: 5),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Column(
                                  children: [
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
                                  ],
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(minHeight: 100),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.stretch,
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              order.title,
                                              style: const TextStyle(fontSize: 17),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            if (order.details != null && !hideListingDetails) ...[
                                              const SizedBox(height: 5),
                                              Text(
                                                _withoutEmptyLines(order.details!),
                                                style: TextStyle(fontSize: 12, color: AppColor.paragraph),
                                                maxLines: 3,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ],
                                            const SizedBox(height: 5),
                                            Row(
                                              children: [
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
                                                const SizedBox(width: 2),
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
                                            if (order.statusId == 14 && order.remindedTime != null && order.owner?.id == user.id && enableReminder)
                                              Padding(
                                                padding: const EdgeInsets.only(top: 10),
                                                child: Align(
                                                  alignment: Alignment.centerRight,
                                                  child: Text(
                                                    L10n.of(context)!.doerComplete,
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: AppColor.primary,
                                                    ),
                                                    textAlign: TextAlign.end,
                                                  ),
                                                ),
                                              ),
                                          ],
                                        ),
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: Text(
                                            formatPrice2(price: order.price),
                                            style: TextStyle(
                                              fontSize: 16,
                                              color: priceColor ?? AppColor.secondary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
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
                                if (buttonLeadingStatusLabel != null) ...[
                                  Text(
                                    buttonLeadingStatusLabel!,
                                    style: TextStyle(
                                      color: AppColor.error,
                                      fontSize: 14,
                                    ),
                                  ),
                                  const SizedBox(
                                    width: 10,
                                  ),
                                ],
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

/// 标题行右侧：合作者头像 + 用户名。
/// - [DealCounterpartyHeader.profile]：评价页等，点击进个人档案
/// - 传入 [order]：进行中点击进聊天；待评价／已评待对方评／[opensProfile] 时进个人档案
class DealCounterpartyHeader extends StatelessWidget {
  final Partner partner;
  final Order? order;
  final bool? isOwner;
  final bool opensProfile;

  const DealCounterpartyHeader({
    super.key,
    required this.partner,
    required this.order,
    required this.isOwner,
    this.opensProfile = false,
  });

  /// 仅展示并跳转个人档案（评价页等，无订单聊天上下文）。
  const DealCounterpartyHeader.profile({
    super.key,
    required this.partner,
  })  : order = null,
        isOwner = null,
        opensProfile = true;

  void _onTap(BuildContext context) {
    if (opensProfile ||
        order == null ||
        canOpenDealPartnerProfile(order!)) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => PartnerDetailsScreen(partner: partner),
        ),
      );
      return;
    }
    openDealChat(
      context,
      order: order!,
      partner: partner,
      isOwner: isOwner!,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _onTap(context),
      behavior: HitTestBehavior.opaque,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundImage: appNetworkImage(partner.avatar),
            onBackgroundImageError: (_, __) {},
            backgroundColor: Colors.grey.shade200,
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 120),
            child: Text(
              partner.username,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
