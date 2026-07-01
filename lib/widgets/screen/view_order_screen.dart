import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:custom_will_pop_scope/custom_will_pop_scope.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:photo_view/photo_view_gallery.dart';

import '../../config/definition.dart';
import '../../enums/order_type.dart';
import '../../enums/page_component.dart';
import '../../enums/sorting_order.dart';
import '../../enums/supported_locale.dart';
import '../../enums/verify_status.dart';
import '../../l10n/l10n.dart';
import '../../models/chat_conversation.dart';
import '../../models/order.dart';
import '../../models/partner.dart';
import '../../models/search_query.dart';
import '../../models/tag.dart';
import '../../models/user.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../screens/search/enums/sorting_option.dart';
import '../../screens/search/search_result_screen.dart';
import '../../screens/user_profile/deal_record/partner_details_screen.dart';
import '../../screens/user_profile/deal_record/report_screen.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../../styles/material_icon_assets.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/common.dart';
import '../../utils/dialog.dart';
import '../../utils/location.dart';
import '../../utils/misc.dart';
import '../../utils/order_route_helper.dart';
import '../../utils/package.dart';
import '../../utils/security_guard.dart';
import '../../utils/share_util.dart';
import '../../utils/toast.dart';
import '../composes/expand_info_text.dart';
import '../deal/applicant_requirements.dart';
import '../navigation.dart';
import '../popup_menu.dart';
import '../rule_detail_screen.dart';
import '../small_icon_text_button.dart';
import '../view_order_map.dart';
import 'order_chat_screen.dart';

GetIt _getIt = GetIt.instance;

/// Generic screen for viewing a single order
class ViewOrderScreen extends StatefulWidget {
  final Order order;
  final Text? floatingButtonText;
  final Function()? floatingButtonAction;
  final Color? floatingButtonColor;
  final Text? secondaryButtonText;
  final Function()? secondaryButtonAction;
  final Color? secondaryButtonColor;
  final String? btnDescription;
  final bool enableShare;
  final bool deletable;
  final bool reportable;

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
    this.enableShare = true,
    this.deletable = false,
    this.reportable = false,
  });

  @override
  State<ViewOrderScreen> createState() => _ViewOrderScreenState();
}

class _ViewOrderScreenState extends State<ViewOrderScreen> {
  final User _user = _getIt.get<User>();
  final GlobalKey<ViewOrderMapState> _mapKey = GlobalKey<ViewOrderMapState>();
  late final int numberOfImg;
  late final priceHistoryLength = widget.order.priceHistory.length;
  late final bool hasSecondaryButton = widget.secondaryButtonColor != null &&
      widget.secondaryButtonText != null &&
      widget.secondaryButtonAction != null;
  late final hasMainFloatingButton = widget.floatingButtonColor != null &&
      widget.floatingButtonText != null &&
      widget.floatingButtonAction != null;
  bool mapVisible = true;
  List<PopupMenuEntry> popupMenuButtons = [];
  bool isFavorite = false;
  late bool applied = widget.order.applicantsId != null &&
      widget.order.applicantsId!.isNotEmpty;

  bool _showLiveKmHint = false;
  String _kmToEnter = '0.000';
  Timer? _kmTimer;

  bool _inRangeHintShown = false;

  bool _acceptButtonDisabled = false;

  int get _applyRadiusMeters => widget.order.address?.radius ?? 0;

  bool get _isOrderOwner =>
      _user.isLoggedIn && _user.id == widget.order.owner?.id;

  /// 仅「接任務」类主按钮需校验 800m；发单人编辑/发布等不走申请距离逻辑。
  bool get _shouldCheckApplyRangeOnMainButton =>
      hasMainFloatingButton &&
          !_isOrderOwner &&
          widget.order.address != null &&
          widget.order.address!.radius != 0 &&
          widget.order.address!.latitude != null &&
          widget.order.address!.longitude != null;

  bool _isWithinApplyRange(double userLat, double userLng) {
    final addr = widget.order.address!;
    return isWithinOrderApplyRange(
      userLat: userLat,
      userLng: userLng,
      orderLat: addr.latitude!,
      orderLng: addr.longitude!,
      radiusMeters: _applyRadiusMeters,
    );
  }

  String _kmRemainingToEnter(double userLat, double userLng) {
    final addr = widget.order.address!;
    return kmRemainingToEnterOrderRange(
      userLat: userLat,
      userLng: userLng,
      orderLat: addr.latitude!,
      orderLng: addr.longitude!,
      radiusMeters: _applyRadiusMeters,
    );
  }

  Future<void> _updateKmToEnter() async {
    if (!mounted ||
        widget.order.address?.latitude == null ||
        widget.order.address?.longitude == null) return;
    try {
      final position = await getCurrentPosition();
      if (position == null || !mounted) return;
      if (!mounted) return;
      if (_isWithinApplyRange(position.latitude, position.longitude)) {
        // 已走进范围内：切换为「已进入范围」提示，停止定时器，恢复按钮可点
        _kmTimer?.cancel();
        setState(() {
          _showLiveKmHint = false;
          _inRangeHintShown = true;
          _acceptButtonDisabled = false;
        });
      } else {
        setState(() => _kmToEnter = _kmRemainingToEnter(
          position.latitude,
          position.longitude,
        ));
      }
    } catch (_) {}
  }

