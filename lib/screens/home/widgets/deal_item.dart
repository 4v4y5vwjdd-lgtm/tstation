import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:timeago/timeago.dart' as timeago;

import '../../../config/definition.dart';
import '../../../enums/supported_locale.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../styles/color.dart';
import '../../../styles/text.dart';
import '../../../utils/deal.dart';
import '../../../utils/misc.dart';

class DealItem extends StatefulWidget {
  final Order order;
  final bool isLast;
  final void Function()? onTap;
  const DealItem({
    super.key,
    required this.order,
    required this.isLast,
    this.onTap,
  });

  @override
  State<DealItem> createState() => _DealItemState();
}

class _DealItemState extends State<DealItem> {
  String presetAddress = '';
  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        presetAddress = await getApproxLocByLang(widget.order, context);
      } catch (e) {
        if (context.mounted) {
          presetAddress = L10n.of(context)!.failDisplay;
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
        // Render for GestureDetector
        color: Colors.transparent,
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                      child: SizedBox(
                        child: Row(
                          children: [
                            Text(
                              DateTime.now().difference(widget.order.updateTime) >= const Duration(days: 7)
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
                              textAlign: TextAlign.end,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Row(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(17, 0, 12, 0),
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.9,
                    child: Text(
                      widget.order.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 20,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 150,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: Row(
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          height: 100,
                          width: 100,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: widget.order.thumbUrls.isEmpty && widget.order.imageUrls.isEmpty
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
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Row(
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
                        ),
                      ],
                    ),
                    const SizedBox(
                      width: 8,
                    ),
                    Flexible(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox(
                            width: MediaQuery.of(context).size.width * 0.51,
                            child: Wrap(
                              runSpacing: 8,
                              children: List.generate(
                                widget.order.categories.length,
                                (index) {
                                  return Container(
                                    decoration: BoxDecoration(
                                      color: AppColor.secondary,
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 4,
                                      horizontal: 8,
                                    ),
                                    margin: const EdgeInsets.only(right: 4),
                                    child: Text(
                                      widget.order.categories[index].name.get(
                                        AppLocalization.currentLocale ?? SupportedLocale.en,
                                      ),
                                      style: TextStyle(
                                        fontSize: 10.5,
                                        color: AppColor.paragraph,
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              // No circle dot icon in flutter default library
                              if (widget.order.address?.radius != 0 && widget.order.address != null) ...[
                                ColorFiltered(
                                  colorFilter: const ColorFilter.mode(
                                    AppColor.secondary,
                                    BlendMode.srcIn,
                                  ),
                                  child: Image.asset(
                                    'assets/images/circle-dot.png',
                                    height: 12,
                                  ),
                                ),
                              ] else ...[
                                const Icon(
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
                                    presetAddress == '' ? '...' : presetAddress,
                                    style: const TextStyle(
                                      fontSize: 14,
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
                        ],
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        widget.order.price < 10000
                            ? Row(
                                children: [
                                  UnderlineText(
                                    text: ('\$${NumberFormat('#,##0.##', 'en_US').format(widget.order.price)}')
                                        .split('.')[0],
                                    style: const TextStyle(
                                      fontSize: 20,
                                      color: AppColor.primary,
                                    ),
                                    color: AppColor.secondary,
                                  ),
                                  if (('\$${NumberFormat('#,##0.##', 'en_US').format(widget.order.price)}')
                                          .split('.')
                                          .length >
                                      1)
                                    UnderlineText(
                                      text:
                                          '.${('\$${NumberFormat('#,##0.##', 'en_US').format(widget.order.price)}').split('.')[1]}',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: AppColor.primary,
                                        height: 1.65,
                                      ),
                                      color: AppColor.secondary,
                                    ),
                                ],
                              )
                            : UnderlineText(
                                text: priceFormat(
                                  price: widget.order.price,
                                  locale: Localizations.localeOf(context).toString(),
                                  context: context,
                                ),
                                style: const TextStyle(
                                  fontSize: 20,
                                  color: AppColor.primary,
                                ),
                                color: AppColor.secondary,
                              ),
                      ],
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(
              height: 20,
            ),
            if (!widget.isLast) ...[
              const Divider(
                thickness: 1.1,
                height: 0,
              ),
            ]
          ],
        ),
      ),
    );
  }
}
