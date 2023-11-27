import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:intl/intl.dart';

import 'package:timeago/timeago.dart' as timeago;

import '../../config/definition.dart';
import '../../enums/sorting_order.dart';
import '../../enums/supported_locale.dart';
import '../../l10n/l10n.dart';
import '../../models/category.dart';
import '../../models/order.dart';
import '../../models/partner.dart';
import '../../models/search_query.dart';
import '../../models/user.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../screens/search/enums/sorting_option.dart';
import '../../screens/search/search_result_screen.dart';
import '../../screens/user_profile/deal_record/report_screen.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../styles/text.dart';
import '../../utils/deal.dart';
import '../../utils/dialog.dart';
import '../../utils/misc.dart';
import '../../utils/toast.dart';
import '../category/components/category_option.dart';
import '../popup_menu.dart';
import '../../screens/user_profile/deal_record/partner_details_screen.dart';
import '../../screens/order/widgets/view_order_map/view_order_map.dart';

GetIt _getIt = GetIt.instance;

class ViewOrderScreen extends StatefulWidget {
  final Order order;
  final Text? floatingButtonText;
  final Function()? floatingButtonAction;
  final Color? floatingButtonColor;
  final Text? secondaryButtonText;
  final Function()? secondaryButtonAction;
  final Color? secondaryButtonColor;
  final String? btnDescription;
  final bool deletable;
  final bool reportable;
  final bool reversePopup;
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
    this.deletable = false,
    this.reportable = false,
    this.reversePopup = false,
  });

  @override
  State<ViewOrderScreen> createState() => _ViewOrderScreenState();
}

class _ViewOrderScreenState extends State<ViewOrderScreen> {
  final User _user = _getIt.get<User>();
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
  List<PopupMenuItem> popupMenuButtons = [];

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future.delayed(Duration.zero, () {
        popupMenuButtons = [
          if (widget.floatingButtonText != null)
            PopupMenuItem(
              value: 0,
              onTap: () {
                widget.floatingButtonAction?.call();
              },
              child: Row(
                children: [
                  Text(
                    widget.floatingButtonText?.data ?? '',
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          if (widget.secondaryButtonText != null)
            PopupMenuItem(
              value: 1,
              onTap: () {
                widget.secondaryButtonAction?.call();
              },
              child: Row(
                children: [
                  Text(
                    widget.secondaryButtonText?.data ?? '',
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          if (widget.deletable)
            PopupMenuItem(
              value: 2,
              onTap: () {
                deleteDealDialog(
                  order: widget.order,
                  context: context,
                );
              },
              child: Row(
                children: [
                  Text(
                    L10n.of(context)!.deleteDeal,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
          if (widget.reportable)
            PopupMenuItem(
              value: 3,
              onTap: () {
                if (_user.isLoggedIn) {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ReportScreen(
                        order: widget.order,
                      ),
                    ),
                  );
                } else {
                  AppToast.warn(L10n.of(context)!.notLoggedIn);
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => const AuthenticationScreen(),
                    ),
                  );
                }
              },
              child: Row(
                children: [
                  Text(
                    L10n.of(context)!.report,
                    style: const TextStyle(
                      color: Colors.black,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
        ];
      });
      try {
        if (context.mounted) {
          presetAddress = await getApproxLocByLang(widget.order, context);
        }
      } catch (e) {
        if (context.mounted) {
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
          actions: popupMenuButtons.isNotEmpty
              ? <Widget>[
                  PopupMenu(
                    items: widget.reversePopup ? popupMenuButtons.reversed.toList() : popupMenuButtons,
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
                        child: GestureDetector(
                          onTap: () {
                            imageViewer(
                              context: context,
                              imageUrls: widget.order.imageUrls,
                            );
                          },
                          child: widget.order.imageUrls.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: widget.order.imageUrls[0].toString(),
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => const Center(
                                    child: CircularProgressIndicator(),
                                  ),
                                  fadeOutDuration: Duration.zero,
                                  fadeInDuration: Duration.zero,
                                )
                              : Image.asset('assets/images/default_post_icon.png'),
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
                                        height: 1,
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 4,
                                    ),
                                    Text(
                                      priceFormat(
                                        price: widget.order.priceHistory[priceHistoryLength - 2]['price']!,
                                        locale: Localizations.localeOf(context).toString(),
                                        context: context,
                                      ),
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
                                      text: NumberFormat('#,##0.##', 'en_US').format(widget.order.price),
                                      style: const TextStyle(
                                        fontSize: 20,
                                        color: AppColor.primary,
                                      ),
                                      color: AppColor.secondary,
                                    ),
                                    const SizedBox(
                                      width: 4,
                                    ),
                                    widget.order.price > 10000
                                        ? Text(
                                            priceFormat(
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
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 16,
                                      ),
                                      strutStyle: const StrutStyle(
                                        height: 1.5,
                                      ),
                                    ),
                                    const SizedBox(
                                      width: 4,
                                    ),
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
                                    const SizedBox(
                                      width: 4,
                                    ),
                                    widget.order.price > 10000
                                        ? Text(
                                            priceFormat(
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
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  const Icon(
                                    Icons.location_on,
                                    color: Colors.grey,
                                    size: 17,
                                  ),
                                  Flexible(
                                    child: Text(
                                      presetAddress,
                                      style: const TextStyle(
                                        color: AppColor.primary,
                                        fontSize: 14,
                                      ),
                                      maxLines: 2,
                                      textAlign: TextAlign.end,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: 5,
                              ),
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
                              Category category = widget.order.categories[index];
                              return GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (context) => SearchResultScreen(
                                        query: SearchQuery(
                                          categories: [
                                            CategoryOption(
                                              id: category.id,
                                              name: category.name,
                                              type: category.type,
                                            ),
                                          ],
                                          radius: 0,
                                          sortingOptions:
                                              Map.fromIterable(SortingOption.values, value: (e) => SortingOrder.none),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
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
                                        .get(AppLocalization.currentLocale ?? SupportedLocale.en),
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 12,
                                    ),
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
                            if (_user.isLoggedIn) {
                              Partner partner = (await Order.fetchOwnerData(id: widget.order.id))[0];
                              if (context.mounted) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => PartnerDetailsScreen(
                                      partner: partner,
                                      isUser: widget.order.ownerId == _user.id,
                                    ),
                                  ),
                                );
                              }
                            } else {
                              AppToast.warn(L10n.of(context)!.notLoggedIn);
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const AuthenticationScreen(),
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
                                        widget.order.thumbUrls.isEmpty || widget.order.thumbUrls == []
                                            ? img.value.toString()
                                            : widget.order.thumbUrls[img.key].toString(),
                                        loadingBuilder: (context, child, loadingProgress) {
                                          if (loadingProgress == null) return child;
                                          return const Center(
                                            child: CircularProgressIndicator(),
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
                                widget.order.address!.fullAddress.get(AppLocalization.currentLocale!),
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
                            Expanded(
                              child: Text(
                                L10n.of(context)!.blueCircle,
                                style: TextStyle(color: AppColor.paragraph),
                              ),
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
