import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:get_time_ago/get_time_ago.dart';

import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';
import '../../../models/order.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../styles/text.dart';
import '../../../utils/price_estimate.dart';

GetIt _getIt = GetIt.instance;

class DealRecord extends StatefulWidget {
  final Order order;
  final bool enableApplicantCount;
  final bool disableDate;
  final bool enableReminder;
  final String? displayStatus;
  final Function()? onTap;
  const DealRecord({
    super.key,
    required this.order,
    this.enableApplicantCount = false,
    this.disableDate = false,
    this.enableReminder = false,
    this.displayStatus,
    this.onTap,
  });

  @override
  State<DealRecord> createState() => _DealRecordState();
}

class _DealRecordState extends State<DealRecord> {
  User user = _getIt.get<User>();
  String presetAddress = '';
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.order.address == null) {
        presetAddress = '任何位置';
      } else {
        try {
          presetAddress = (await widget.order.address!.getApproximateAddress()).name.get(
                context.mounted ? AppLocalization.currentLocale(context) : SupportedLocale.en,
              );
          presetAddress = (await widget.order.address!.getApproximateAddress()).name.get(
                context.mounted ? AppLocalization.currentLocale(context) : SupportedLocale.en,
              );
        } catch (e) {
          presetAddress = '未能顯示';
        }
      }
      if (mounted) {
        setState(() {});
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: widget.onTap,
      child: Container(
        alignment: Alignment.center,
        color: Colors.transparent,
        height: 180,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              height: widget.enableApplicantCount ||
                      (widget.order.statusId == 14 &&
                          widget.order.reminded &&
                          widget.order.ownerId == user.id &&
                          widget.enableReminder)
                  ? 165
                  : 150,
              child: Row(
                children: [
                  Column(
                    children: [
                      // Image
                      Container(
                        height: 120,
                        width: 120,
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: NetworkImage(
                              widget.order.thumbUrl.toString(),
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
                      SizedBox(
                        height: widget.enableApplicantCount ||
                                (widget.order.statusId == 14 &&
                                    widget.order.reminded &&
                                    widget.order.ownerId == user.id &&
                                    widget.enableReminder)
                            ? 13
                            : 8,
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
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.58,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Text(
                              widget.disableDate
                                  ? ''
                                  : GetTimeAgo.parse(
                                      widget.order.updateTime,
                                      pattern: 'yyyy-MM-dd',
                                    ),
                              style: const TextStyle(
                                fontSize: 10,
                              ),
                              strutStyle: const StrutStyle(
                                height: 1.5,
                              ),
                            ),
                            widget.displayStatus != null
                                ? Padding(
                                    padding: const EdgeInsets.only(left: 5),
                                    child: UnderlineText(
                                      text: widget.order.statusId == 12 &&
                                              widget.order.applicantsId?.length != null &&
                                              widget.order.acceptStatusId == null
                                          ? '待接受'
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
                        width: MediaQuery.of(context).size.width * 0.58,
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
                        width: MediaQuery.of(context).size.width * 0.58,
                        child: Wrap(
                          runSpacing: 5,
                          spacing: 5,
                          children: [
                            for (var category in widget.order.categories) ...[
                              Text(
                                '#${category.name.zhHk}',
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
                        width: MediaQuery.of(context).size.width * 0.58,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Location
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.38,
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
                                          presetAddress,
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
                                priceEstimate(widget.order.price, context),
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
                          ? Expanded(
                              child: SizedBox(
                                width: MediaQuery.of(context).size.width * 0.58,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Container(
                                      width: 60,
                                      height: 25,
                                      margin: const EdgeInsets.only(bottom: 12),
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: AppColor.secondary,
                                        borderRadius: BorderRadius.circular(5),
                                      ),
                                      child: Text(
                                        '${widget.order.applicantsId!.length.toString()}個申請',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: AppColor.paragraph,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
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
                              child: const Text(
                                '做者已完成',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColor.primary,
                                ),
                                textAlign: TextAlign.end,
                              ),
                            )
                          : Container(),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