  Future<void> _onFloatingButtonPressed() async {
    if (hasMainFloatingButton && !_user.isLoggedIn) {
      AppToast.warn(L10n.of(context)!.notLoggedIn);
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const AuthenticationScreen(),
        ),
      );
      return;
    }

    if (!_shouldCheckApplyRangeOnMainButton) {
      widget.floatingButtonAction?.call();
      return;
    }

    context.loaderOverlay.show();
    try {
      final position = await getCurrentPosition();
      if (!mounted) return;
      context.loaderOverlay.hide();

      if (position == null) {
        setState(() => _acceptButtonDisabled = true);
        widget.floatingButtonAction?.call();
        return;
      }

      if (!_isWithinApplyRange(position.latitude, position.longitude)) {
        // 超出范围：弹窗 + 页面提示实时公里数（与地图圈 radius 米一致）
        final initialKm = _kmRemainingToEnter(
          position.latitude,
          position.longitude,
        );
        setState(() {
          _showLiveKmHint = true;
          _kmToEnter = initialKm;
          _acceptButtonDisabled = true;
        });
        _kmTimer?.cancel();
        _kmTimer = Timer.periodic(
            const Duration(seconds: 2), (_) => _updateKmToEnter());
        showKmToEnterRangeStaticDialog(context, initialKm);
      } else {
        // 在范围内：改提示并同时发起申请
        setState(() {
          _inRangeHintShown = true;
          _acceptButtonDisabled = true;
        });
        widget.floatingButtonAction?.call();
      }
    } catch (_) {
      if (mounted) context.loaderOverlay.hide();
      if (mounted) {
        setState(() => _acceptButtonDisabled = true);
        widget.floatingButtonAction?.call();
      }
    }
  }

  @override
  void dispose() {
    _kmTimer?.cancel();
    registerApplyFlowDialogDismissed(null);
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    registerApplyFlowDialogDismissed(() {
      // 超出范围等待进圈时：其他弹窗关闭也不要误恢复接任务按钮
      if (!mounted || _showLiveKmHint) return;
      setState(() => _acceptButtonDisabled = false);
    });
    Global.dealUpdateTime = widget.order.updateTime;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      List<Map<String, dynamic>> favorites =
      (await User.fetchFavorites(context));
      for (var favorite in favorites) {
        if (favorite['id'] == widget.order.id) {
          isFavorite = true;
          break;
        }
      }
      setState(() {});
      await Future.delayed(
        const Duration(seconds: 1),
      );
      if (!mounted) return;
      context.loaderOverlay.hide();
    });
    Future.delayed(Duration.zero, () {
      popupMenuButtons = [
        if (widget.floatingButtonAction != null) ...[
          const PopupMenuDivider(
            height: 5,
          ),
          PopupMenuItem(
            value: 0,
            onTap: () {
              if (_acceptButtonDisabled) return;
              if (hasMainFloatingButton) {
                _onFloatingButtonPressed();
              } else {
                widget.floatingButtonAction?.call();
              }
            },
            child: Row(
              children: [
                Text.rich(
                  TextSpan(
                    text: widget.floatingButtonText?.data ?? '',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (widget.secondaryButtonAction != null) ...[
          const PopupMenuDivider(
            height: 5,
          ),
          PopupMenuItem(
            value: 1,
            onTap: () {
              widget.secondaryButtonAction?.call();
            },
            child: Row(
              children: [
                Text.rich(
                  TextSpan(
                    text: widget.secondaryButtonText?.data ?? '',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (widget.deletable) ...[
          const PopupMenuDivider(
            height: 5,
          ),
          PopupMenuItem(
            value: 2,
            onTap: () {
              deleteDealDialog(
                context: context,
                order: widget.order,
              );
            },
            child: Row(
              children: [
                Text.rich(
                  TextSpan(
                    text: L10n.of(context)!.deleteDeal,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
        if (widget.reportable) ...[
          const PopupMenuDivider(
            height: 5,
          ),
          PopupMenuItem(
            value: 3,
            onTap: () async {
              Partner? owner =
              await Partner.fetchPartnerById(widget.order.owner!.id);
              if (_user.isLoggedIn) {
                if (!mounted) return;
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ReportScreen(
                      order: widget.order,
                      partner: owner,
                      type: ReportType.deal,
                    ),
                  ),
                );
              } else {
                if (!mounted) return;
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => const AuthenticationScreen(),
                  ),
                );
              }
            },
            child: Row(
              children: [
                Text.rich(TextSpan(children: [
                  TextSpan(
                    text: L10n.of(context)!.report,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                ])),
              ],
            ),
          ),
        ],
        if (widget.order.statusId == 12 &&
            _user.id == widget.order.owner?.id) ...[
          const PopupMenuDivider(
            height: 5,
          ),
          PopupMenuItem(
            value: 4,
            onTap: () async {
              final formKey = GlobalKey<FormState>();

              if (applied || (widget.order.cancelRecord?.isNotEmpty ?? false)) {
                final TextEditingController controller =
                TextEditingController();
                closeDealDialog(
                  context: context,
                  controller: controller,
                  formKey: formKey,
                  order: widget.order,
                );
              } else {
                unpublishDealDialog(
                  order: widget.order,
                  context: context,
                );
              }
            },
            child: Row(
              children: [
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: applied ||
                            (widget.order.cancelRecord?.isNotEmpty ?? false)
                            ? L10n.of(context)!.userCloseDeal
                            : L10n.of(context)!.unpublish,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
        const PopupMenuDivider(
          height: 5,
        ),
        PopupMenuItem(
          value: 5,
          onTap: () {
            final ruleTitle = Global.settings['deal_rules']
            ?[PageComponent.title]
                ?.get(AppLocalization.currentLocale!) ??
                '';
            final details = Global.settings['deal_rules']
            ?[PageComponent.details]
                ?.get(AppLocalization.currentLocale!) ??
                '';
            final rules = jsonDecode(details);
            Navigator.of(context).push(MaterialPageRoute(
                builder: (_) =>
                    RuleDetailScreen(title: ruleTitle, rules: rules)));
          },
          child: Row(
            children: [
              Text.rich(TextSpan(children: [
                TextSpan(
                  text: L10n.of(context)!.playExplain,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ])),
            ],
          ),
        ),
      ];
      popupMenuButtons.removeAt(0);
    });
    numberOfImg = widget.order.imageUrls.length;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final ruleTitle = Global.settings['deal_rules']?[PageComponent.title]
        ?.get(AppLocalization.currentLocale!) ??
        '';
    final details = Global.settings['deal_rules']?[PageComponent.details]
        ?.get(AppLocalization.currentLocale!) ??
        '';
    final rules = jsonDecode(details);
    final isOwner = _user.id == widget.order.owner!.id;
    return CustomWillPopScope(
      onWillPop: () async {
        setState(() {
          mapVisible = false;
        });

        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: AppColor.primary,
          actions: popupMenuButtons.isNotEmpty
              ? <Widget>[
            // 分享按钮
            if (!isOwner)
              IconButton(
                onPressed: () =>
                    ShareUtil.shareOrder(context, order: widget.order),
                icon: Icon(
                  Icons.share,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            PopupMenu(
              items: popupMenuButtons,
            ),
          ]
              : [
            IconButton(
              onPressed: () =>
                  ShareUtil.shareOrder(context, order: widget.order),
              icon: Icon(
                Icons.share,
                color: Colors.white,
                size: 20,
              ),
            ),
          ],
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
            dotenv.env['APP_ICON']!,
            width: 35,
            height: 35,
            errorBuilder: (context, error, stackTrace) => Image.asset(
              'assets/images/icon_108x108.png',
              width: 35,
              height: 35,
            ),
          ),
          centerTitle: true,
        ),
        body: SafeArea(
            child: Stack(
              children: [
                ScrollConfiguration(
                  behavior: DisableScrollGlow(),
                  child: SizedBox(
                    height: MediaQuery.of(context).size.height,
                    child: SingleChildScrollView(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (widget.order.imageUrls.isNotEmpty) ...[
                            SizedBox(
                              height: 230,
                              width: MediaQuery.of(context).size.width,
                              child: Stack(
                                alignment: Alignment.bottomLeft,
                                children: [
                                  Positioned.fill(
                                    child: GestureDetector(
                                      onTap: () {
                                        if (widget.order.imageUrls.isNotEmpty) {
                                          Navigator.of(context).push(
                                            PageRouteBuilder(
                                              opaque: false,
                                              barrierColor:
                                              Colors.black.withOpacity(0.7),
                                              pageBuilder: (context, animation,
                                                  secondaryAnimation) =>
                                                  Stack(
                                                    children: [
                                                      Padding(
                                                        padding: const EdgeInsets.only(
                                                            top: 80,
                                                            left: 16,
                                                            right: 16,
                                                            bottom: 80),
                                                        child: PhotoViewGallery.builder(
                                                          backgroundDecoration:
                                                          const BoxDecoration(
                                                              color: Colors
                                                                  .transparent),
                                                          itemCount: widget
                                                              .order.imageUrls.length,
                                                          scrollPhysics:
                                                          const BouncingScrollPhysics(),
                                                          builder: (context, index) =>
                                                              PhotoViewGalleryPageOptions
                                                                  .customChild(
                                                                minScale: 0.7,
                                                                maxScale: 3.5,
                                                                child: Stack(
                                                                  children: [
                                                                    GestureDetector(
                                                                      onTap: () =>
                                                                          Navigator.of(
                                                                              context)
                                                                              .pop(),
                                                                      child: Container(
                                                                          color: Colors
                                                                              .transparent),
                                                                    ),
                                                                    Center(
                                                                      child: appImage(
                                                                        widget
                                                                            .order
                                                                            .imageUrls[
                                                                        index]
                                                                            .toString(),
                                                                      ),
                                                                    )
                                                                  ],
                                                                ),
                                                              ),
                                                          loadingBuilder:
                                                              (context, event) =>
                                                          const Center(
                                                            child:
                                                            CircularProgressIndicator(),
                                                          ),
                                                        ),
                                                      ),
                                                      Positioned(
                                                        top: 20,
                                                        right: 10,
                                                        child: SafeArea(
                                                            child: TextButton(
                                                              onPressed: () {
                                                                Navigator.of(context).pop();
                                                              },
                                                              style: TextButton.styleFrom(
                                                                tapTargetSize:
                                                                MaterialTapTargetSize
                                                                    .shrinkWrap,
                                                                minimumSize:
                                                                const Size(0, 0),
                                                              ),
                                                              child: const Icon(
                                                                Icons.close,
                                                                color: Colors.white,
                                                              ),
                                                            )),
                                                      )
                                                    ],
                                                  ),
                                            ),
                                          );
                                        }
                                      },
                                      child: CachedNetworkImage(
                                        httpHeaders: getImageHeaders(),
                                        imageUrl:
                                        widget.order.imageUrls[0].toString(),
                                        fit: BoxFit.cover,
                                        placeholder: (context, url) => const Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                        fadeOutDuration: Duration.zero,
                                        fadeInDuration: Duration.zero,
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
                              margin: const EdgeInsets.only(bottom: 20),
                              height: 5,
                              color: AppColor.secondary,
                            ),
                          ] else ...[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(10, 25, 10, 15),
                              child: Text(
                                widget.order.title,
                                style: TextStyle(
                                  color: AppColor.primary,
                                  fontSize: 24,
                                ),
                              ),
                            ),
                          ],
                          if (widget.order.statusId == 35) ...[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(10, 0, 0, 15),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.dangerous,
                                    color: AppColor.error,
                                    size: 20,
                                  ),
                                  const SizedBox(
                                    width: 3,
                                  ),
                                  Text(
                                    L10n.of(context)!.dealDeleted,
                                    style: TextStyle(
                                      color: AppColor.error,
                                      fontSize: 14,
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ] else if (widget.order.verify ==
                              VerifyStatus.warning) ...[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(10, 0, 0, 15),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.warning_rounded,
                                    color: AppColor.warning,
                                    size: 20,
                                  ),
                                  const SizedBox(
                                    width: 3,
                                  ),
                                  ExpandableInfoText(
                                    text: widget.order.owner?.id != _user.id
                                        ? L10n.of(context)!.dealWarned
                                        : L10n.of(context)!.dealWarnedEdit,
                                    popupText: widget.order.warningComment ?? '',
                                    textStyle: TextStyle(
                                      color: AppColor.warning,
                                      fontSize: 14,
                                    ),
                                    popupTextStyle: TextStyle(
                                      color: AppColor.primary,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ] else if (widget.order.verify ==
                              VerifyStatus.checking) ...[
                            Padding(
                              padding: const EdgeInsets.fromLTRB(10, 0, 0, 15),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.warning_rounded,
                                    color: AppColor.warning,
                                    size: 20,
                                  ),
                                  const SizedBox(
                                    width: 3,
                                  ),
                                  ExpandableInfoText(
                                    text: L10n.of(context)!.underReview,
                                    popupText: widget.order.warningComment ?? '',
                                    textStyle: TextStyle(
                                      color: AppColor.warning,
                                      fontSize: 14,
                                    ),
                                    popupTextStyle: TextStyle(
                                      color: AppColor.primary,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  SizedBox(
                                    width: MediaQuery.of(context).size.width * 0.68,
                                    child: Row(
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: priceHistoryLength > 1 &&
                                          widget.order.priceHistory[
                                          priceHistoryLength - 2]
                                          ['price']! <
                                              widget.order.price
                                          ? [
                                        Text(
                                          L10n.of(context)!.rewardAmount,
                                          style: TextStyle(
                                              color: AppColor.title),
                                          strutStyle: const StrutStyle(
                                            height: 1,
                                          ),
                                        ),
                                        const SizedBox(
                                          width: 4,
                                        ),
                                        Text(
                                          '${getCurrencySymbol()}${currency.format(widget.order.priceHistory[priceHistoryLength - 2]['price']!)}',
                                          style: TextStyle(
                                            color: AppColor.paragraph,
                                            fontSize: 12,
                                            decoration:
                                            TextDecoration.lineThrough,
                                            height: 1.8,
                                          ),
                                        ),
                                        const SizedBox(
                                          width: 4,
                                        ),
                                        Text(
                                          ('${getCurrencySymbol()}${currency.format(widget.order.price)}')
                                              .split('.')[0],
                                          style: TextStyle(
                                            fontSize: 20,
                                            color: AppColor.secondary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        if (('${getCurrencySymbol()}${currency.format(widget.order.price)}')
                                            .split('.')
                                            .length >
                                            1)
                                          Text(
                                            '.${('${getCurrencySymbol()}${currency.format(widget.order.price)}').split('.')[1]}',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: AppColor.secondary,
                                              fontWeight: FontWeight.w600,
                                              height: 1.5,
                                            ),
                                          ),
                                      ]
                                          : [
                                        Text(
                                          L10n.of(context)!.rewardAmount,
                                          style: TextStyle(
                                            color: AppColor.title,
                                            fontSize: 16,
                                          ),
                                          strutStyle: const StrutStyle(
                                            height: 1.5,
                                          ),
                                        ),
                                        const SizedBox(
                                          width: 4,
                                        ),
                                        Text(
                                          ('${getCurrencySymbol()}${currency.format(widget.order.price)}')
                                              .split('.')[0],
                                          style: TextStyle(
                                            fontSize: 20,
                                            color: AppColor.secondary,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                        if (('${getCurrencySymbol()}${currency.format(widget.order.price)}')
                                            .split('.')
                                            .length >
                                            1)
                                          Text(
                                            '.${('${getCurrencySymbol()}${currency.format(widget.order.price)}').split('.')[1]}',
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: AppColor.secondary,
                                              fontWeight: FontWeight.w600,
                                              height: 1.5,
                                            ),
                                          ),
                                        const SizedBox(
                                          width: 4,
                                        ),
                                      ],
                                    ),
                                  ),
                                  if(JBJSettings.displayOrderDate)...[
                                    Text(
                                      timeAgoDisplay(widget.order.updateTime),
                                      style: TextStyle(
                                        color: AppColor.title,
                                        fontSize: 12,
                                      ),
                                      textAlign: TextAlign.end,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(
                            height: 10,
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10.0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    widget.order.address?.radius != 0 &&
                                        widget.order.address != null
                                        ? Padding(
                                      padding: const EdgeInsets.only(
                                          right: 3.0, top: 3),
                                      child: ColorFiltered(
                                        colorFilter: ColorFilter.mode(
                                          AppColor.primary,
                                          BlendMode.srcIn,
                                        ),
                                        child: Image.asset(
                                          'assets/images/circle-dot.png',
                                          height: 14,
                                        ),
                                      ),
                                    )
                                        : Padding(
                                      padding:
                                      const EdgeInsets.only(top: 2.0),
                                      child: Icon(
                                        Icons.location_pin,
                                        color: AppColor.primary,
                                        size: 17,
                                      ),
                                    ),
                                    Flexible(
                                      child: Text(
                                        widget.order.approxAddress ??
                                            L10n.of(context)!.anyLocation,
                                        style: TextStyle(
                                          color: AppColor.title,
                                          fontSize: 14,
                                        ),
                                        maxLines: 2,
                                        textAlign: TextAlign.end,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.visibility,
                                      color: AppColor.paragraph,
                                      size: 17,
                                    ),
                                    const SizedBox(
                                      width: 5,
                                    ),
                                    Text(
                                      countEstimate(widget.order.views ?? 0),
                                      style: TextStyle(
                                        color: AppColor.title,
                                        fontSize: 14,
                                      ),
                                    )
                                  ],
                                )
                              ],
                            ),
                          ),
                          if (widget.order.tags != null &&
                              widget.order.tags!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Flexible(
                                    child: Wrap(
                                      runSpacing: 0,
                                      spacing: 8,
                                      children: List.generate(
                                        widget.order.tags?.length ?? 0,
                                            (index) {
                                          Tag tag = widget.order.tags![index];
                                          return GestureDetector(
                                            onTap: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      SearchResultScreen(
                                                        onFilter: (type) {
                                                          replaceWithHomeAndOpenSearch(
                                                            context,
                                                            tags: [tag],
                                                            type: type,
                                                          );
                                                        },
                                                        query: SearchQuery(
                                                          tags: [tag],
                                                          radius: 0,
                                                          sortingOptions:
                                                          Map.fromIterable(
                                                            SortingOption.values,
                                                            value: (e) =>
                                                            SortingOrder.none,
                                                          ),
                                                        ),
                                                      ),
                                                ),
                                              );
                                            },
                                            child: Text(
                                              '#${widget.order.tags![index].text}',
                                              style: TextStyle(
                                                color: AppColor.secondary,
                                                fontSize: 15,
                                              ),
                                              strutStyle: const StrutStyle(
                                                height: 1.5,
                                              ),
                                            ),
                                          );
                                        },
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
                                        color: AppColor.title,
                                      ),
                                    ),
                                    const SizedBox(
                                      height: 5,
                                    ),
                                    if (widget.order.details != null) ...[
                                      SizedBox(
                                        width:
                                        MediaQuery.of(context).size.width * 0.9,
                                        child: Text(
                                          widget.order.details ?? '',
                                          style:
                                          TextStyle(color: AppColor.paragraph),
                                          softWrap: true,
                                        ),
                                      ),
                                    ] else ...[
                                      Text(
                                        L10n.of(context)!.notProvided,
                                        style: TextStyle(color: AppColor.paragraph),
                                      ),
                                    ]
                                  ],
                                ),
                              ],
                            ),
                          ),
                          ApplicantRequirementsDisplay(
                            data: ApplicantRequirementsData.fromOrder(
                              widget.order,
                            ),
                          ),
                          widget.order.imageUrls.isNotEmpty
                              ? Padding(
                            padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                for (var img in widget.order.imageUrls
                                    .asMap()
                                    .entries) ...[
                                  GestureDetector(
                                    onTap: () {
                                      Navigator.of(context).push(
                                        PageRouteBuilder(
                                          opaque: false,
                                          barrierColor:
                                          Colors.black.withOpacity(0.7),
                                          pageBuilder: (context, animation,
                                              secondaryAnimation) =>
                                              Stack(
                                                children: [
                                                  Padding(
                                                    padding:
                                                    const EdgeInsets.only(
                                                        top: 80,
                                                        left: 16,
                                                        right: 16,
                                                        bottom: 80),
                                                    child:
                                                    PhotoViewGallery.builder(
                                                      pageController:
                                                      PageController(
                                                          initialPage:
                                                          img.key),
                                                      backgroundDecoration:
                                                      const BoxDecoration(
                                                          color: Colors
                                                              .transparent),
                                                      itemCount: widget
                                                          .order.imageUrls.length,
                                                      scrollPhysics:
                                                      const BouncingScrollPhysics(),
                                                      builder: (context, index) =>
                                                          PhotoViewGalleryPageOptions
                                                              .customChild(
                                                              minScale: 0.7,
                                                              maxScale: 3.5,
                                                              child: Stack(
                                                                children: [
                                                                  GestureDetector(
                                                                    onTap: () =>
                                                                        Navigator.of(context)
                                                                            .pop(),
                                                                    child: Container(
                                                                        color:
                                                                        Colors.transparent),
                                                                  ),
                                                                  Center(
                                                                    child:
                                                                    appImage(
                                                                      widget
                                                                          .order
                                                                          .imageUrls[index]
                                                                          .toString(),
                                                                    ),
                                                                  ),
                                                                ],
                                                              )),
                                                      loadingBuilder:
                                                          (context, event) =>
                                                      const Center(
                                                        child:
                                                        CircularProgressIndicator(),
                                                      ),
                                                    ),
                                                  ),
                                                  Positioned(
                                                      top: 20,
                                                      right: 10,
                                                      child: SafeArea(
                                                        child: TextButton(
                                                          onPressed: () {
                                                            Navigator.of(context)
                                                                .pop();
                                                          },
                                                          style: TextButton
                                                              .styleFrom(
                                                            tapTargetSize:
                                                            MaterialTapTargetSize
                                                                .shrinkWrap,
                                                            minimumSize:
                                                            const Size(0, 0),
                                                          ),
                                                          child: const Icon(
                                                            Icons.close,
                                                            color: Colors.white,
                                                          ),
                                                        ),
                                                      ))
                                                ],
                                              ),
                                        ),
                                      );
                                    },
                                    child: Padding(
                                      padding:
                                      const EdgeInsets.only(right: 8.0),
                                      child: ClipRRect(
                                        borderRadius:
                                        BorderRadius.circular(5),
                                        child: SizedBox(
                                          height: 100,
                                          width: 100,
                                          child: appImage(
                                            widget.order.thumbUrls.isEmpty ||
                                                widget.order.thumbUrls ==
                                                    []
                                                ? img.value.toString()
                                                : widget
                                                .order.thumbUrls[img.key]
                                                .toString(),
                                            loadingBuilder: (context, child,
                                                loadingProgress) {
                                              if (loadingProgress == null)
                                                return child;
                                              return const Center(
                                                child:
                                                CircularProgressIndicator(),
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
                            padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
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
                                    L10n.of(context)!.location,
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: AppColor.title,
                                    ),
                                  ),
                                  const SizedBox(
                                    height: 5,
                                  ),
                                  Text(
                                    widget.order.address!.fullAddress
                                        .get(AppLocalization.currentLocale!),
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                    ),
                                    maxLines: 2,
                                  ),
                                ],
                              ),
                            )
                                : Container(),
                          ),
                          widget.order.address?.radius != 0 &&
                              widget.order.address != null &&
                              !isOwner
                              ? Padding(
                            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                            child: Row(
                              children: [
                                ColorFiltered(
                                  colorFilter: ColorFilter.mode(
                                    _inRangeHintShown
                                        ? const Color(0xFFE53935)
                                        : AppColor.secondary,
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
                                    _inRangeHintShown
                                        ? L10n.of(context)!
                                        .inRangeClickToApply
                                        : _showLiveKmHint
                                        ? L10n.of(context)!
                                        .kmToEnterRange(_kmToEnter)
                                        : L10n.of(context)!.withinCircle,
                                    style: TextStyle(
                                      color: _inRangeHintShown
                                          ? const Color(0xFF43A047)
                                          : AppColor.title,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                              : Container(),
                          if (widget.order.address?.latitude != null &&
                              widget.order.address?.longitude != null) ...[
                            Padding(
                              padding: const EdgeInsets.all(10),
                              child: SizedBox(
                                height: 300,
                                width: MediaQuery.of(context).size.width,
                                child: Visibility(
                                  visible: mapVisible,
                                  child: ViewOrderMap(
                                    key: _mapKey,
                                    order: widget.order,
                                  ),
                                ),
                              ),
                            ),
                          ],
                          // if(dotenv.env['APP_MODE'] == 'CN')
                          Padding(
                            padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        ruleTitle,
                                        style: TextStyle(
                                          fontSize: 16,
                                          color: AppColor.title,
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 5,
                                      ),
                                      Column(
                                        children: rules.map<Widget>((rule) {
                                          return buildRuleItem(
                                              rule['index'] ?? '',
                                              rule['title'] ?? '',
                                              rule['content'] ?? '');
                                        }).toList(),
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                          if (hasMainFloatingButton || hasSecondaryButton)
                            SizedBox(
                              height: widget.btnDescription != null ? 100 : 65,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (hasMainFloatingButton || hasSecondaryButton)
                  Positioned(
                    bottom: 0,
                    child: Container(
                      width: MediaQuery.of(context).size.width,
                      padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                      decoration: BoxDecoration(
                        border: Border.all(
                          width: 0.5,
                          color: AppColor.paragraph.withOpacity(0.6),
                        ),
                        color: Colors.white,
                      ),
                      child: Column(
                        children: [
                          widget.btnDescription != null
                              ? Row(
                            children: [
                              SizedBox(
                                width:
                                MediaQuery.of(context).size.width * 0.92,
                                child: Padding(
                                  padding: const EdgeInsets.only(bottom: 5),
                                  child: Text(
                                    widget.btnDescription!,
                                    style: TextStyle(
                                      color: AppColor.paragraph,
                                      fontSize: 12,
                                      fontStyle: FontStyle.italic,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                  ),
                                ),
                              ),
                            ],
                          )
                              : Container(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              if (widget.enableShare) ...[
                                SmallIconTextButton(
                                  onTap: () async {
                                    if (_user.isLoggedIn && _user.isMembership) {
                                      if (context.mounted) {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                PartnerDetailsScreen(
                                                  partner: widget.order.owner!,
                                                  isUser: widget.order.owner?.id ==
                                                      _user.id,
                                                ),
                                          ),
                                        );
                                      }
                                    } else {
                                      if(!_user.isLoggedIn){
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                            const AuthenticationScreen(),
                                          ),
                                        );
                                      }else{
                                        OrderRouteHelper.navigateToTimeTradingRegistration(context);
                                      }
                                    }
                                  },
                                  text: L10n.of(context)!.dealer,
                                  child: Image.asset(
                                    MaterialIconAssets.viewMysteryActionPerson,
                                    width: 22,
                                    height: 22,
                                    color: AppColor.primary,
                                    colorBlendMode: BlendMode.srcIn,
                                  ),
                                ),
                                const SizedBox(
                                  width: 10,
                                ),

                                SmallIconTextButton(
                                  onTap: () async {
                                    if (_user.isLoggedIn && _user.isMembership) {
                                      var res = await Api().get(
                                        path:
                                        '/api/user/favorites/${widget.order.id}',
                                      );
                                      if (res?.success ?? false) {
                                        AppToast.success(res!.message);
                                      }
                                      setState(() {
                                        isFavorite = !isFavorite;
                                      });
                                    } else {
                                      if(!_user.isLoggedIn) {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                            const AuthenticationScreen(),
                                          ),
                                        );
                                      }else{
                                        OrderRouteHelper.navigateToTimeTradingRegistration(context);
                                      }
                                    }
                                  },
                                  text: isFavorite
                                      ? L10n.of(context)!.favorited
                                      : L10n.of(context)!.favorite,
                                  child: isFavorite
                                      ? Icon(
                                    Icons.bookmark,
                                    color: AppColor.primary,
                                    size: 20,
                                  )
                                      : Image.asset(
                                    MaterialIconAssets
                                        .viewMysteryActionBookmarkAdd,
                                    width: 20,
                                    height: 20,
                                    color: AppColor.primary,
                                    colorBlendMode: BlendMode.srcIn,
                                  ),
                                ),
                                const SizedBox(
                                  width: 10,
                                ),
                                // 询问
                                SmallIconTextButton(
                                  onTap: !isOwner
                                      ? () async => await openChatScreen(context)
                                      : () => ShareUtil.shareOrder(context,
                                      order: widget.order),
                                  text: isOwner
                                      ? L10n.of(context)!.share
                                      : L10n.of(context)!.asked,
                                  child: isOwner
                                      ? Icon(
                                    Icons.share,
                                    color: AppColor.primary,
                                    size: 20,
                                  )
                                      : Image.asset(
                                    MaterialIconAssets
                                        .viewMysteryActionMessage,
                                    width: 20,
                                    height: 20,
                                    color: AppColor.primary,
                                    colorBlendMode: BlendMode.srcIn,
                                  ),
                                ),
                              ],
                              SizedBox(
                                width: widget.enableShare
                                    ? MediaQuery.of(context).size.width * 0.54
                                    : MediaQuery.of(context).size.width * 0.93,
                                child: Column(
                                  children: [
                                    Row(
                                      // XOR -> only return true when there is exactly one button
                                      mainAxisAlignment:
                                      hasMainFloatingButton ^ hasSecondaryButton
                                          ? MainAxisAlignment.center
                                          : MainAxisAlignment.spaceEvenly,
                                      children: [
                                        hasMainFloatingButton
                                            ? Padding(
                                          padding: widget.enableShare
                                              ? const EdgeInsets.only(left: 5)
                                              : EdgeInsets.zero,
                                          child: SizedBox(
                                            width: widget.enableShare
                                                ? hasSecondaryButton
                                                ? MediaQuery.of(context)
                                                .size
                                                .width *
                                                0.25
                                                : MediaQuery.of(context)
                                                .size
                                                .width *
                                                0.52
                                                : hasSecondaryButton
                                                ? 150
                                                : 250,
                                            height: 40,
                                            child:
                                            FloatingActionButton.extended(
                                              // Disable scaling animation
                                              heroTag: null,
                                              elevation: 0,
                                              highlightElevation: 0,
                                              backgroundColor:
                                              _acceptButtonDisabled
                                                  ? AppColor.paragraph
                                                  .withOpacity(0.3)
                                                  : (widget
                                                  .floatingButtonColor ??
                                                  AppColor.primary
                                                      .withOpacity(
                                                      0.7)),
                                              shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                  BorderRadius.circular(
                                                      5)),
                                              label:
                                              widget.floatingButtonText ??
                                                  Container(),
                                              onPressed: _acceptButtonDisabled
                                                  ? null
                                                  : (hasMainFloatingButton
                                                  ? _onFloatingButtonPressed
                                                  : widget
                                                  .floatingButtonAction),
                                            ),
                                          ),
                                        )
                                            : Container(),
                                        hasSecondaryButton
                                            ? Padding(
                                          padding: widget.enableShare
                                              ? const EdgeInsets.only(left: 5)
                                              : EdgeInsets.zero,
                                          child: SizedBox(
                                            width: widget.enableShare
                                                ? hasMainFloatingButton
                                                ? MediaQuery.of(context)
                                                .size
                                                .width *
                                                0.25
                                                : MediaQuery.of(context)
                                                .size
                                                .width *
                                                0.52
                                                : hasMainFloatingButton
                                                ? 150
                                                : 250,
                                            height: 40,
                                            child:
                                            FloatingActionButton.extended(
                                              // Disable scaling animation
                                              heroTag: null,
                                              elevation: 0,
                                              highlightElevation: 0,
                                              backgroundColor: widget
                                                  .secondaryButtonColor ??
                                                  AppColor.primary
                                                      .withOpacity(0.7),
                                              shape: RoundedRectangleBorder(
                                                  borderRadius:
                                                  BorderRadius.circular(
                                                      5)),
                                              label: widget
                                                  .secondaryButtonText ??
                                                  Container(),
                                              onPressed: widget
                                                  .secondaryButtonAction,
                                            ),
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
                        ],
                      ),
                    ),
                  ),
              ],
            )),
      ),
    );
  }

  Future<void> openChatScreen(BuildContext context) async {
    if (!_user.isLoggedIn) {
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => const AuthenticationScreen(),
        ),
      );
      return;
    }
    if(!_user.isMembership){
      OrderRouteHelper.navigateToTimeTradingRegistration(context);
      return;
    }

    context.loaderOverlay.show();
    final conversation = await ChatConversation.getChatConversation(
        ownerId: widget.order.owner!.id,
        applicantId: _user.id!,
        dealId: widget.order.id,
        type: OrderType.deal.name);
    if (context.mounted) {
      context.loaderOverlay.hide();
      SecurityGuard.push(
          context,
          MaterialPageRoute(
              builder: (_) => OrderChatScreen(
                conversationUuid: conversation?.uuid,
                type: OrderType.deal,
                dealId: widget.order.id,
                partner: widget.order.owner!,
                isOwner: _user.id == widget.order.id,
              )));
    }
  }
}
