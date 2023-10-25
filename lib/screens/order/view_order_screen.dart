import 'package:flutter/material.dart';

import 'package:get_time_ago/get_time_ago.dart';
import 'package:material_dialogs/dialogs.dart';

import '../../enums/supported_locale.dart';
import '../../l10n/l10n.dart';
import '../../models/order.dart';
import '../../models/partner.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../styles/text.dart';
import '../../utils/dialog.dart';
import '../../utils/misc.dart';
import '../user_profile/deal_record/partner_details_screen.dart';

import '../user_profile/deal_record/post_deal_records_screen.dart';
import 'order_screen.dart';
import 'widgets/view_order_map/view_order_map.dart';

class ViewOrderScreen extends StatefulWidget {
  final Order order;
  final Text? floatingButtonText;
  final Function()? floatingButtonAction;
  final Color? floatingButtonColor;
  final Text? secondaryButtonText;
  final Function()? secondaryButtonAction;
  final Color? secondaryButtonColor;
  final String? btnDescription;
  final bool canEdit;
  const ViewOrderScreen({
    super.key,
    required this.order,
    this.floatingButtonText,
    this.floatingButtonAction,
    this.floatingButtonColor,
    this.secondaryButtonText,
    this.secondaryButtonAction,
    this.secondaryButtonColor,
    this.btnDescription,
    this.canEdit = false,
  });

  @override
  State<ViewOrderScreen> createState() => _ViewOrderScreenState();
}

