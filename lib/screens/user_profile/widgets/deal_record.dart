import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/text.dart';
import '../../../utils/misc.dart';

GetIt _getIt = GetIt.instance;

class DealRecord extends StatefulWidget {
  final Order order;
  final bool enableApplicantCount;
  final bool disableDate;
  final bool enableReminder;
  final String? displayStatus;
  final Function()? onTap;
  final List<Function()>? buttonsOnPressed;
  final List<Color>? buttonsColors;
  final List<String>? buttonsTexts;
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
  });

  @override
  State<DealRecord> createState() => _DealRecordState();
}

class _DealRecordState extends State<DealRecord> {
  User user = _getIt.get<User>();

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        alignment: Alignment.center,
        margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: const Color.fromRGBO(255, 255, 255, 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.18),
              spreadRadius: 1,
              blurRadius: 2,
              offset: const Offset(0, 0),
            ),
          ],
        ),
        // height: 195,
        padding: const EdgeInsets.fromLTRB(10, 20, 10, 15),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    // Image
                    Container(
                      height: 120,
                      width: 120,
                      decoration: BoxDecoration(
                        image: DecorationImage(
                          image: widget.order.imageUrls.isEmpty
                              ? const AssetImage('assets/images/default_post_icon.png')
                              : NetworkImage(
                                  widget.order.thumbUrls.isEmpty
                                      ? widget.order.imageUrls[0].toString()
                                      : widget.order.thumbUrls[0].toString(),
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
                      height: 13,
                    ),
                    // Username
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.person_sharp,
                          color: AppColor.paragraph,
                          size: 20,
                        ),
                        Text(
                          widget.order.ownerUsername,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(
                  width: 8,
                ),
                // Date
                Padding(
                  padding: const EdgeInsets.only(top: 8.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.54,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              widget.disableDate
                                  ? ''
                                  : DateTime.now().difference(widget.order.updateTime) >= const Duration(days: 7)
                                      ? DateFormat('yyyy-MM-dd').format(widget.order.updateTime)
                                      : timeago.format(
                                          widget.order.updateTime,
                                          locale: AppLocalization.currentLocale == SupportedLocale.en
                                              ? 'en'
                                              : AppLocalization.currentLocale == SupportedLocale.zhCn
                                                  ? 'zh_CN'
                                                  : 'zh',
                                        ),
                              style: const TextStyle(
                                fontSize: 10,
                              ),
                              strutStyle: const StrutStyle(
                                height: 1,
                              ),
                            ),
                            widget.displayStatus != null
                                ? Padding(
                                    padding: const EdgeInsets.only(left: 5),
                                    child: UnderlineText(
                                      text: widget.order.statusId == 12 &&
                                              widget.order.applicantsId?.length != null &&
                                              widget.order.applicantsId!.isNotEmpty &&
                                              user.id == widget.order.ownerId
                                          ? L10n.of(context)!.toBeAccepted
                                          : widget.displayStatus!.replaceAll(RegExp(r'\.'), ''),
                                      style: const TextStyle(
                                        color: AppColor.primary,
                                        fontSize: 13,
                                      ),
                                      color: AppColor.secondary,
                                    ),
                                  )
                                : Container(),
                          ],
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      // Title
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.54,
                        child: Text(
                          widget.order.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(
                        height: 10,
                      ),
                      // Categories
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.54,
                        child: Wrap(
                          runSpacing: 2.5,
                          spacing: 5,
                          children: [
                            for (var category in widget.order.categories) ...[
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
                        height: 12,
                      ),
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.54,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Location
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.34,
                              child: Column(
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      // No circle dot icon in flutter default library
                                      widget.order.address?.radius != 0 && widget.order.address != null
                                          ? Padding(
                                              padding: const EdgeInsets.only(top: 3.0),
                                              child: ColorFiltered(
                                                colorFilter: const ColorFilter.mode(
                                                  AppColor.secondary,
                                                  BlendMode.srcIn,
                                                ),
                                                child: Image.asset(
                                                  'assets/images/circle-dot.png',
                                                  height: 12,
                                                ),
                                              ),
                                            )
                                          : const Padding(
                                              padding: EdgeInsets.only(top: 3.5),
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
                                          widget.order.approxAddress ?? L10n.of(context)!.anyLocation,
                                          style: const TextStyle(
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
                                ],
                              ),
                            ),
                            // Price
                            Expanded(
                              child: Text(
                                priceFormat(
                                  price: widget.order.price,
                                  locale: Localizations.localeOf(context).toString(),
                                  context: context,
                                ),
                                style: TextStyle(
                                  fontSize: 15,
                                  color: AppColor.paragraph,
                                ),
                                textAlign: TextAlign.end,
                              ),
                            )
                          ],
                        ),
                      ),
                      widget.order.applicantsId != null &&
                              widget.order.applicantsId!.isNotEmpty &&
                              widget.enableApplicantCount
                          ? SizedBox(
                              width: MediaQuery.of(context).size.width * 0.58,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Container(
                                    height: 24,
                                    margin: const EdgeInsets.only(top: 3),
                                    padding: const EdgeInsets.symmetric(horizontal: 5),
                                    alignment: Alignment.center,
                                    decoration: BoxDecoration(
                                      color: AppColor.secondary,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Text(
                                      L10n.of(context)!.application(
                                        widget.order.applicantsId!.length +
                                            (widget.order.cancelApplicantsId?.length ?? 0),
                                      ),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColor.paragraph,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : Container(),
                      widget.order.statusId == 14 &&
                              widget.order.reminded &&
                              widget.order.ownerId == user.id &&
                              widget.enableReminder
                          ? Container(
                              padding: const EdgeInsets.only(top: 10),
                              width: MediaQuery.of(context).size.width * 0.58,
                              child: Text(
                                L10n.of(context)!.doerComplete,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColor.primary,
                                ),
                                textAlign: TextAlign.end,
                              ),
                            )
                          : Container(),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(
              height: 10,
            ),
            if (widget.buttonsOnPressed != null)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  for (int i = 0; i < widget.buttonsOnPressed!.length; i++) ...[
                    OutlinedButton(
                      onPressed: widget.buttonsOnPressed![i],
                      style: ButtonStyle(
                        shape: MaterialStateProperty.all(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8.0),
                          ),
                        ),
                        side: MaterialStateProperty.all(
                          BorderSide(
                            color: widget.buttonsColors![i],
                          ),
                        ),
                      ),
                      child: Text(
                        widget.buttonsTexts![i],
                        style: TextStyle(
                          color: widget.buttonsColors![i],
                          fontSize: 13,
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 5,
                    ),
                  ],
                ],
              )
          ],
        ),
      ),
    );
  }
}
