import 'package:flutter/material.dart';

import 'package:carousel_slider/carousel_slider.dart';
import 'package:get_time_ago/get_time_ago.dart';

import '../../enums/supported_locale.dart';
import '../../l10n/l10n.dart';
import '../../models/order.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../styles/text.dart';
import '../../utils/price_estimate.dart';

import 'widgets/view_order_map/view_order_map.dart';

class ViewOrderScreen extends StatefulWidget {
  final Order order;
  final Text? floatingButtonText;
  final Function()? floatingButtonAction;
  final Color? floatingButtonColor;
  final Text? secondaryButtonText;
  final Function()? secondaryButtonAction;
  final Color? secondaryButtonColor;
  const ViewOrderScreen({
    super.key,
    required this.order,
    this.floatingButtonText,
    this.floatingButtonAction,
    this.floatingButtonColor,
    this.secondaryButtonText,
    this.secondaryButtonAction,
    this.secondaryButtonColor,
  });

  @override
  State<ViewOrderScreen> createState() => _ViewOrderScreenState();
}

class _ViewOrderScreenState extends State<ViewOrderScreen> {
  final GlobalKey<OrderMapState> _mapKey = GlobalKey<OrderMapState>();
  final TextEditingController _locationController = TextEditingController();
  final CarouselController _carouselController = CarouselController();
  late final int numberOfImg;
  late final priceHistoryLength = widget.order.priceHistory.length;
  late final bool hasSecondaryButton = widget.secondaryButtonColor != null ||
      widget.secondaryButtonText != null ||
      widget.secondaryButtonAction != null;
  late final hasMainFloatingButton = widget.floatingButtonColor != null ||
      widget.floatingButtonText != null ||
      widget.floatingButtonAction != null;
  String presetAddress = '';

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (widget.order.address == null) {
        presetAddress = L10n.of(context)!.anyLocation;
      } else {
        try {
          presetAddress =
              (await widget.order.address!.getApproximateAddress()).name.zhHk!;
        } catch (_) {
          presetAddress = L10n.of(context)!.failDisplay;
        }
      }
      setState(() {});
    });
    numberOfImg = widget.order.imageUrls.length;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final word = L10n.of(context);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
          ),
          onPressed: () {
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
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Align(
        alignment: Alignment.bottomCenter,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          mainAxisAlignment: hasMainFloatingButton && hasSecondaryButton
              ? MainAxisAlignment.spaceEvenly
              : MainAxisAlignment.center,
          children: [
            hasMainFloatingButton
                ? SizedBox(
                    width: hasSecondaryButton ? 150 : 300,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 0, 0, 40),
                      child: FloatingActionButton.extended(
                        // Disable scaling animation
                        heroTag: null,
                        elevation: 0,
                        backgroundColor: widget.floatingButtonColor ??
                            AppColor.primary.withOpacity(0.7),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5)),
                        label: widget.floatingButtonText ?? Container(),
                        onPressed: widget.floatingButtonAction,
                      ),
                    ),
                  )
                : Container(),
            hasSecondaryButton
                ? SizedBox(
                    width: hasMainFloatingButton ? 150 : 300,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(0, 0, 0, 40),
                      child: FloatingActionButton.extended(
                        // Disable scaling animation
                        heroTag: null,
                        elevation: 0,
                        backgroundColor: widget.secondaryButtonColor ??
                            AppColor.primary.withOpacity(0.7),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(5)),
                        label: widget.secondaryButtonText ?? Container(),
                        onPressed: widget.secondaryButtonAction,
                      ),
                    ),
                  )
                : Container(),
          ],
        ),
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                height: 200,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: widget.order.thumbUrl != null
                          ? Image.network(
                              widget.order.thumbUrl.toString(),
                              fit: BoxFit.cover,
                            )
                          : Image.asset(
                              'assets/images/default_background.png',
                              fit: BoxFit.cover,
                            ),
                    ),
                    Positioned(
                      bottom: 0,
                      left: 0,
                      child: Container(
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
                                  widget.order.priceHistory[
                                          priceHistoryLength - 2]['price']! <
                                      widget.order.price
                              ? [
                                  Text(
                                    word!.taskFee,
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
                                    text:
                                        '\$${widget.order.price.toStringAsFixed(2)}',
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
                                              widget.order.price, context),
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 12,
                                          ),
                                        )
                                      : Container(),
                                ]
                              : [
                                  Text(
                                    word!.taskFee,
                                    style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 16),
                                  ),
                                  const SizedBox(
                                    width: 4,
                                  ),
                                  UnderlineText(
                                    text:
                                        '\$${widget.order.price.toStringAsFixed(2)}',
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
                                              widget.order.price, context),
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
                              GetTimeAgo.parse(widget.order.createTime,
                                  pattern: 'yyyy-MM-dd'),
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
                                widget.order.categories[index].name
                                    .get(SupportedLocale.zhHk),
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
                      padding: const EdgeInsets.symmetric(
                        vertical: 4,
                        horizontal: 8,
                      ),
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
                            ),
                          ),
                        ],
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
                          word.content,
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
                            word.notProvided,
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
                          for (var img
                              in widget.order.imageUrls.asMap().entries) ...[
                            GestureDetector(
                              onTap: () {
                                showDialog(
                                  barrierColor: Colors.black.withOpacity(0.45),
                                  context: context,
                                  builder: (context) {
                                    return Dialog(
                                      alignment: Alignment.center,
                                      backgroundColor: Colors.transparent,
                                      shadowColor: Colors.transparent,
                                      insetPadding: const EdgeInsets.symmetric(
                                          horizontal: 4.0),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          IconButton(
                                            splashColor: Colors.transparent,
                                            onPressed: numberOfImg > 1
                                                ? () {
                                                    _carouselController
                                                        .previousPage();
                                                  }
                                                : null,
                                            icon: Icon(
                                              Icons.arrow_back_ios,
                                              color: numberOfImg > 1
                                                  ? Colors.white
                                                  : Colors.transparent,
                                            ),
                                          ),
                                          Stack(
                                            children: [
                                              SizedBox(
                                                width: MediaQuery.of(context)
                                                        .size
                                                        .width *
                                                    0.74,
                                                height: MediaQuery.of(context)
                                                        .size
                                                        .height *
                                                    0.55,
                                                child: Center(
                                                  child: CarouselSlider(
                                                    carouselController:
                                                        _carouselController,
                                                    items: [
                                                      for (var img in widget
                                                          .order.imageUrls)
                                                        Image.network(
                                                          img.toString(),
                                                          fit: BoxFit.contain,
                                                        ),
                                                    ],
                                                    options: CarouselOptions(
                                                      scrollPhysics: numberOfImg >
                                                              1
                                                          ? const AlwaysScrollableScrollPhysics()
                                                          : const NeverScrollableScrollPhysics(),
                                                      height:
                                                          MediaQuery.of(context)
                                                                  .size
                                                                  .height *
                                                              0.5,
                                                      initialPage: img.key,
                                                      viewportFraction: 1,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                              Positioned(
                                                top: 0,
                                                right: 0,
                                                child: Container(
                                                  padding: EdgeInsets.zero,
                                                  height: 25,
                                                  width: 25,
                                                  child: TextButton(
                                                    style: TextButton.styleFrom(
                                                      padding: EdgeInsets.zero,
                                                      splashFactory: NoSplash
                                                          .splashFactory,
                                                    ),
                                                    onPressed: () {
                                                      Navigator.of(context)
                                                          .pop();
                                                    },
                                                    child: const Icon(
                                                      Icons.cancel_outlined,
                                                      color: AppColor.primary,
                                                      size: 35,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          IconButton(
                                            splashColor: Colors.transparent,
                                            onPressed: numberOfImg > 1
                                                ? () {
                                                    _carouselController
                                                        .nextPage();
                                                  }
                                                : null,
                                            icon: Icon(
                                              Icons.arrow_forward_ios,
                                              color: numberOfImg > 1
                                                  ? Colors.white
                                                  : Colors.transparent,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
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
                child: widget.order.address?.fullAddress
                            .get(SupportedLocale.zhHk) !=
                        null
                    ? SizedBox(
                        width: MediaQuery.of(context).size.width * 0.9,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Text(
                              word.location,
                              style: TextStyle(
                                fontSize: 16,
                                color: AppColor.paragraph,
                              ),
                            ),
                            const SizedBox(
                              height: 5,
                            ),
                            Text(
                              widget.order.address!.fullAddress
                                  .get(SupportedLocale.zhHk),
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
                            word.blueCircle,
                            style: TextStyle(color: AppColor.paragraph),
                          ),
                        ],
                      ),
                    )
                  : Container(),
              if (widget.order.address?.latitude != null &&
                  widget.order.address?.longitude != null) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 10, 10, 0),
                  child: SizedBox(
                    height: 300,
                    width: MediaQuery.of(context).size.width,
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
              ],
              SizedBox(
                height: hasMainFloatingButton || hasSecondaryButton ? 100 : 30,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
