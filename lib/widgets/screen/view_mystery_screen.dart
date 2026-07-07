import 'dart:convert';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:photo_view/photo_view_gallery.dart';

import '../../config/definition.dart';
import '../../enums/mystery_deal_status.dart';
import '../../enums/order_type.dart';
import '../../enums/page_component.dart';
import '../../enums/sorting_order.dart';
import '../../l10n/l10n.dart';
import '../../models/chat_conversation.dart';
import '../../models/mystery_deal.dart';
import '../../models/partner.dart';
import '../../models/search_query.dart';
import '../../models/tag.dart';
import '../../models/user.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../screens/order/apis/mystery_api.dart';
import '../../screens/order/apis/mystery_favorites_api.dart';
import '../../screens/search/enums/sorting_option.dart';
import '../../screens/search/search_result_screen.dart';
import '../../screens/search/enums/search_type.dart';
import '../../screens/user_profile/deal_record/partner_details_screen.dart';
import '../../screens/user_profile/deal_record/report_screen.dart';
import '../../styles/color.dart';
import '../../styles/material_icon_assets.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/action_guard_mixin.dart';
import '../../utils/common.dart';
import '../../utils/dialog.dart';
import '../../utils/misc.dart';
import '../../utils/order_route_helper.dart';
import '../../utils/package.dart';
import '../../utils/security_guard.dart';
import '../../utils/share_util.dart';
import '../../utils/toast.dart';
import '../navigation.dart';
import '../popup_menu.dart';
import '../rule_detail_screen.dart';
import '../small_icon_text_button.dart';
import 'apply_mystery_screen.dart';
import 'order_chat_screen.dart';

GetIt _getIt = GetIt.instance;

class ViewMysteryScreen extends StatefulWidget {
  final MysteryDeal deal;
  final bool initFavorite;
  final String? customButtonText;
  final Color? customButtonColor;
  final VoidCallback? customOnPressed;
  final bool deletable;
  final bool reportable;

  const ViewMysteryScreen({
    super.key,
    required this.deal,
    required this.initFavorite,
    this.customButtonText,
    this.customButtonColor,
    this.customOnPressed,
    this.deletable = false,
    this.reportable = false,
  });

  @override
  State<ViewMysteryScreen> createState() => _ViewMysteryScreenState();
}