class _ViewOrderScreenState extends State<ViewOrderScreen> {
  final GlobalKey<OrderMapState> _mapKey = GlobalKey<OrderMapState>();
  final TextEditingController _locationController = TextEditingController();
  late final int numberOfImg;
  late final priceHistoryLength = widget.order.priceHistory.length;
  late final bool hasSecondaryButton =
      widget.secondaryButtonColor != null || widget.secondaryButtonText != null || widget.secondaryButtonAction != null;
  late final hasMainFloatingButton =
      widget.floatingButtonColor != null || widget.floatingButtonText != null || widget.floatingButtonAction != null;
  String presetAddress = '';
  bool mapVisible = true;

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.order.address == null) {
        presetAddress = L10n.of(context)!.anyLocation;
      } else {
        try {
          presetAddress = (await widget.order.address!.getApproximateAddress()).name.zhHk!;
        } catch (_) {
          if (context.mounted) {
            presetAddress = L10n.of(context)!.failDisplay;
          }
        }
      }
      setState(() {});
    });
    numberOfImg = widget.order.imageUrls.length;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        setState(() {
          mapVisible = false;
        });
        Navigator.of(context).pop();
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          actions: widget.canEdit
              ? <Widget>[
                  PopupMenuButton<int>(
                    icon: const Icon(
                      Icons.more_vert,
                      color: Colors.white,
                    ),
                    position: PopupMenuPosition.under,
                    onSelected: (value) {
                      switch (value) {
                        case 0:
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) => OrderScreen(
                                order: widget.order,
                              ),
                            ),
                          );
                          return;
                        case 1:
                          Dialogs.materialDialog(
                            context: context,
                            title: '刪除任務',
                            msg: '確定刪除任務?',
                            actions: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceAround,
                                children: [
                                  SizedBox(
                                    width: MediaQuery.of(context).size.width * 0.32,
                                    height: 35,
                                    child: OutlinedButton(
                                      style: OutlinedButton.styleFrom(
                                        backgroundColor: Colors.transparent,
                                        foregroundColor: AppColor.paragraph,
                                      ),
                                      onPressed: () {
                                        Navigator.of(context).pop();
                                      },
                                      child: Text(
                                        '取消',
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    width: MediaQuery.of(context).size.width * 0.32,
                                    height: 35,
                                    child: ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        elevation: 0,
                                        backgroundColor: AppColor.error,
                                      ),
                                      onPressed: () async {
                                        await Order.delete(
                                          id: widget.order.id,
                                        ).then((value) {
                                          Navigator.of(context).pop();
                                          Navigator.of(context).pushReplacement(
                                            MaterialPageRoute(
                                              builder: (context) => const PostDealRecordsScreen(
                                                tabIndex: 0,
                                              ),
                                            ),
                                          );
                                        });
                                      },
                                      child: const Text(
                                        '確定',
                                        style: TextStyle(
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          );
                          return;
                        default:
                          return;
                      }
                    },
                    itemBuilder: (context) => [
                      const PopupMenuItem<int>(
                        value: 0,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.edit_document,
                              color: AppColor.primary,
                            ),
                            SizedBox(
                              width: 8,
                            ),
                            Text(
                              '更改任務',
                              style: TextStyle(
                                color: AppColor.primary,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const PopupMenuItem<int>(
                        value: 1,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.cancel_outlined,
                              color: AppColor.error,
                            ),
                            SizedBox(
                              width: 8,
                            ),
                            Text(
                              '刪除任務',
                              style: TextStyle(
                                color: AppColor.error,
                                fontSize: 15,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ]
              : null,
          leading: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios,
              color: Colors.white,
            ),
            onPressed: () {
              setState(() {
                mapVisible = false;
              });
              Navigator.of(context).pop();
            },
          ),
          title: Image.asset(
            'assets/images/icon_100.png',
            width: 40,
            height: 40,
          ),
          centerTitle: true,
        ),
        resizeToAvoidBottomInset: false,
        body: ScrollConfiguration(
          behavior: DisableScrollGlow(),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 230,
                  width: MediaQuery.of(context).size.width,
                  child: Stack(
                    alignment: Alignment.bottomLeft,
                    children: [
                      Positioned.fill(
                        child: widget.order.thumbUrl != null
                            ? GestureDetector(
                                onTap: () {
                                  imageViewer(
                                    context: context,
                                    imageUrls: [widget.order.thumbUrl],
                                  );
                                },
                                child: Image.network(
                                  widget.order.thumbUrl.toString(),
                                  fit: BoxFit.cover,
                                ),
                              )
                            : GestureDetector(
                                onTap: () {
                                  imageViewer(
                                    context: context,
                                    imageUrls: [widget.order.thumbUrl],
                                  );
                                },
                                child: Image.asset(
                                  'assets/images/default_background.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColor.primary.withOpacity(0.8),
                          borderRadius: const BorderRadius.only(
                            topRight: Radius.circular(5),
                          ),
                        ),
                        padding: const EdgeInsets.all(8),
                        child: Text(
                          widget.order.title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                Container(
                  height: 5,
                  color: AppColor.secondary,
                ),
                const SizedBox(
                  height: 5,
                ),
                SizedBox(
                  width: MediaQuery.of(context).size.width,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(10, 12, 0, 0),
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.7,
                          child: Row(
                            children: priceHistoryLength > 1 &&
                                    widget.order.priceHistory[priceHistoryLength - 2]['price']! < widget.order.price
                                ? [
                                    Text(
                                      L10n.of(context)!.taskFee,
                                      style: TextStyle(color: AppColor.paragraph),
                                      strutStyle: const StrutStyle(
                                        height: 1.4,
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 4,
                                    ),
                                    Text(
                                      '\$${widget.order.priceHistory[priceHistoryLength - 2]["price"]?.toStringAsFixed(2)}',
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 12,
                                        decoration: TextDecoration.lineThrough,
                                        height: 1.8,
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 4,
                                    ),
                                    UnderlineText(
                                      text: '\$${widget.order.price.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        color: AppColor.primary,
                                      ),
                                      color: AppColor.secondary,
                                    ),
                                    const SizedBox(
                                      width: 4,
                                    ),
                                    widget.order.price > 1000
                                        ? Text(
                                            priceEstimate(
                                              price: widget.order.price,
                                              locale: Localizations.localeOf(context).toString(),
                                              context: context,
                                            ),
                                            style: TextStyle(
                                              color: AppColor.paragraph,
                                              fontSize: 12,
                                            ),
                                          )
                                        : Container(),
                                  ]
                                : [
                                    Text(
                                      L10n.of(context)!.taskFee,
                                      style: TextStyle(color: AppColor.paragraph, fontSize: 16),
                                    ),
                                    const SizedBox(
                                      width: 4,
                                    ),
                                    UnderlineText(
                                      text: '\$${widget.order.price.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontSize: 20,
                                        color: AppColor.primary,
                                      ),
                                      color: AppColor.secondary,
                                    ),
                                    const SizedBox(
                                      width: 4,
                                    ),
                                    widget.order.price > 1000
                                        ? Text(
                                            priceEstimate(
                                              price: widget.order.price,
                                              locale: Localizations.localeOf(context).toString(),
                                              context: context,
                                            ),
                                            style: TextStyle(
                                              color: AppColor.paragraph,
                                              fontSize: 12,
                                            ),
                                          )
                                        : Container(),
                                  ],
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(0, 10, 10, 0),
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.2,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              SizedBox(
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.end,
                                  children: [
                                    const Icon(
                                      Icons.location_on,
                                      color: Colors.grey,
                                      size: 17,
                                    ),
                                    Text(
                                      presetAddress,
                                      style: const TextStyle(
                                        color: AppColor.primary,
                                        fontSize: 14,
                                      ),
                                      textAlign: TextAlign.end,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Text(
                                GetTimeAgo.parse(widget.order.createTime, pattern: 'yyyy-MM-dd'),
                                style: const TextStyle(
                                  fontSize: 10,
                                ),
                                textAlign: TextAlign.end,
                              ),
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),
                const SizedBox(
                  height: 8,
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.6,
                        child: Wrap(
                          runSpacing: 6,
                          spacing: 6,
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
                                child: Text(
                                  widget.order.categories[index].name.get(SupportedLocale.zhHk),
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 12,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                      Container(
                        decoration: BoxDecoration(
                          color: AppColor.primary,
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: TextButton(
                          style: TextButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: 4,
                              horizontal: 8,
                            ),
                            splashFactory: NoSplash.splashFactory,
                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                            foregroundColor: Colors.transparent,
                            minimumSize: const Size(0, 0),
                          ),
                          onPressed: () async {
                            Partner partner = (await Order.fetchOwnerData(id: widget.order.id))[0];
                            if (context.mounted) {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => PartnerDetailsScreen(partner: partner),
                                ),
                              );
                            }
                          },
                          child: Row(
                            children: [
                              const Icon(
                                Icons.person_sharp,
                                color: Colors.white,
                                size: 18,
                              ),
                              Text(
                                widget.order.ownerUsername,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            L10n.of(context)!.content,
                            style: TextStyle(
                              fontSize: 16,
                              color: AppColor.paragraph,
                            ),
                          ),
                          const SizedBox(
                            height: 5,
                          ),
                          if (widget.order.details != null) ...[
                            SizedBox(
                              width: MediaQuery.of(context).size.width * 0.9,
                              child: Text(
                                widget.order.details ?? '',
                                style: const TextStyle(color: AppColor.primary),
                                softWrap: true,
                              ),
                            ),
                          ] else ...[
                            Text(
                              L10n.of(context)!.notProvided,
                              style: const TextStyle(color: AppColor.primary),
                            ),
                          ]
                        ],
                      ),
                    ],
                  ),
                ),
                widget.order.imageUrls.isNotEmpty
                    ? Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            for (var img in widget.order.imageUrls.asMap().entries) ...[
                              GestureDetector(
                                onTap: () {
                                  imageViewer(
                                    context: context,
                                    initialImg: img,
                                    imageUrls: widget.order.imageUrls,
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.only(right: 8.0),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(5),
                                    child: SizedBox(
                                      height: 100,
                                      width: 100,
                                      child: Image.network(
                                        img.value.toString(),
                                        loadingBuilder: (context, child, loadingProgress) {
                                          if (loadingProgress == null) return child;
                                          return const Center(
                                            child: CircularProgressIndicator.adaptive(),
                                          );
                                        },
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ]
                          ],
                        ),
                      )
                    : Container(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                  child: widget.order.address?.fullAddress.get(SupportedLocale.zhHk) != null
                      ? SizedBox(
                          width: MediaQuery.of(context).size.width * 0.9,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              Text(
                                L10n.of(context)!.location,
                                style: TextStyle(
                                  fontSize: 16,
                                  color: AppColor.paragraph,
                                ),
                              ),
                              const SizedBox(
                                height: 5,
                              ),
                              Text(
                                widget.order.address!.fullAddress.get(SupportedLocale.zhHk),
                                style: const TextStyle(color: AppColor.primary),
                                maxLines: 2,
                              ),
                            ],
                          ),
                        )
                      : Container(),
                ),
                widget.order.address?.radius != 0 && widget.order.address != null
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                        child: Row(
                          children: [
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
                            const SizedBox(
                              width: 5,
                            ),
                            Text(
                              L10n.of(context)!.blueCircle,
                              style: TextStyle(color: AppColor.paragraph),
                            ),
                          ],
                        ),
                      )
                    : Container(),
                if (widget.order.address?.latitude != null && widget.order.address?.longitude != null) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(10, 10, 10, 6),
                    child: SizedBox(
                      height: 300,
                      width: MediaQuery.of(context).size.width,
                      child: Visibility(
                        visible: mapVisible,
                        child: ViewOrderMap(
                          key: _mapKey,
                          onAddressChanged: (address) {
                            setState(() {
                              _locationController.text = address.name;
                            });
                          },
                          order: widget.order,
                        ),
                      ),
                    ),
                  ),
                ],
                Column(
                  children: [
                    widget.btnDescription != null
                        ? Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Padding(
                                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                                child: Text(
                                  widget.btnDescription!,
                                  style: TextStyle(
                                    color: AppColor.paragraph,
                                    fontSize: 12,
                                    fontStyle: FontStyle.italic,
                                  ),
                                ),
                              ),
                            ],
                          )
                        : Container(),
                    Row(
                      mainAxisAlignment: hasMainFloatingButton && hasSecondaryButton
                          ? MainAxisAlignment.spaceEvenly
                          : MainAxisAlignment.center,
                      children: [
                        hasMainFloatingButton
                            ? Padding(
                                padding: const EdgeInsets.fromLTRB(0, 10, 0, 30),
                                child: SizedBox(
                                  width: hasSecondaryButton ? 150 : 300,
                                  child: FloatingActionButton.extended(
                                    // Disable scaling animation
                                    heroTag: null,
                                    elevation: 0,
                                    highlightElevation: 0,
                                    backgroundColor: widget.floatingButtonColor ?? AppColor.primary.withOpacity(0.7),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                    label: widget.floatingButtonText ?? Container(),
                                    onPressed: widget.floatingButtonAction,
                                  ),
                                ),
                              )
                            : Container(),
                        hasSecondaryButton
                            ? Padding(
                                padding: const EdgeInsets.fromLTRB(0, 10, 0, 30),
                                child: SizedBox(
                                  width: hasMainFloatingButton ? 150 : 300,
                                  child: FloatingActionButton.extended(
                                    // Disable scaling animation
                                    heroTag: null,
                                    elevation: 0,
                                    highlightElevation: 0,
                                    backgroundColor: widget.secondaryButtonColor ?? AppColor.primary.withOpacity(0.7),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                                    label: widget.secondaryButtonText ?? Container(),
                                    onPressed: widget.secondaryButtonAction,
                                  ),
                                ),
                              )
                            : Container(),
                      ],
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