class _ViewMysteryScreenState extends State<ViewMysteryScreen>
    with ActionGuardMixin {
  final User _user = _getIt.get<User>();
  late bool _isFavorite;
  final List<dynamic> rules = [];
  late String ruleTitle;
  List<PopupMenuEntry> popupMenuButtons = [];

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.initFavorite;
    String rule = widget.deal.isMystery ? 'mystery_rules' : 'service_rules';
    final details = Global.settings[rule]?[PageComponent.details]
        ?.get(AppLocalization.currentLocale!);
    rules.addAll(jsonDecode(details));
    ruleTitle = Global.settings[rule]?[PageComponent.title]
        ?.get(AppLocalization.currentLocale!);

    Future.delayed(Duration.zero, () {
      setState(() {
        popupMenuButtons = [
          if (widget.customOnPressed == null) ...[
            PopupMenuItem(
              value: 0,
              onTap: () async {
                /*if (_user.isLoggedIn) {
                  if (!_user.canApply) {
                    genericDialog(
                        context: context,
                        title: L10n.of(context)!.cantApplyTitle,
                        msg: L10n.of(context)!.cantApplyTip);
                    return;
                  }
                  if(widget.deal.hasApplied!) return;
                  context.loaderOverlay.show();
                  final newDeal = await  MysteryApi.getDealById(id: widget.deal.id);
                  if(!mounted)return;
                  // GetIt.instance.get<Logger>().d(newDeal.statusId);
                  if(newDeal.statusId == MysteryDealStatus.post.id){
                    context.loaderOverlay.hide();
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) => ApplyMysteryScreen(order: widget.deal)));
                  }else{
                    context.loaderOverlay.hide();
                    genericDialog(context: context, title: L10n.of(context)!.failedDeal2, msg: L10n.of(context)!.itemInactive, onDismissed: ()=>Navigator.of(context).pop());
                  }
                } else {
                  context.loaderOverlay.hide();
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (context) => const AuthenticationScreen()),
                  );

                }*/
                guardApply(context, () async {
                  if (widget.deal.hasApplied!) return;
                  context.loaderOverlay.show();
                  final newDeal =
                  await MysteryApi.getDealById(id: widget.deal.id);
                  if (!mounted) return;
                  // GetIt.instance.get<Logger>().d(newDeal.statusId);
                  if (newDeal.statusId == MysteryDealStatus.post.id) {
                    context.loaderOverlay.hide();
                    Navigator.of(context).push(MaterialPageRoute(
                        builder: (context) =>
                            ApplyMysteryScreen(order: widget.deal)));
                  } else {
                    context.loaderOverlay.hide();
                    genericDialog(
                        context: context,
                        title: L10n.of(context)!.failedDeal2,
                        msg: L10n.of(context)!.itemInactive,
                        onDismissed: () => Navigator.of(context).pop());
                  }
                });
              },
              child: Row(
                children: [
                  Text.rich(
                    TextSpan(
                      text: (widget.deal.hasApplied!
                          ? L10n.of(context)!.applying
                          : widget.deal.isMystery
                          ? L10n.of(context)!.buyMystery
                          : L10n.of(context)!.buyService),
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
          if (widget.customOnPressed != null) ...[
            PopupMenuItem(
              value: 1,
              onTap: () {
                widget.customOnPressed?.call();
              },
              child: Row(
                children: [
                  Text.rich(
                    TextSpan(
                      text: widget.customButtonText ?? '',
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
          /*if (widget.deletable) ...[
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
        ],*/
          if (widget.reportable) ...[
            const PopupMenuDivider(
              height: 5,
            ),
            PopupMenuItem(
              value: 2,
              onTap: () async {
                // TODO 举报
                Partner? owner =
                await Partner.fetchPartnerById(widget.deal.owner!.id);
                if (_user.isLoggedIn) {
                  if (!mounted) return;
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ReportScreen(
                        mystery: widget.deal,
                        partner: owner,
                        type: ReportType.mystery,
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
          const PopupMenuDivider(
            height: 5,
          ),
          PopupMenuItem(
            value: 3,
            onTap: () async {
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
      });
      // popupMenuButtons.removeAt(0);
    });
  }

  /// 放大查看用原图；无原图时 fallback 缩略图。
  List<String> get _fullImageUrls {
    if (widget.deal.imageUrls.isNotEmpty) {
      return widget.deal.imageUrls.map((e) => e.toString()).toList();
    }
    return widget.deal.thumbUrls.map((e) => e.toString()).toList();
  }

  /// 列表/预览用缩略图；无缩略图时 fallback 原图。
  String _previewImageUrl(int index) {
    final thumbs = widget.deal.thumbUrls;
    if (index < thumbs.length && thumbs[index] != null) {
      return thumbs[index].toString();
    }
    return widget.deal.imageUrls[index].toString();
  }

  bool get _hasListingImages =>
      widget.deal.imageUrls.isNotEmpty || widget.deal.thumbUrls.isNotEmpty;

  @override
  Widget build(BuildContext context) {
    final isOwner = _user.id == widget.deal.owner!.id;
    final price = widget.deal.price * widget.deal.minServiceDuration;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        actions: <Widget>[
          if (!isOwner)
            IconButton(
                onPressed: () =>
                    ShareUtil.shareService(context, deal: widget.deal),
                icon: Icon(
                  Icons.share,
                  color: Colors.white,
                  size: 20,
                )),
          if (popupMenuButtons.isNotEmpty)
            PopupMenu(
              items: popupMenuButtons,
            ),
        ],
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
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
                        // 1. 顶部图片区域
                        if (_hasListingImages) ...[
                          SizedBox(
                            height: 230,
                            width: MediaQuery.of(context).size.width,
                            child: Stack(
                              alignment: Alignment.bottomLeft,
                              children: [
                                Positioned.fill(
                                  child: GestureDetector(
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
                                                    padding: const EdgeInsets.only(
                                                        top: 80,
                                                        left: 16,
                                                        right: 16,
                                                        bottom: 80),
                                                    child: PhotoViewGallery.builder(
                                                      backgroundDecoration:
                                                      const BoxDecoration(
                                                          color:
                                                          Colors.transparent),
                                                      itemCount: _fullImageUrls.length,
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
                                                                      color: Colors
                                                                          .transparent),
                                                                ),
                                                                Center(
                                                                  child: appImage(
                                                                      _fullImageUrls[index]),
                                                                ),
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
                                                          onPressed: () =>
                                                              Navigator.of(context)
                                                                  .pop(),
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
                                    child: CachedNetworkImage(
                                      httpHeaders: getImageHeaders(),
                                      imageUrl: _previewImageUrl(0),
                                      fit: BoxFit.cover,
                                      placeholder: (context, url) => const Center(
                                        child: CircularProgressIndicator(),
                                      ),
                                      errorWidget: (context, url, error) =>
                                      const Center(child: Icon(Icons.error)),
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
                                    widget.deal.title,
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
                          // 无图时的标题展示
                          Padding(
                            padding: const EdgeInsets.fromLTRB(10, 25, 10, 15),
                            child: Text(
                              widget.deal.title,
                              style: TextStyle(
                                color: AppColor.primary,
                                fontSize: 24,
                              ),
                            ),
                          ),
                          Container(
                            margin: const EdgeInsets.only(bottom: 20),
                            height: 5,
                            color: AppColor.secondary,
                          ),
                        ],

                        // 2. 价格与时间
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    L10n.of(context)!.minimumTotal, // 最低总额
                                    style: TextStyle(
                                      color: AppColor.title,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    ('${getCurrencySymbol()}${currency.format(price)}')
                                        .split('.')[0],
                                    style: TextStyle(
                                      fontSize: 20,
                                      color: AppColor.secondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  if (('${getCurrencySymbol()}${currency.format(price)}')
                                      .split('.')
                                      .length >
                                      1)
                                    Text(
                                      '.${('${getCurrencySymbol()}${currency.format(price)}').split('.')[1]}',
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
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  if(JBJSettings.displayOrderDate)
                                    Text(
                                      timeAgoDisplay(widget.deal.updateTime),
                                      style: TextStyle(
                                        color: AppColor.paragraph,
                                        fontSize: 12,
                                      ),
                                    ),
                                  // 3. 浏览量
                                  Row(
                                    children: [
                                      Text(
                                        countEstimate(widget.deal.views ?? 0),
                                        style: TextStyle(
                                          color: AppColor.paragraph,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(width: 5),
                                      Icon(Icons.visibility,
                                          color: AppColor.paragraph, size: 17),
                                    ],
                                  ),
                                ],
                              )
                            ],
                          ),
                        ),
                        // 4. 核心参数 (人数/时长)
                        if (!widget.deal.isMystery) ...[
                          Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              children: [
                                _buildInfoRow(
                                  assetPath:
                                  MaterialIconAssets.viewMysteryInfoGroup,
                                  label: L10n.of(context)!.maxPeople,
                                  value: widget.deal.maxParticipants == null
                                      ? L10n.of(context)!.noLimit
                                      : L10n.of(context)!
                                      .personUnit(widget.deal.maxParticipants!),
                                  highlight: true,
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  child: Divider(height: 1),
                                ),
                                _buildInfoRow(
                                  assetPath:
                                  MaterialIconAssets.viewMysteryInfoCreditCard,
                                  label: L10n.of(context)!.mysteryHourlyWage,
                                  value: formatPrice(widget.deal.price),
                                ),
                                const Padding(
                                  padding: EdgeInsets.symmetric(vertical: 12),
                                  child: Divider(height: 1),
                                ),
                                _buildInfoRow(
                                  assetPath:
                                  MaterialIconAssets.viewMysteryInfoAccessTime,
                                  label: L10n.of(context)!.miniDuration,
                                  value: L10n.of(context)!
                                      .hourUnit(widget.deal.minServiceDuration),
                                ),
                              ],
                            ),
                          ),
                          if (widget.deal.tags != null &&
                              widget.deal.tags!.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Flexible(
                                    child: Wrap(
                                      runSpacing: 0,
                                      spacing: 8,
                                      children: List.generate(
                                        widget.deal.tags?.length ?? 0,
                                            (index) {
                                          Tag tag = widget.deal.tags![index];
                                          return GestureDetector(
                                            onTap: () {
                                              // GetIt.instance.get<Logger>().i('click');
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) =>
                                                      SearchResultScreen(
                                                        type: SearchType.service,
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
                                              '#${tag.text}',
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
                                    if (widget.deal.details != null) ...[
                                      SizedBox(
                                        width:
                                        MediaQuery.of(context).size.width * 0.9,
                                        child: Text(
                                          widget.deal.details ?? '',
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
                        ],
                        widget.deal.imageUrls.isNotEmpty
                            ? Padding(
                          padding: const EdgeInsets.fromLTRB(12, 20, 12, 0),
                          child: Wrap(
                            spacing: 5.0, // 水平子组件之间的间距
                            runSpacing: 8.0, // 换行后的行与行之间的间距
                            alignment: WrapAlignment.start, // 子组件的对齐方式
                            children: [
                              for (var img in widget.deal.imageUrls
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
                                                    itemCount: _fullImageUrls.length,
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
                                                                    _fullImageUrls[index]),
                                                              ),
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
                                                          Navigator.of(context)
                                                              .pop();
                                                        },
                                                        style:
                                                        TextButton.styleFrom(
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
                                      borderRadius: BorderRadius.circular(5),
                                      child: SizedBox(
                                        height: 100,
                                        width: 100,
                                        child: appImage(
                                          _previewImageUrl(img.key),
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

                        const SizedBox(height: 20),
                        // 5. 规则说明
                        // if(dotenv.env['APP_MODE'] == 'CN')
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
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

                              const SizedBox(height: 10),

                              // 规则列表内容 (保持不变)
                              Column(
                                children: rules.map((rule) {
                                  return buildRuleItem(rule['index'] ?? '',
                                      rule['title'] ?? '', rule['content'] ?? '');
                                }).toList(),
                              ),

                              const SizedBox(height: 10),
                            ],
                          ),
                        ),
                        // 底部留白，给 FloatingActionButton 腾位置
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
              ),

              // 底部固定操作栏
              Positioned(
                bottom: 0,
                child: Container(
                  width: MediaQuery.of(context).size.width,
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      width: 0.5,
                      color: AppColor.paragraph.withOpacity(0.6),
                    ),
                    color: Colors.white,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      // --- 左侧小按钮组 ---
                      SmallIconTextButton(
                        onTap: () {
                          if (_user.isLoggedIn && _user.isMembership) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => PartnerDetailsScreen(
                                  partner: widget.deal.owner!,
                                  isUser: widget.deal.owner?.id == _user.id,
                                ),
                              ),
                            );
                          } else {
                            if(!_user.isLoggedIn){
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (context) =>
                                    const AuthenticationScreen()),
                              );
                            }else{
                              OrderRouteHelper.navigateToTimeTradingRegistration(context);
                            }
                          }
                        },
                        text: L10n.of(context)!.doer,
                        child: Image.asset(
                          MaterialIconAssets.viewMysteryActionPerson,
                          width: 22,
                          height: 22,
                          color: AppColor.primary,
                          colorBlendMode: BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 10), // 固定间距

                      SmallIconTextButton(
                        onTap: () async {
                          if (_user.isLoggedIn && _user.isMembership) {
                            if (_isFavorite) {
                              var res = await MysteryFavoritesApi.removeFavorites(
                                  mysteryId: widget.deal.id);
                              if (!context.mounted) return;
                              if (res) {
                                AppToast.success(
                                    L10n.of(context)!.unFavoriteSuccess);
                              } else {
                                AppToast.success(
                                    L10n.of(context)!.unFavoriteFailed);
                              }
                            } else {
                              var res = await MysteryFavoritesApi.favorites(
                                  mysteryId: widget.deal.id);
                              if (!context.mounted) return;
                              if (res) {
                                AppToast.success(L10n.of(context)!.favoriteSuccess);
                              } else {
                                AppToast.success(L10n.of(context)!.favoriteFailed);
                              }
                            }
                            setState(() {
                              _isFavorite = !_isFavorite;
                            });
                          } else {
                            if(!_user.isLoggedIn){
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (context) =>
                                    const AuthenticationScreen()),
                              );
                            }else{
                              OrderRouteHelper.navigateToTimeTradingRegistration(context);
                            }
                          }
                        },
                        text: _isFavorite
                            ? L10n.of(context)!.favorited
                            : L10n.of(context)!.favorite,
                        child: _isFavorite
                            ? Icon(
                          Icons.bookmark,
                          color: AppColor.primary,
                          size: 20,
                        )
                            : Image.asset(
                          MaterialIconAssets.viewMysteryActionBookmarkAdd,
                          width: 20,
                          height: 20,
                          color: AppColor.primary,
                          colorBlendMode: BlendMode.srcIn,
                        ),
                      ),
                      const SizedBox(width: 10), // 固定间距
                      // TODO 修改为询问
                      SmallIconTextButton(
                        onTap: !isOwner
                            ? () async => await openChatScreen(context)
                            : () =>
                            ShareUtil.shareService(context, deal: widget.deal),
                        text: !isOwner
                            ? L10n.of(context)!.asked
                            : L10n.of(context)!.share,
                        child: isOwner
                            ? Icon(
                          Icons.share,
                          color: AppColor.primary,
                          size: 20,
                        )
                            : Image.asset(
                          MaterialIconAssets.viewMysteryActionMessage,
                          width: 20,
                          height: 20,
                          color: AppColor.primary,
                          colorBlendMode: BlendMode.srcIn,
                        ),
                      ),

                      SizedBox(
                        width: MediaQuery.of(context).size.width * 0.54,
                        child: Column(
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(left: 5),
                                  child: SizedBox(
                                    // 按钮实际宽度占屏幕的 52%
                                    width: MediaQuery.of(context).size.width * 0.52,
                                    height: 40,
                                    child: FloatingActionButton.extended(
                                      heroTag: null,
                                      elevation: 0,
                                      highlightElevation: 0,
                                      backgroundColor: widget.customButtonColor ??
                                          (widget.deal.hasApplied!
                                              ? AppColor.paragraph
                                              .withValues(alpha: 0.2)
                                              : AppColor.primary),
                                      shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(5)),
                                      label: Text(
                                        widget.customButtonText ??
                                            (widget.deal.hasApplied!
                                                ? L10n.of(context)!.applying
                                                : widget.deal.isMystery
                                                ? L10n.of(context)!.buyMystery
                                                : L10n.of(context)!.buyService),
                                        style: widget.deal.hasApplied! &&
                                            widget.customButtonText == null
                                            ? TextStyle(
                                          color: AppColor.paragraph
                                              .withValues(alpha: 0.5),
                                          fontSize: 14,
                                        )
                                            : TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                        ),
                                      ),
                                      onPressed: widget.customOnPressed ??
                                          (widget.deal.hasApplied!
                                              ? null
                                              : () async {
                                            guardApply(context, () async {
                                              context.loaderOverlay.show();
                                              try {
                                                final newDeal =
                                                await MysteryApi
                                                    .getDealById(
                                                    id: widget
                                                        .deal.id);
                                                if (!context.mounted) return;
                                                // GetIt.instance.get<Logger>().d(newDeal.statusId);
                                                if (newDeal.statusId ==
                                                    MysteryDealStatus
                                                        .post.id) {
                                                  context.loaderOverlay
                                                      .hide();
                                                  Navigator.of(context).push(
                                                      MaterialPageRoute(
                                                          builder: (context) =>
                                                              ApplyMysteryScreen(
                                                                  order: widget
                                                                      .deal)));
                                                } else {
                                                  context.loaderOverlay
                                                      .hide();
                                                  genericDialog(
                                                      context: context,
                                                      title: L10n.of(context)!
                                                          .failedDeal2,
                                                      msg: L10n.of(context)!
                                                          .itemInactive,
                                                      onDismissed: () =>
                                                          Navigator.of(
                                                              context)
                                                              .pop());
                                                }
                                              } catch (e, s) {
                                                getIt
                                                    .get<Logger>()
                                                    .e(e, stackTrace: s);
                                              } finally {
                                                if (context.mounted)
                                                  context.loaderOverlay
                                                      .hide();
                                              }
                                            });
                                          }),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          )),
    );
  }

  // --- 辅助组件 ---
  Widget _buildInfoRow({
    required String assetPath,
    required String label,
    required String value,
    bool highlight = false,
  }) {
    return Row(
      children: [
        Image.asset(
          assetPath,
          width: 20,
          height: 20,
          fit: BoxFit.contain,
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(fontSize: 14, color: Colors.grey[600]),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: highlight ? Colors.black87 : Colors.grey[800],
          ),
        ),
      ],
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
        ownerId: widget.deal.owner!.id,
        applicantId: _user.id!,
        dealId: widget.deal.id,
        type: OrderType.mystery.name);
    if (context.mounted) {
      context.loaderOverlay.hide();
      SecurityGuard.push(
          context,
          MaterialPageRoute(
              builder: (_) => OrderChatScreen(
                conversationUuid: conversation?.uuid,
                type: OrderType.mystery,
                dealId: widget.deal.id,
                partner: widget.deal.owner!,
                isOwner: _user.id == widget.deal.owner!.id,
              )));
    }
  }
}
