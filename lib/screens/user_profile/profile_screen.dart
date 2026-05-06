import 'dart:async';

import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:info_popup/info_popup.dart';
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../../models/user.dart';
import '../../config/definition.dart';
import '../../enums/mystery_deal_status.dart';
import '../../enums/mystery_order_status.dart';
import '../../enums/order_status.dart';
import '../../enums/post_mode.dart';
import '../../enums/supported_locale.dart';
import '../../enums/user_verify_status.dart';
import '../../l10n/l10n.dart';
import '../../main.dart';
import '../../models/bank_verify_model.dart';
import '../../models/identity_verify_model.dart';
import '../../models/mystery_count_model.dart';
import '../../models/partner.dart';
import '../../models/review.dart';
import '../../models/translation.dart';
import '../../services/api.dart';
import '../../styles/box_decoration.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/common.dart';
import '../../utils/misc.dart';
import '../../utils/action_guard_mixin.dart';
import '../../utils/toast.dart';
import '../../widgets/custom_deal_button.dart';
import '../../widgets/icon_text_button.dart';
import '../../widgets/navigation.dart' show DealAppLayout;
import '../order/apis/mystery_api.dart';
import '../order/mystery_order_screen.dart';
import '../order/order_screen.dart';
import '../settings/info_edit/user_info_screen.dart';
import '../settings/verify/bank_verify_screen.dart';
import '../settings/verify/identity_verify_screen.dart';
import 'contribution/contribution_history_screen.dart';
import 'deal_record/all_record_screen.dart';
import 'deal_record/do_deal_records_screen.dart';
import 'deal_record/do_mystery_screen.dart';
import 'deal_record/favorite_screen.dart';
import 'deal_record/partner_do_deal_screen.dart';
import 'deal_record/partner_post_deal_screen.dart';
import 'deal_record/post_deal_records_screen.dart';
import 'deal_record/post_mystery_screen.dart';
import 'deal_record/static_records/rating_records_screen.dart';
import 'mystery_deal_record/mystery_all_application.dart';
import 'mystery_deal_record/mystery_all_record.dart';
import 'transaction_record/transactions_history_screen.dart';
import 'transaction_record/withdraw_screen.dart';

GetIt _getIt = GetIt.instance;

class UserProfileScreen extends StatefulWidget {
  const UserProfileScreen({super.key});

  @override
  State<UserProfileScreen> createState() => UserProfileScreenState();
}

class UserProfileScreenState extends State<UserProfileScreen>
    with
        SingleTickerProviderStateMixin,
        ActionGuardMixin,
        AutomaticKeepAliveClientMixin,
        RouteAware {
  @override
  bool get wantKeepAlive => true;

  late final TabController _tabController;
  late final PageController _pageController;
  int _currentPage = 1;
  InfoPopupController? _controller;

  final User _user = _getIt.get<User>();
  Map<String, dynamic> count = {};
  Map<String, dynamic> score = {};
  Map<MysteryDealStatus, int> _mysteryCount = {}; // 盲盒各状态数量
  Map<MysteryOrderStatus, int> _orderCount = {};
  Map<MysteryOrderStatus, int> _receivedCount = {};
  bool isFetching = true;
  List<String> postCriteria = [];
  List<String> doCriteria = [];

  void _openActivationGuideInGameplay() {
    if (!context.mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(
        builder: (context) => const DealAppLayout(
          index: 1,
          initialAppIntroTab: 'activate',
        ),
      ),
          (route) => false,
    );
  }

  Widget _buildQualifiedMissionBanner(BuildContext context) {
    return _QualifiedMissionBanner(
      user: _user,
      onOpenGuide: _openActivationGuideInGameplay,
      onUserRefetched: () {
        if (mounted) setState(() {});
      },
    );
  }

  Widget? _badgeContent(String status) {
    if (_user.statusCount[status] != 0 && _user.statusCount[status] != null) {
      int count = _user.statusCount[status];
      return _getBadgeContent(count);
    }
    return null;
  }

  @override
  void didPopNext() {
    fetchData();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 订阅路由观察器
    routeObserver.subscribe(this, ModalRoute.of(context)!);
  }

  @override
  void dispose() {
    routeObserver.unsubscribe(this);
    super.dispose();
  }

  Widget _getBadgeContent(int count) {
    return Container(
      alignment: Alignment.center,
      width: 15,
      height: 15,
      child: Text(
        count >= 100 ? '99+' : count.toString(),
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget? _mysteryBadgeContent(MysteryDealStatus status) {
    if (_mysteryCount.keys.contains(status)) {
      int count = _mysteryCount[status]!;
      return _getBadgeContent(count);
    }
    return null;
  }

  // 更新申请的订单各个状态数量
  Widget? _orderBadgeContent(MysteryOrderStatus status) {
    int count = 0;
    if (status == MysteryOrderStatus.confirm) {
      if (_orderCount.keys.contains(MysteryOrderStatus.executing)) {
        count += _orderCount[MysteryOrderStatus.executing]!;
      }
      if (_orderCount.keys.contains(status)) {
        count += _orderCount[status]!;
      }
      if (count == 0) return null;
      return _getBadgeContent(count);
    } else {
      if (_orderCount.keys.contains(status)) {
        count += _orderCount[status]!;
        return _getBadgeContent(count);
      }
    }
    return null;
  }

  // 更新收到的订单你各个状态数量
  Widget? _myOrderBadgeContent(MysteryOrderStatus status) {
    int count = 0;
    if (status == MysteryOrderStatus.executing) {
      if (_receivedCount.keys.contains(status)) {
        count += _receivedCount[status]!;
      }
      if (_receivedCount.keys.contains(MysteryOrderStatus.pending)) {
        count += _receivedCount[MysteryOrderStatus.pending]!;
      }
      if (_receivedCount.keys.contains(MysteryOrderStatus.confirm)) {
        count += _receivedCount[MysteryOrderStatus.confirm]!;
      }
      if (count == 0) return null;
      return _getBadgeContent(count);
    } else {
      if (_receivedCount.keys.contains(status)) {
        int count = _receivedCount[status]!;
        return _getBadgeContent(count);
      }
    }
    return null;
  }

  @override
  void initState() {
    _tabController =
        TabController(length: 3, vsync: this, initialIndex: _currentPage);

    _pageController = PageController(initialPage: _currentPage);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (_user.isLoggedIn) {
        await _user.fetchUserData(context);
        await _user.refreshQualifiedIfNeeded();
      }
      if (_user.description == null) {
        _controller = null;
      }
      if (!mounted) return;
      Map<String, List<dynamic>> criteria = Review.criteriaNames!;
      for (var reason in criteria['post'] ?? []) {
        postCriteria.add(
          Translation.fromFieldName('name', reason)
              .get(AppLocalization.currentLocale ?? SupportedLocale.en),
        );
      }
      for (var reason in criteria['do'] ?? []) {
        doCriteria.add(
          Translation.fromFieldName('name', reason)
              .get(AppLocalization.currentLocale ?? SupportedLocale.en),
        );
      }
      await Future.delayed(Duration.zero, () async {
        if (_user.isLoggedIn) {
          updateMysteryCount();
          if (mounted) {
            score = await Partner.fetchPartnerScores(context, id: _user.id!);
          }
        }
      });
      if (mounted) {
        setState(() {
          isFetching = false;
        });
      }
    });
    super.initState();
  }

  Future<void> fetchData() async {
    if (_user.isLoggedIn) {
      // 先拉用户资料（含库里 qualified），仅有时间后再 refreshQualifiedIfNeeded，避免多余 POST
      await updateMysteryCount();
      await _user.refreshQualifiedIfNeeded();
      if (mounted) {
        score = await Partner.fetchPartnerScores(context, id: _user.id!);
      }
    }
  }

  Future<void> updateMysteryCount() async {
    MysteryCountModel allCounts =
    MysteryCountModel(dealCounts: {}, orderCounts: {}, receivedCounts: {});
    Map<String, dynamic> dealCount = {};
    await Future.wait([
          () async {
        try {
          allCounts = await MysteryApi.getAllStatusCount();
        } catch (_) {}
      }(),
      User.getStatusCount(id: _user.id!).then((res) {
        dealCount = res;
      }),
      _user.fetchUserData(context)
    ]);
    // 统一更新 UI（只调用一次 setState）
    if (mounted) {
      setState(() {
        count = dealCount;
        _mysteryCount = allCounts.dealCounts;
        _orderCount = allCounts.orderCounts;
        _receivedCount = allCounts.receivedCounts;
      });
    }
  }

  void executePost(BuildContext context, PostMode mode) {
    switch (mode) {
      case PostMode.buyTime:
        buyTimePost(context);
        break;
      case PostMode.sellMystery:
        sellMystery(context);
      case PostMode.giveMystery:
        giveMystery(context);
        break;
    }
  }

  /// 买时间
  /// buy Time Post
  ///
  void buyTimePost(BuildContext context) async {
    guardPost(context, () async {
      await Api().get(
        path: '/api/order/check-limit',
        queries: {
          'country_code': AppLocalization.currentCountryCode,
        },
      )?.then((res) {
        if (res.success) {
          if (context.mounted) {
            Navigator.of(context)
                .push(
              MaterialPageRoute(
                builder: (context) => const OrderScreen(),
              ),
            )
                .then((value) {
              _controller?.dismissInfoPopup();
            });
          }
        } else {
          AppToast.info(res.message);
        }
      });
    });
  }

  /// 卖盲盒
  /// sell Mystery Boxes
  ///  卖盲盒界面
  void sellMystery(BuildContext context) async {
    guardPost(context, () async {
      //  检查任务最大数量
      await MysteryApi.checkLimit().then((res) {
        if (res?.success == true && context.mounted) {
          Navigator.of(context)
              .push(
            MaterialPageRoute(
              builder: (context) => const MysteryOrderScreen(),
            ),
          )
              .then((value) {
            _controller?.dismissInfoPopup();
          });
        }
      });
    });
  }

  void giveMystery(BuildContext context) async {
    guardPost(context, () async {
      //  检查任务最大数量
      await MysteryApi.hasMystery().then((deal) {
        if (context.mounted && deal == null) {
          Navigator.of(context)
              .push(
            MaterialPageRoute(
              builder: (context) => MysteryOrderScreen(
                deal: deal,
                isMystery: true,
              ),
            ),
          )
              .then((value) {
            _controller?.dismissInfoPopup();
          });
        } else if (context.mounted && deal != null) {
          final tabIndex = deal.statusId == MysteryDealStatus.post.id ? 1 : 0;
          Navigator.of(context)
              .push(
            MaterialPageRoute(
              //  给我盲盒
              builder: (context) => PostMysteryScreen(
                tabIndex: tabIndex,
              ),
            ),
          )
              .then((value) {
            _controller?.dismissInfoPopup();
          });
        }
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    // Dismiss popup when tap anywhere on screen other than the popup content
    return _user.isLoggedIn
        ? GestureDetector(
      onTap: () {
        if (_user.description != null) {
          _controller?.dismissInfoPopup();
        }
      },
      child: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 18, 14, 8),
                child: Row(
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.28,
                      child: GestureDetector(
                        onTap: () async {
                          await _user.fetchUserData(context);
                          if (context.mounted) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (context) => UserInfoScreen(
                                  passedInAvatar: _user.avatarImage!,
                                ),
                              ),
                            );
                          }
                        },
                        child: CircleAvatar(
                          radius: 50.0,
                          backgroundImage: appNetworkImage(_user.avatar),
                          backgroundColor: Colors.transparent,
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.only(left: 10),
                        child: _user.username == ''
                            ? const Center(
                            child: CircularProgressIndicator())
                            : Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: GestureDetector(
                                    onTap: () async {
                                      await _user
                                          .fetchUserData(context);
                                      if (context.mounted) {
                                        Navigator.of(context).push(
                                          MaterialPageRoute(
                                            builder: (context) =>
                                                UserInfoScreen(
                                                  passedInAvatar: _user
                                                      .avatarImage!,
                                                ),
                                          ),
                                        );
                                      }
                                    },
                                    child: Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(
                                              text: _user.username),
                                          if (_user.jiebRedCheckVerified)
                                            WidgetSpan(
                                              alignment:
                                              PlaceholderAlignment
                                                  .middle,
                                              child: Padding(
                                                padding:
                                                const EdgeInsets
                                                    .only(
                                                    left: 4),
                                                child: Icon(
                                                  Symbols.verified,
                                                  fill: 1,
                                                  color: const Color(
                                                      0xFFE53935),
                                                  size: 22,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                      style: TextStyle(
                                        height: 1.3,
                                        fontSize: 16,
                                        color: AppColor.title,
                                      ),
                                      maxLines: 1,
                                      overflow:
                                      TextOverflow.ellipsis,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            Row(
                              crossAxisAlignment:
                              CrossAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                    CrossAxisAlignment.start,
                                    children: [
                                      if ((_user.title?.id == 1 ||
                                          _user.title?.id == 2) ||
                                          _user.dob != null ||
                                          _user.isBasicMember)
                                        Row(
                                          crossAxisAlignment:
                                          CrossAxisAlignment
                                              .center,
                                          children: [
                                            if (_user.title?.id == 1 ||
                                                _user.title?.id == 2) ...[
                                              _user.title?.id == 1
                                                  ? const Icon(
                                                Icons.male,
                                                color: Color(
                                                    0xff00affa),
                                                size: 20,
                                              )
                                                  : Icon(
                                                Icons.female,
                                                color: Colors
                                                    .pinkAccent
                                                    .shade400,
                                                size: 20,
                                              ),
                                              const SizedBox(
                                                  width: 6),
                                            ],
                                            if (_user.dob !=
                                                null) ...[
                                              Text(
                                                L10n.of(context)!
                                                    .ageTitle,
                                                style: TextStyle(
                                                  color: AppColor
                                                      .paragraph,
                                                  fontSize: 12,
                                                ),
                                                strutStyle: AppLocalization
                                                    .currentLocale ==
                                                    SupportedLocale
                                                        .en
                                                    ? const StrutStyle(
                                                  height:
                                                  1.4,
                                                )
                                                    : null,
                                              ),
                                              const SizedBox(
                                                width: 3,
                                              ),
                                              Text(
                                                _user.showAge
                                                    ? '${calculateAge(DateTime.parse(_user.dob!))}${L10n.of(context)!.age}'
                                                    : getAgeRangeString(
                                                    calculateAge(
                                                        DateTime.parse(_user
                                                            .dob!)),
                                                    context),
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: AppColor
                                                      .title,
                                                ),
                                                strutStyle:
                                                const StrutStyle(
                                                  height: 1.4,
                                                ),
                                              ),
                                            ],
                                            if (_user.isBasicMember) ...[
                                              if ((_user.title?.id == 1 ||
                                                  _user.title?.id ==
                                                      2) ||
                                                  _user.dob != null)
                                                const SizedBox(width: 8),
                                              Flexible(
                                                child: LayoutBuilder(
                                                  builder:
                                                      (context, constraints) {
                                                    return Align(
                                                      alignment:
                                                      Alignment.centerLeft,
                                                      child: ConstrainedBox(
                                                        constraints:
                                                        BoxConstraints(
                                                          maxWidth: constraints
                                                              .maxWidth,
                                                        ),
                                                        child: Material(
                                                          color: Colors
                                                              .transparent,
                                                          child: InkWell(
                                                            onTap: () {},
                                                            borderRadius:
                                                            BorderRadius
                                                                .circular(
                                                                12),
                                                            child: Container(
                                                              padding:
                                                              const EdgeInsets
                                                                  .symmetric(
                                                                horizontal: 6,
                                                                vertical: 3,
                                                              ),
                                                              decoration:
                                                              BoxDecoration(
                                                                color: Colors
                                                                    .grey
                                                                    .shade200,
                                                                borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                    12),
                                                              ),
                                                              child: Row(
                                                                mainAxisSize:
                                                                MainAxisSize
                                                                    .min,
                                                                crossAxisAlignment:
                                                                CrossAxisAlignment
                                                                    .center,
                                                                children: [
                                                                  ConstrainedBox(
                                                                    constraints:
                                                                    BoxConstraints(
                                                                      maxWidth: (constraints.maxWidth -
                                                                          12 -
                                                                          52)
                                                                          .clamp(
                                                                        0.0,
                                                                        double
                                                                            .infinity,
                                                                      ),
                                                                    ),
                                                                    child: Text(
                                                                      L10n.of(context)!
                                                                          .profileMemberBasicUser,
                                                                      style:
                                                                      TextStyle(
                                                                        fontSize:
                                                                        10,
                                                                        height:
                                                                        1.2,
                                                                        color: AppColor
                                                                            .paragraph,
                                                                        fontWeight:
                                                                        FontWeight.w400,
                                                                      ),
                                                                      textHeightBehavior:
                                                                      const TextHeightBehavior(
                                                                        applyHeightToFirstAscent:
                                                                        false,
                                                                        applyHeightToLastDescent:
                                                                        false,
                                                                      ),
                                                                      maxLines:
                                                                      1,
                                                                      overflow:
                                                                      TextOverflow
                                                                          .ellipsis,
                                                                    ),
                                                                  ),
                                                                  const SizedBox(
                                                                    width: 2,
                                                                  ),
                                                                  Text(
                                                                    L10n.of(context)!
                                                                        .profileMemberUpgradeChevron,
                                                                    style:
                                                                    TextStyle(
                                                                      fontSize:
                                                                      10,
                                                                      height:
                                                                      1.2,
                                                                      color: AppColor
                                                                          .error,
                                                                      fontWeight:
                                                                      FontWeight.w400,
                                                                    ),
                                                                    textHeightBehavior:
                                                                    const TextHeightBehavior(
                                                                      applyHeightToFirstAscent:
                                                                      false,
                                                                      applyHeightToLastDescent:
                                                                      false,
                                                                    ),
                                                                  ),
                                                                ],
                                                              ),
                                                            ),
                                                          ),
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                ),
                                              ),
                                            ],
                                          ],
                                        ),
                                      Row(
                                        children: [
                                          Text(
                                            L10n.of(context)!
                                                .register,
                                            style: TextStyle(
                                              color: AppColor
                                                  .paragraph,
                                              fontSize: 12,
                                            ),
                                            strutStyle: AppLocalization
                                                .currentLocale ==
                                                SupportedLocale
                                                    .en
                                                ? const StrutStyle(
                                              height: 1.4,
                                            )
                                                : null,
                                          ),
                                          const SizedBox(
                                            width: 3,
                                          ),
                                          Text(
                                            DateFormat('yyyy-MM-dd')
                                                .format(DateTime
                                                .parse(_user
                                                .registerDate))
                                                .toString(),
                                            style: TextStyle(
                                              fontSize: 14,
                                              color: AppColor.title,
                                            ),
                                            strutStyle:
                                            const StrutStyle(
                                              height: 1.4,
                                            ),
                                          ),
                                        ],
                                      ),
                                      _user.description == null ||
                                          (_user.description
                                              ?.isEmpty ??
                                              true)
                                          ? Container()
                                          : InfoPopupWidget(
                                        onControllerCreated:
                                            (controller) {
                                          setState(() {
                                            _controller =
                                                controller;
                                          });
                                        },
                                        contentOffset: Offset(
                                          -MediaQuery.of(
                                              context)
                                              .size
                                              .width *
                                              0.1,
                                          3,
                                        ),
                                        indicatorOffset:
                                        Offset(
                                          -MediaQuery.of(
                                              context)
                                              .size
                                              .width *
                                              0.165,
                                          3,
                                        ),
                                        dismissTriggerBehavior:
                                        PopupDismissTriggerBehavior
                                            .manuel,
                                        customContent: () =>
                                            Container(
                                              width: MediaQuery.of(
                                                  context)
                                                  .size
                                                  .width *
                                                  0.9,
                                              decoration:
                                              BoxDecoration(
                                                color:
                                                Colors.white,
                                                borderRadius:
                                                BorderRadius
                                                    .circular(
                                                    8),
                                                border:
                                                Border.all(
                                                  color:
                                                  Colors.grey,
                                                ),
                                              ),
                                              padding:
                                              const EdgeInsets
                                                  .all(8),
                                              child: Text(
                                                _user
                                                    .description!,
                                                style:
                                                const TextStyle(
                                                  fontSize: 14,
                                                ),
                                              ),
                                            ),
                                        arrowTheme:
                                        InfoPopupArrowTheme(
                                          color: AppColor
                                              .primary,
                                        ),
                                        child:
                                        GestureDetector(
                                          onTap: () {
                                            _controller!
                                                .isShowing
                                                ? _controller!
                                                .dismissInfoPopup()
                                                : _controller!
                                                .show();
                                          },
                                          child: Row(
                                            children: [
                                              Expanded(
                                                child: Text(
                                                  _user
                                                      .description!,
                                                  style:
                                                  TextStyle(
                                                    fontSize:
                                                    14,
                                                    color: AppColor
                                                        .title,
                                                  ),
                                                  maxLines: 1,
                                                  overflow:
                                                  TextOverflow
                                                      .clip,
                                                  softWrap:
                                                  false,
                                                ),
                                              ),
                                              Icon(
                                                Icons
                                                    .arrow_drop_down,
                                                color: AppColor
                                                    .primary,
                                              ),
                                            ],
                                          ),
                                        ),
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
                ),
              ),
              buildBalanceSection(context),
              Padding(
                padding: const EdgeInsets.fromLTRB(15, 0, 15, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.29,
                      child: PopupMenuButton<PostMode>(
                        child: TextButton(
                          onPressed: null,
                          style: TextButton.styleFrom(
                            backgroundColor: AppColor.primary,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.add,
                                color: Colors.white,
                                size: 16,
                              ),
                              const SizedBox(
                                width: 3,
                              ),
                              Text(
                                L10n.of(context)!.post,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                            ],
                          ),
                        ),
                        itemBuilder: (context) =>
                            PostMode.values.map((mode) {
                              return PopupMenuItem<PostMode>(
                                value: mode,
                                child: Row(
                                  children: [
                                    Icon(mode.icon, size: 18),
                                    const SizedBox(width: 8),
                                    Text(mode.getLocalizedLabel(context)),
                                  ],
                                ),
                              );
                            }).toList(),
                        onSelected: (PostMode mode) {
                          executePost(context, mode);
                        },
                      ),
                    ),
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.29,
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (context) =>
                              const TransactionsHistoryScreen(),
                            ),
                          );
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: AppColor.primary,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.attach_money,
                              color: Colors.white,
                              size: 16,
                            ),
                            const SizedBox(
                              width: 3,
                            ),
                            Text(
                              L10n.of(context)!.payment,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    // 收藏
                    SizedBox(
                      width: MediaQuery.of(context).size.width * 0.29,
                      child: TextButton(
                        onPressed: () {
                          Navigator.of(context)
                              .push(
                            MaterialPageRoute(
                              builder: (context) =>
                              const FavoriteScreen(),
                            ),
                          )
                              .then((value) {
                            _controller?.dismissInfoPopup();
                          });
                        },
                        style: TextButton.styleFrom(
                          backgroundColor: AppColor.primary,
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.bookmark,
                              color: Colors.white,
                              size: 16,
                            ),
                            const SizedBox(
                              width: 3,
                            ),
                            Text(
                              L10n.of(context)!.favorite,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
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
              if (!_user.jiebRedCheckVerified)
                _buildQualifiedMissionBanner(context),
              const SizedBox(height: 15),
              Column(
                children: [
                  Container(
                    width: MediaQuery.of(context).size.width,
                    height: 40,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.grey.withOpacity(0.18),
                          spreadRadius: 1,
                          blurRadius: 2,
                          offset: const Offset(0, 0),
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Theme(
                      data: ThemeData(
                        textTheme: GoogleFonts.getTextTheme(
                            Global.settings['google_font_family'])
                            .merge(
                          const TextTheme(
                            bodySmall: TextStyle(letterSpacing: -0.3),
                            bodyMedium: TextStyle(letterSpacing: -0.3),
                            bodyLarge: TextStyle(letterSpacing: -0.3),
                          ),
                        ),
                      ),
                      child: TabBar(
                        dividerColor: AppColor.paragraph.withOpacity(0.2),
                        tabAlignment: TabAlignment.fill,
                        indicatorSize: TabBarIndicatorSize.tab,
                        labelPadding: EdgeInsets.zero,
                        onTap: (value) async {
                          _currentPage = value;
                          setState(() {
                            _pageController.animateToPage(
                              _currentPage,
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.ease,
                            );
                          });
                        },
                        controller: _tabController,
                        indicatorColor: AppColor.secondary,
                        labelColor: AppColor.secondary,
                        unselectedLabelColor: AppColor.paragraph,
                        tabs: [
                          Tab(
                            child: Text(
                              L10n.of(context)!.profileMineTabTimeSeller,
                              style: TextStyle(
                                fontSize: 14,
                              ),
                              softWrap: false,
                              overflow: TextOverflow.fade,
                            ),
                          ),
                          Tab(
                            child: Text(
                              L10n.of(context)!.profileMineTabTimeBuyer,
                              style: TextStyle(
                                fontSize: 14,
                              ),
                              softWrap: false,
                              overflow: TextOverflow.fade,
                            ),
                          ),
                          Tab(
                            child: Text(
                              L10n.of(context)!.ratingsRecord,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColor.paragraph,
                              ),
                              softWrap: false,
                              overflow: TextOverflow.fade,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  ExpandablePageView(
                    controller: _pageController,
                    pageSnapping: true,
                    onPageChanged: (value) {
                      // For page snapping -> avoid animate to 2 tabs away from current page on 1 swipe
                      setState(() {
                        _currentPage = value;
                        _tabController.animateTo(
                          _currentPage,
                          duration: const Duration(
                            milliseconds: 300,
                          ),
                        );
                      });
                    },
                    scrollBehavior: DisableScrollGlow(),
                    children: [
                      // 卖盲盒
                      RefreshIndicator(
                          child: SingleChildScrollView(
                            physics:
                            const AlwaysScrollableScrollPhysics(),
                            child: Column(
                              children: [
                                Container(
                                  margin: const EdgeInsets.fromLTRB(
                                      15, 15, 15, 0),
                                  padding: const EdgeInsets.fromLTRB(
                                      10, 5, 10, 10),
                                  decoration: roundedBoxWithShadow,
                                  child: Column(
                                    children: [
                                      SizedBox(
                                        height: 42,
                                        child: Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment
                                              .spaceBetween,
                                          children: [
                                            Text(
                                              L10n.of(context)!
                                                  .profileMineCardActiveOrders,
                                              style: TextStyle(
                                                color: AppColor.title,
                                                fontSize: 16,
                                                fontWeight:
                                                FontWeight.w500,
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.of(context)
                                                    .push(
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                    const AllRecordScreen(
                                                      isPost: false,
                                                    ),
                                                  ),
                                                )
                                                    .then((value) {
                                                  _controller
                                                      ?.dismissInfoPopup();
                                                });
                                              },
                                              child: Text(
                                                L10n.of(context)!
                                                    .allRecords,
                                                style: TextStyle(
                                                  color:
                                                  AppColor.paragraph,
                                                  fontSize: 13,
                                                ),
                                                textAlign: TextAlign.end,
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                        const EdgeInsets.symmetric(
                                            vertical: 6.0),
                                        child: Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment
                                              .spaceEvenly,
                                          children: [
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                onPress: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const DoDealRecordsScreen(
                                                        tabIndex: 0,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                },
                                                icon: Icon(
                                                  Symbols
                                                      .integration_instructions,
                                                  color: AppColor.primary,
                                                  size: 30,
                                                  weight: 300,
                                                ),
                                                text: Text(
                                                  L10n.of(context)!
                                                      .applying,
                                                  style: TextStyle(
                                                    color: AppColor
                                                        .paragraph,
                                                    fontSize: 13,
                                                  ),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                badgeContent:
                                                _badgeContent(
                                                    OrderStatus
                                                        .doerApplying
                                                        .name),
                                              ),
                                            ),
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                onPress: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const DoDealRecordsScreen(
                                                        tabIndex: 1,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                },
                                                icon: Icon(
                                                  Symbols.note_alt,
                                                  color: AppColor.primary,
                                                  size: 30,
                                                  weight: 300,
                                                ),
                                                text: Text(
                                                  L10n.of(context)!
                                                      .inProgress,
                                                  style: TextStyle(
                                                    color: AppColor
                                                        .paragraph,
                                                    fontSize: 13,
                                                  ),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                badgeContent:
                                                _badgeContent(
                                                    OrderStatus
                                                        .doerProcessing
                                                        .name),
                                              ),
                                            ),
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                onPress: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const DoDealRecordsScreen(
                                                        tabIndex: 2,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                },
                                                icon: Icon(
                                                  Symbols
                                                      .assignment_turned_in,
                                                  color: AppColor.primary,
                                                  size: 30,
                                                  weight: 300,
                                                ),
                                                text: Text(
                                                  L10n.of(context)!
                                                      .confirming,
                                                  style: TextStyle(
                                                    color: AppColor
                                                        .paragraph,
                                                    fontSize: 13,
                                                  ),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                badgeContent:
                                                _badgeContent(
                                                    OrderStatus
                                                        .doerPaying
                                                        .name),
                                              ),
                                            ),
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                onPress: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const DoDealRecordsScreen(
                                                        tabIndex: 3,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                },
                                                icon: Icon(
                                                  Symbols.reviews,
                                                  color: AppColor.primary,
                                                  size: 30,
                                                  weight: 300,
                                                ),
                                                text: Text(
                                                  L10n.of(context)!.pRate,
                                                  style: TextStyle(
                                                    color: AppColor
                                                        .paragraph,
                                                    fontSize: 13,
                                                  ),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                badgeContent:
                                                _badgeContent(
                                                    OrderStatus
                                                        .doerRating
                                                        .name),
                                              ),
                                            ),
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                onPress: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const DoDealRecordsScreen(
                                                        tabIndex: 4,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                },
                                                icon: Icon(
                                                  Symbols.sms,
                                                  color: AppColor.primary,
                                                  size: 30,
                                                  weight: 300,
                                                ),
                                                text: Text(
                                                  L10n.of(context)!
                                                      .pReply,
                                                  style: TextStyle(
                                                    color: AppColor
                                                        .paragraph,
                                                    fontSize: 13,
                                                  ),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                badgeContent:
                                                _badgeContent(
                                                    OrderStatus
                                                        .doerReplying
                                                        .name),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  margin: const EdgeInsets.fromLTRB(
                                      15, 15, 15, 0),
                                  padding: const EdgeInsets.fromLTRB(
                                      10, 5, 10, 10),
                                  decoration: roundedBoxWithShadow,
                                  child: Column(
                                    children: [
                                      SizedBox(
                                        height: 42,
                                        child: Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment
                                              .spaceBetween,
                                          children: [
                                            Text(
                                              //  卖盲盒tab
                                              L10n.of(context)!
                                                  .profileMineCardPassiveOrders,
                                              style: TextStyle(
                                                color: AppColor.title,
                                                fontSize: 16,
                                                fontWeight:
                                                FontWeight.w500,
                                              ),
                                            ),
                                            //  全部记录按钮处理
                                            TextButton(
                                              // Disable splash
                                              style: ButtonStyle(
                                                overlayColor:
                                                WidgetStateProperty
                                                    .all(
                                                  Colors.transparent,
                                                ),
                                              ),
                                              onPressed: () {
                                                if (context.mounted) {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const MysteryAllRecord(),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                }
                                              },
                                              child: Text(
                                                L10n.of(context)!
                                                    .allRecords,
                                                style: TextStyle(
                                                  color:
                                                  AppColor.paragraph,
                                                  fontSize: 13,
                                                ),
                                                textAlign: TextAlign.end,
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                        const EdgeInsets.symmetric(
                                            vertical: 6.0),
                                        child: Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment
                                              .spaceEvenly,
                                          children: [
                                            // 待发布
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                onPress: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const PostMysteryScreen(
                                                        tabIndex: 0,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                    // 更新数量
                                                    if (!context.mounted)
                                                      return;
                                                    updateMysteryCount();
                                                  });
                                                },
                                                icon: Icon(
                                                  Symbols.draft,
                                                  color: AppColor.primary,
                                                  size: 30,
                                                  weight: 300,
                                                ),
                                                text: Text(
                                                  L10n.of(context)!.pPost,
                                                  style: TextStyle(
                                                    color: AppColor
                                                        .paragraph,
                                                    fontSize: 13,
                                                  ),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                badgeContent:
                                                _mysteryBadgeContent(
                                                    MysteryDealStatus
                                                        .pending),
                                              ),
                                            ),
                                            // 待接单
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                onPress: () async {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const PostMysteryScreen(
                                                        tabIndex: 1,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                },
                                                icon: IconTheme(
                                                  data:
                                                  const IconThemeData(
                                                    weight: 1000,
                                                  ),
                                                  child: Icon(
                                                    Symbols.plagiarism,
                                                    color:
                                                    AppColor.primary,
                                                    size: 30,
                                                    weight: 300,
                                                  ),
                                                ),
                                                text: Text(
                                                  L10n.of(context)!
                                                      .pApply,
                                                  style: TextStyle(
                                                    color: AppColor
                                                        .paragraph,
                                                    fontSize: 13,
                                                  ),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                badgeContent:
                                                _mysteryBadgeContent(
                                                    MysteryDealStatus
                                                        .post),
                                              ),
                                            ),
                                            // 待完成 / 待支付 / 待确认
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                onPress: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const PostMysteryScreen(
                                                        tabIndex: 2,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                },
                                                icon: Icon(
                                                  Symbols.task,
                                                  color: AppColor.primary,
                                                  size: 30,
                                                  weight: 300,
                                                ),
                                                text: Text(
                                                  L10n.of(context)!
                                                      .pComplete,
                                                  style: TextStyle(
                                                    color: AppColor
                                                        .paragraph,
                                                    fontSize: 13,
                                                  ),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                badgeContent:
                                                _myOrderBadgeContent(
                                                    MysteryOrderStatus
                                                        .executing),
                                              ),
                                            ),
                                            // 已完成
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                onPress: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const PostMysteryScreen(
                                                        tabIndex: 3,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                },
                                                icon: Icon(
                                                  Symbols.reviews,
                                                  color: AppColor.primary,
                                                  size: 30,
                                                  weight: 300,
                                                ),
                                                text: Text(
                                                  L10n.of(context)!.pRate,
                                                  style: TextStyle(
                                                    color: AppColor
                                                        .paragraph,
                                                    fontSize: 13,
                                                  ),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                badgeContent:
                                                _myOrderBadgeContent(
                                                    MysteryOrderStatus
                                                        .rate),
                                              ),
                                            ),
                                            // 回应/失败
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                onPress: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const PostMysteryScreen(
                                                        tabIndex: 4,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                },
                                                icon: Icon(
                                                  Symbols.sms,
                                                  color: AppColor.primary,
                                                  size: 30,
                                                  weight: 300,
                                                ),
                                                text: Text(
                                                  L10n.of(context)!
                                                      .pReply,
                                                  style: TextStyle(
                                                    color: AppColor
                                                        .paragraph,
                                                    fontSize: 13,
                                                  ),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                badgeContent:
                                                _myOrderBadgeContent(
                                                    MysteryOrderStatus
                                                        .debatable),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          onRefresh: () async {
                            await fetchData();
                          }),
                      // 普通任务
                      RefreshIndicator(
                          child: SingleChildScrollView(
                            physics:
                            const AlwaysScrollableScrollPhysics(),
                            child: Column(
                              children: [
                                Container(
                                  margin: const EdgeInsets.fromLTRB(
                                      15, 15, 15, 0),
                                  padding: const EdgeInsets.fromLTRB(
                                      10, 5, 10, 10),
                                  decoration: roundedBoxWithShadow,
                                  child: Column(
                                    children: [
                                      SizedBox(
                                        height: 42,
                                        child: Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment
                                              .spaceBetween,
                                          children: [
                                            Text(
                                              L10n.of(context)!
                                                  .profileMineCardPostedTasks,
                                              style: TextStyle(
                                                color: AppColor.title,
                                                fontSize: 16,
                                                fontWeight:
                                                FontWeight.w500,
                                              ),
                                            ),
                                            TextButton(
                                              // Disable splash
                                              style: ButtonStyle(
                                                overlayColor:
                                                WidgetStateProperty
                                                    .all(
                                                  Colors.transparent,
                                                ),
                                              ),
                                              onPressed: () {
                                                if (context.mounted) {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const AllRecordScreen(
                                                        isPost: true,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                }
                                              },
                                              child: Text(
                                                L10n.of(context)!
                                                    .allRecords,
                                                style: TextStyle(
                                                  color:
                                                  AppColor.paragraph,
                                                  fontSize: 13,
                                                ),
                                                textAlign: TextAlign.end,
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                        const EdgeInsets.symmetric(
                                            vertical: 6.0),
                                        child: Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment
                                              .spaceEvenly,
                                          children: [
                                            // 待发布
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                onPress: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const PostDealRecordsScreen(
                                                        tabIndex: 0,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                },
                                                icon: Icon(
                                                  Symbols.draft,
                                                  color: AppColor.primary,
                                                  size: 30,
                                                  weight: 300,
                                                ),
                                                text: Text(
                                                  L10n.of(context)!.pPost,
                                                  style: TextStyle(
                                                    color: AppColor
                                                        .paragraph,
                                                    fontSize: 13,
                                                  ),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                badgeContent:
                                                _badgeContent(
                                                    OrderStatus
                                                        .dealerPost
                                                        .name),
                                              ),
                                            ),
                                            // 待接单
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                onPress: () async {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const PostDealRecordsScreen(
                                                        tabIndex: 1,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                },
                                                icon: IconTheme(
                                                  data:
                                                  const IconThemeData(
                                                    weight: 1000,
                                                  ),
                                                  child: Icon(
                                                    Symbols.plagiarism,
                                                    color:
                                                    AppColor.primary,
                                                    size: 30,
                                                    weight: 300,
                                                  ),
                                                ),
                                                text: Text(
                                                  L10n.of(context)!
                                                      .pApply,
                                                  style: TextStyle(
                                                    color: AppColor
                                                        .paragraph,
                                                    fontSize: 13,
                                                  ),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                badgeContent:
                                                _badgeContent(
                                                    OrderStatus
                                                        .dealerApply
                                                        .name),
                                              ),
                                            ),
                                            // 待完成
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                onPress: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const PostDealRecordsScreen(
                                                        tabIndex: 2,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                },
                                                icon: Icon(
                                                  Symbols.task,
                                                  color: AppColor.primary,
                                                  size: 30,
                                                  weight: 300,
                                                ),
                                                text: Text(
                                                  L10n.of(context)!
                                                      .pComplete,
                                                  style: TextStyle(
                                                    color: AppColor
                                                        .paragraph,
                                                    fontSize: 13,
                                                  ),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                badgeContent:
                                                _badgeContent(
                                                    OrderStatus
                                                        .dealerWaiting
                                                        .name),
                                              ),
                                            ),
                                            // 待评价
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                onPress: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const PostDealRecordsScreen(
                                                        tabIndex: 3,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                },
                                                icon: Icon(
                                                  Symbols.reviews,
                                                  color: AppColor.primary,
                                                  size: 30,
                                                  weight: 300,
                                                ),
                                                text: Text(
                                                  L10n.of(context)!.pRate,
                                                  style: TextStyle(
                                                    color: AppColor
                                                        .paragraph,
                                                    fontSize: 13,
                                                  ),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                badgeContent:
                                                _badgeContent(
                                                    OrderStatus
                                                        .dealerRate
                                                        .name),
                                              ),
                                            ),
                                            // 回应/失败
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                onPress: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const PostDealRecordsScreen(
                                                        tabIndex: 4,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                },
                                                icon: Icon(
                                                  Symbols.sms,
                                                  color: AppColor.primary,
                                                  size: 30,
                                                  weight: 300,
                                                ),
                                                text: Text(
                                                  L10n.of(context)!
                                                      .pReply,
                                                  style: TextStyle(
                                                    color: AppColor
                                                        .paragraph,
                                                    fontSize: 13,
                                                  ),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                badgeContent:
                                                _badgeContent(
                                                    OrderStatus
                                                        .dealerReply
                                                        .name),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  margin: const EdgeInsets.fromLTRB(
                                      15, 15, 15, 5),
                                  padding: const EdgeInsets.fromLTRB(
                                      10, 5, 10, 10),
                                  decoration: roundedBoxWithShadow,
                                  child: Column(
                                    children: [
                                      SizedBox(
                                        height: 42,
                                        child: Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment
                                              .spaceBetween,
                                          children: [
                                            Text(
                                              L10n.of(context)!
                                                  .profileMineCardInvitedExperts,
                                              style: TextStyle(
                                                color: AppColor.title,
                                                fontSize: 16,
                                                fontWeight:
                                                FontWeight.w500,
                                              ),
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.of(context)
                                                    .push(
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                    const MysteryAllApplication(),
                                                  ),
                                                )
                                                    .then((value) {
                                                  _controller
                                                      ?.dismissInfoPopup();
                                                });
                                              },
                                              child: Text(
                                                L10n.of(context)!
                                                    .allRecords,
                                                style: TextStyle(
                                                  color:
                                                  AppColor.paragraph,
                                                  fontSize: 13,
                                                ),
                                                textAlign: TextAlign.end,
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                      Padding(
                                        padding:
                                        const EdgeInsets.symmetric(
                                            vertical: 6.0),
                                        child: Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment
                                              .spaceEvenly,
                                          children: [
                                            // 申请中
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                onPress: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder:
                                                          (context) =>
                                                      //  玩盲盒
                                                      const DoMysteryScreen(
                                                        tabIndex: 0,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                },
                                                icon: Icon(
                                                  Symbols
                                                      .integration_instructions,
                                                  color: AppColor.primary,
                                                  size: 30,
                                                  weight: 300,
                                                ),
                                                text: Text(
                                                  L10n.of(context)!
                                                      .applying,
                                                  style: TextStyle(
                                                    color: AppColor
                                                        .paragraph,
                                                    fontSize: 13,
                                                  ),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                badgeContent:
                                                _orderBadgeContent(
                                                    MysteryOrderStatus
                                                        .applying),
                                              ),
                                            ),
                                            // 待支付
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                onPress: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const DoMysteryScreen(
                                                        tabIndex: 1,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                },
                                                icon: Icon(
                                                  Symbols.note_alt,
                                                  color: AppColor.primary,
                                                  size: 30,
                                                  weight: 300,
                                                ),
                                                text: Text(
                                                  L10n.of(context)!
                                                      .pendingPayment,
                                                  style: TextStyle(
                                                    color: AppColor
                                                        .paragraph,
                                                    fontSize: 13,
                                                  ),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                badgeContent:
                                                _orderBadgeContent(
                                                    MysteryOrderStatus
                                                        .pending),
                                              ),
                                            ),
                                            // 进行中 / 待确认
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                  onPress: () {
                                                    Navigator.of(context)
                                                        .push(
                                                      MaterialPageRoute(
                                                        builder: (context) =>
                                                        const DoMysteryScreen(
                                                          tabIndex: 2,
                                                        ),
                                                      ),
                                                    )
                                                        .then((value) {
                                                      _controller
                                                          ?.dismissInfoPopup();
                                                    });
                                                  },
                                                  icon: Icon(
                                                    Symbols
                                                        .assignment_turned_in,
                                                    color:
                                                    AppColor.primary,
                                                    size: 30,
                                                    weight: 300,
                                                  ),
                                                  text: Text(
                                                    L10n.of(context)!
                                                        .confirming,
                                                    style: TextStyle(
                                                      color: AppColor
                                                          .paragraph,
                                                      fontSize: 13,
                                                    ),
                                                    textAlign:
                                                    TextAlign.center,
                                                  ),
                                                  badgeContent:
                                                  _orderBadgeContent(
                                                      MysteryOrderStatus
                                                          .confirm)),
                                            ),
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                  onPress: () {
                                                    Navigator.of(context)
                                                        .push(
                                                      MaterialPageRoute(
                                                        builder: (context) =>
                                                        const DoMysteryScreen(
                                                          tabIndex: 3,
                                                        ),
                                                      ),
                                                    )
                                                        .then((value) {
                                                      _controller
                                                          ?.dismissInfoPopup();
                                                    });
                                                  },
                                                  icon: Icon(
                                                    Symbols.reviews,
                                                    color:
                                                    AppColor.primary,
                                                    size: 30,
                                                    weight: 300,
                                                  ),
                                                  text: Text(
                                                    L10n.of(context)!
                                                        .pRate,
                                                    style: TextStyle(
                                                      color: AppColor
                                                          .paragraph,
                                                      fontSize: 13,
                                                    ),
                                                    textAlign:
                                                    TextAlign.center,
                                                  ),
                                                  badgeContent:
                                                  _orderBadgeContent(
                                                      MysteryOrderStatus
                                                          .rate)),
                                            ),
                                            SizedBox(
                                              width:
                                              MediaQuery.of(context)
                                                  .size
                                                  .width *
                                                  0.17,
                                              child: IconTextButton(
                                                onPress: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                      const DoMysteryScreen(
                                                        tabIndex: 4,
                                                      ),
                                                    ),
                                                  )
                                                      .then((value) {
                                                    _controller
                                                        ?.dismissInfoPopup();
                                                  });
                                                },
                                                icon: Icon(
                                                  Symbols.sms,
                                                  color: AppColor.primary,
                                                  size: 30,
                                                  weight: 300,
                                                ),
                                                text: Text(
                                                  L10n.of(context)!
                                                      .pReply,
                                                  style: TextStyle(
                                                    color: AppColor
                                                        .paragraph,
                                                    fontSize: 13,
                                                  ),
                                                  textAlign:
                                                  TextAlign.center,
                                                ),
                                                badgeContent:
                                                _orderBadgeContent(
                                                    MysteryOrderStatus
                                                        .debatable),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          onRefresh: () async {
                            await fetchData();
                          }),
                      // 评级记录
                      RefreshIndicator(
                          child: SingleChildScrollView(
                            physics:
                            const AlwaysScrollableScrollPhysics(),
                            child: Column(
                              children: [
                                Container(
                                  decoration: roundedBoxWithShadow,
                                  margin: const EdgeInsets.all(15),
                                  child: Column(
                                    children: [
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      IntrinsicHeight(
                                        child: Padding(
                                          padding: const EdgeInsets.only(
                                              top: 6.0),
                                          child: Row(
                                            mainAxisAlignment:
                                            MainAxisAlignment
                                                .spaceEvenly,
                                            children: [
                                              Text.rich(
                                                TextSpan(
                                                  children: [
                                                    TextSpan(
                                                      text: AppLocalization
                                                          .currentLocale ==
                                                          SupportedLocale
                                                              .en
                                                          ? '${L10n.of(context)!.buyTime2.split(' ')[0]}\n'
                                                          : '${L10n.of(context)!.buyTime2.substring(0, 1)}\n',
                                                      style: TextStyle(
                                                        fontSize: 22,
                                                        color: AppColor
                                                            .primary,
                                                      ),
                                                    ),
                                                    TextSpan(
                                                      text: AppLocalization
                                                          .currentLocale ==
                                                          SupportedLocale
                                                              .en
                                                          ? L10n.of(
                                                          context)!
                                                          .buyTime2
                                                          .split(
                                                          ' ')[1]
                                                          : L10n.of(
                                                          context)!
                                                          .buyTime2
                                                          .substring(
                                                          1),
                                                      style: TextStyle(
                                                        fontSize: 15,
                                                        color: AppColor
                                                            .primary,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                textAlign:
                                                TextAlign.center,
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          RatingRecordsScreen(
                                                            tabIndex: 0,
                                                            userId: _user.id!,
                                                            isPost: true,
                                                          ),
                                                    ),
                                                  );
                                                },
                                                child: Column(
                                                  children: [
                                                    Text(
                                                      '${!isFetching ? countEstimate(score['create']['good']) : 0}',
                                                      style: TextStyle(
                                                        color: AppColor
                                                            .secondary,
                                                        fontSize: 20,
                                                      ),
                                                    ),
                                                    const SizedBox(
                                                      height: 3,
                                                    ),
                                                    Container(
                                                      decoration:
                                                      BoxDecoration(
                                                        color: AppColor
                                                            .primary,
                                                        borderRadius:
                                                        BorderRadius
                                                            .circular(
                                                            5),
                                                      ),
                                                      padding:
                                                      const EdgeInsets
                                                          .symmetric(
                                                          horizontal:
                                                          8,
                                                          vertical:
                                                          3),
                                                      child: Text(
                                                        L10n.of(context)!
                                                            .good,
                                                        style:
                                                        const TextStyle(
                                                          color: Colors
                                                              .white,
                                                          fontSize: 13,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              VerticalDivider(
                                                thickness: 0.5,
                                                indent: 15,
                                                endIndent: 15,
                                                color: AppColor.paragraph
                                                    .withOpacity(0.7),
                                                width: 0,
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          RatingRecordsScreen(
                                                            tabIndex: 1,
                                                            userId: _user.id!,
                                                            isPost: true,
                                                          ),
                                                    ),
                                                  );
                                                },
                                                child: Column(
                                                  children: [
                                                    Text(
                                                      '${!isFetching ? countEstimate(score['create']['mid']) : 0}',
                                                      style: TextStyle(
                                                        color: AppColor
                                                            .secondary,
                                                        fontSize: 20,
                                                      ),
                                                    ),
                                                    const SizedBox(
                                                      height: 3,
                                                    ),
                                                    Container(
                                                      decoration:
                                                      BoxDecoration(
                                                        color: AppColor
                                                            .primary,
                                                        borderRadius:
                                                        BorderRadius
                                                            .circular(
                                                            5),
                                                      ),
                                                      padding:
                                                      const EdgeInsets
                                                          .symmetric(
                                                          horizontal:
                                                          8,
                                                          vertical:
                                                          3),
                                                      child: Text(
                                                        L10n.of(context)!
                                                            .mid,
                                                        style:
                                                        const TextStyle(
                                                          color: Colors
                                                              .white,
                                                          fontSize: 13,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              VerticalDivider(
                                                thickness: 0.5,
                                                indent: 15,
                                                endIndent: 15,
                                                color: AppColor.paragraph
                                                    .withOpacity(0.7),
                                                width: 0,
                                              ),
                                              TextButton(
                                                onPressed: () {
                                                  Navigator.of(context)
                                                      .push(
                                                    MaterialPageRoute(
                                                      builder: (context) =>
                                                          RatingRecordsScreen(
                                                            tabIndex: 2,
                                                            userId: _user.id!,
                                                            isPost: true,
                                                          ),
                                                    ),
                                                  );
                                                },
                                                child: Column(
                                                  children: [
                                                    Text(
                                                      '${!isFetching ? countEstimate(score['create']['bad']) : 0}',
                                                      style: TextStyle(
                                                        color: AppColor
                                                            .secondary,
                                                        fontSize: 20,
                                                      ),
                                                    ),
                                                    const SizedBox(
                                                      height: 3,
                                                    ),
                                                    Container(
                                                      decoration:
                                                      BoxDecoration(
                                                        color: AppColor
                                                            .primary,
                                                        borderRadius:
                                                        BorderRadius
                                                            .circular(
                                                            5),
                                                      ),
                                                      padding:
                                                      const EdgeInsets
                                                          .symmetric(
                                                          horizontal:
                                                          8,
                                                          vertical:
                                                          3),
                                                      child: Text(
                                                        L10n.of(context)!
                                                            .bad,
                                                        style:
                                                        const TextStyle(
                                                          color: Colors
                                                              .white,
                                                          fontSize: 14,
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      SizedBox(
                                        width: MediaQuery.of(context)
                                            .size
                                            .width,
                                        child: !isFetching
                                            ? Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment
                                              .spaceEvenly,
                                          children: [
                                            for (int i = 0;
                                            i <
                                                postCriteria
                                                    .length;
                                            i++)
                                              SizedBox(
                                                width: MediaQuery.of(
                                                    context)
                                                    .size
                                                    .width *
                                                    0.2,
                                                child: Text(
                                                  '${score['create']['c${i + 1}']}\n${postCriteria[i]}',
                                                  style: TextStyle(
                                                    fontSize: AppLocalization
                                                        .currentLocale ==
                                                        SupportedLocale
                                                            .en
                                                        ? 13
                                                        : 14,
                                                    color: AppColor
                                                        .paragraph,
                                                  ),
                                                  textAlign:
                                                  TextAlign
                                                      .center,
                                                  maxLines: 3,
                                                ),
                                              ),
                                          ],
                                        )
                                            : Container(),
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                        children: [
                                          Container(
                                            margin: const EdgeInsets.only(
                                                top: 10),
                                            width: MediaQuery.of(context)
                                                .size
                                                .width *
                                                0.4,
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: AppColor.primary,
                                              ),
                                              borderRadius:
                                              BorderRadius.circular(
                                                  5),
                                            ),
                                            child: TextButton(
                                              onPressed: () {
                                                Navigator.of(context)
                                                    .push(
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        PartnerPostDealScreen(
                                                          tabIndex: 0,
                                                          partnerId:
                                                          _user.id!,
                                                        ),
                                                  ),
                                                );
                                              },
                                              style: TextButton.styleFrom(
                                                padding: EdgeInsets.zero,
                                                tapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                              ),
                                              child: Row(
                                                mainAxisSize:
                                                MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    '${L10n.of(context)!.completedDeal2} ',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: AppColor
                                                          .primary,
                                                    ),
                                                  ),
                                                  Text(
                                                    countEstimate(count[
                                                    'dealer_done'] ??
                                                        0),
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: AppColor
                                                          .secondary,
                                                      fontWeight:
                                                      FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          Container(
                                            margin: const EdgeInsets.only(
                                                top: 10),
                                            width: MediaQuery.of(context)
                                                .size
                                                .width *
                                                0.4,
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: AppColor.primary,
                                              ),
                                              borderRadius:
                                              BorderRadius.circular(
                                                  5),
                                            ),
                                            child: TextButton(
                                              onPressed: () {
                                                Navigator.of(context)
                                                    .push(
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        PartnerPostDealScreen(
                                                          tabIndex: 1,
                                                          partnerId:
                                                          _user.id!,
                                                        ),
                                                  ),
                                                );
                                              },
                                              style: TextButton.styleFrom(
                                                padding: EdgeInsets.zero,
                                                tapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                              ),
                                              child: Row(
                                                mainAxisSize:
                                                MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    '${L10n.of(context)!.cancelDeal2} ',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: AppColor
                                                          .primary,
                                                    ),
                                                  ),
                                                  Text(
                                                    countEstimate(count[
                                                    'dealer_cancel_dealing'] ??
                                                        0),
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: AppColor
                                                          .secondary,
                                                      fontWeight:
                                                      FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          )
                                        ],
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  margin: const EdgeInsets.fromLTRB(
                                      15, 0, 15, 15),
                                  decoration: roundedBoxWithShadow,
                                  child: Column(
                                    children: [
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      IntrinsicHeight(
                                        child: Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment
                                              .spaceEvenly,
                                          children: [
                                            Text.rich(
                                              TextSpan(
                                                children: [
                                                  TextSpan(
                                                    text: AppLocalization
                                                        .currentLocale ==
                                                        SupportedLocale
                                                            .en
                                                        ? '${L10n.of(context)!.takeTime.split(' ')[0]}\n'
                                                        : '${L10n.of(context)!.takeTime.substring(0, 1)}\n',
                                                    style: TextStyle(
                                                      fontSize: 22,
                                                      color: AppColor
                                                          .primary,
                                                    ),
                                                  ),
                                                  TextSpan(
                                                    text: AppLocalization
                                                        .currentLocale ==
                                                        SupportedLocale
                                                            .en
                                                        ? L10n.of(
                                                        context)!
                                                        .takeTime
                                                        .split(' ')[1]
                                                        : L10n.of(
                                                        context)!
                                                        .takeTime
                                                        .substring(1),
                                                    style: TextStyle(
                                                      fontSize: 15,
                                                      color: AppColor
                                                          .primary,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.of(context)
                                                    .push(
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        RatingRecordsScreen(
                                                          tabIndex: 0,
                                                          userId: _user.id!,
                                                          isPost: false,
                                                        ),
                                                  ),
                                                );
                                              },
                                              child: Column(
                                                children: [
                                                  Text(
                                                    '${!isFetching ? countEstimate(score['accept']['good']) : 0}',
                                                    style: TextStyle(
                                                      color: AppColor
                                                          .secondary,
                                                      fontSize: 20,
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    height: 3,
                                                  ),
                                                  Container(
                                                    decoration:
                                                    BoxDecoration(
                                                      color: AppColor
                                                          .primary,
                                                      borderRadius:
                                                      BorderRadius
                                                          .circular(
                                                          5),
                                                    ),
                                                    padding:
                                                    const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 8,
                                                        vertical: 3),
                                                    child: Text(
                                                      L10n.of(context)!
                                                          .good,
                                                      style:
                                                      const TextStyle(
                                                        color:
                                                        Colors.white,
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            VerticalDivider(
                                              thickness: 0.5,
                                              indent: 15,
                                              endIndent: 15,
                                              color: AppColor.paragraph
                                                  .withOpacity(0.7),
                                              width: 0,
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.of(context)
                                                    .push(
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        RatingRecordsScreen(
                                                          tabIndex: 1,
                                                          userId: _user.id!,
                                                          isPost: false,
                                                        ),
                                                  ),
                                                );
                                              },
                                              child: Column(
                                                children: [
                                                  Text(
                                                    '${!isFetching ? countEstimate(score['accept']['mid']) : 0}',
                                                    style: TextStyle(
                                                      color: AppColor
                                                          .secondary,
                                                      fontSize: 20,
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    height: 3,
                                                  ),
                                                  Container(
                                                    decoration:
                                                    BoxDecoration(
                                                      color: AppColor
                                                          .primary,
                                                      borderRadius:
                                                      BorderRadius
                                                          .circular(
                                                          5),
                                                    ),
                                                    padding:
                                                    const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 8,
                                                        vertical: 3),
                                                    child: Text(
                                                      L10n.of(context)!
                                                          .mid,
                                                      style:
                                                      const TextStyle(
                                                        color:
                                                        Colors.white,
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            VerticalDivider(
                                              thickness: 0.5,
                                              indent: 15,
                                              endIndent: 15,
                                              color: AppColor.paragraph
                                                  .withOpacity(0.7),
                                              width: 0,
                                            ),
                                            TextButton(
                                              onPressed: () {
                                                Navigator.of(context)
                                                    .push(
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        RatingRecordsScreen(
                                                          tabIndex: 2,
                                                          userId: _user.id!,
                                                          isPost: false,
                                                        ),
                                                  ),
                                                );
                                              },
                                              child: Column(
                                                children: [
                                                  Text(
                                                    '${!isFetching ? countEstimate(score['accept']['bad']) : 0}',
                                                    style: TextStyle(
                                                      color: AppColor
                                                          .secondary,
                                                      fontSize: 20,
                                                    ),
                                                  ),
                                                  const SizedBox(
                                                    height: 3,
                                                  ),
                                                  Container(
                                                    decoration:
                                                    BoxDecoration(
                                                      color: AppColor
                                                          .primary,
                                                      borderRadius:
                                                      BorderRadius
                                                          .circular(
                                                          5),
                                                    ),
                                                    padding:
                                                    const EdgeInsets
                                                        .symmetric(
                                                        horizontal: 8,
                                                        vertical: 3),
                                                    child: Text(
                                                      L10n.of(context)!
                                                          .bad,
                                                      style:
                                                      const TextStyle(
                                                        color:
                                                        Colors.white,
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                      SizedBox(
                                        width: MediaQuery.of(context)
                                            .size
                                            .width,
                                        child: !isFetching
                                            ? Row(
                                          mainAxisAlignment:
                                          MainAxisAlignment
                                              .spaceEvenly,
                                          children: [
                                            for (int i = 0;
                                            i <
                                                doCriteria
                                                    .length;
                                            i++)
                                              SizedBox(
                                                width: MediaQuery.of(
                                                    context)
                                                    .size
                                                    .width *
                                                    0.2,
                                                child: Text(
                                                  '${score['accept']['c${i + 1}']}\n${doCriteria[i]}',
                                                  style: TextStyle(
                                                    fontSize: AppLocalization
                                                        .currentLocale ==
                                                        SupportedLocale
                                                            .en
                                                        ? 13
                                                        : 14,
                                                    color: AppColor
                                                        .paragraph,
                                                  ),
                                                  textAlign:
                                                  TextAlign
                                                      .center,
                                                  maxLines: 3,
                                                ),
                                              ),
                                          ],
                                        )
                                            : Container(),
                                      ),
                                      Row(
                                        mainAxisAlignment:
                                        MainAxisAlignment.spaceEvenly,
                                        children: [
                                          Container(
                                            margin: const EdgeInsets
                                                .symmetric(vertical: 10),
                                            width: MediaQuery.of(context)
                                                .size
                                                .width *
                                                0.26,
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: AppColor.primary,
                                              ),
                                              borderRadius:
                                              BorderRadius.circular(
                                                  5),
                                            ),
                                            child: TextButton(
                                              onPressed: () {
                                                Navigator.of(context)
                                                    .push(
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        PartnerDoDealScreen(
                                                          tabIndex: 0,
                                                          partnerId:
                                                          _user.id!,
                                                        ),
                                                  ),
                                                );
                                              },
                                              style: TextButton.styleFrom(
                                                padding: EdgeInsets.zero,
                                                tapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                              ),
                                              child: Row(
                                                mainAxisSize:
                                                MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    '${L10n.of(context)!.completedDeal2} ',
                                                    textAlign:
                                                    TextAlign.center,
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: AppColor
                                                          .primary,
                                                    ),
                                                  ),
                                                  Text(
                                                    countEstimate(count[
                                                    'doer_done'] ??
                                                        0),
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: AppColor
                                                          .secondary,
                                                      fontWeight:
                                                      FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          Container(
                                            margin: const EdgeInsets
                                                .symmetric(vertical: 10),
                                            width: MediaQuery.of(context)
                                                .size
                                                .width *
                                                0.26,
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: AppColor.primary,
                                              ),
                                              borderRadius:
                                              BorderRadius.circular(
                                                  5),
                                            ),
                                            child: TextButton(
                                              onPressed: () {
                                                Navigator.of(context)
                                                    .push(
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        PartnerDoDealScreen(
                                                          tabIndex: 1,
                                                          partnerId:
                                                          _user.id!,
                                                        ),
                                                  ),
                                                );
                                              },
                                              style: TextButton.styleFrom(
                                                padding: EdgeInsets.zero,
                                                tapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                              ),
                                              child: Row(
                                                mainAxisSize:
                                                MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    '${L10n.of(context)!.failedDeal2} ',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: AppColor
                                                          .primary,
                                                    ),
                                                  ),
                                                  Text(
                                                    countEstimate(count[
                                                    'doer_fail'] ??
                                                        0),
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: AppColor
                                                          .secondary,
                                                      fontWeight:
                                                      FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          Container(
                                            margin: const EdgeInsets
                                                .symmetric(vertical: 10),
                                            width: MediaQuery.of(context)
                                                .size
                                                .width *
                                                0.26,
                                            decoration: BoxDecoration(
                                              border: Border.all(
                                                color: AppColor.primary,
                                              ),
                                              borderRadius:
                                              BorderRadius.circular(
                                                  5),
                                            ),
                                            child: TextButton(
                                              onPressed: () {
                                                Navigator.of(context)
                                                    .push(
                                                  MaterialPageRoute(
                                                    builder: (context) =>
                                                        PartnerDoDealScreen(
                                                          tabIndex: 2,
                                                          partnerId:
                                                          _user.id!,
                                                        ),
                                                  ),
                                                );
                                              },
                                              style: TextButton.styleFrom(
                                                padding: EdgeInsets.zero,
                                                tapTargetSize:
                                                MaterialTapTargetSize
                                                    .shrinkWrap,
                                              ),
                                              child: Row(
                                                mainAxisSize:
                                                MainAxisSize.min,
                                                children: [
                                                  Text(
                                                    '${L10n.of(context)!.cancelDeal2} ',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: AppColor
                                                          .primary,
                                                    ),
                                                  ),
                                                  Text(
                                                    countEstimate(count[
                                                    'doer_cancel_dealing'] ??
                                                        0),
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      color: AppColor
                                                          .secondary,
                                                      fontWeight:
                                                      FontWeight.w600,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(
                                        height: 10,
                                      ),
                                    ],
                                  ),
                                )
                              ],
                            ),
                          ),
                          onRefresh: () async {
                            await fetchData();
                          }),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    )
        : SizedBox();
  }

  Widget buildBalanceSection(BuildContext context){
    TextStyle labelStyle = TextStyle(
      color: AppColor.primary,
      fontSize: 12,
      fontWeight: FontWeight.w400,
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      child: Row(
        children: [
          // 按钮 1：CV 余额
          Expanded(
            child: CustomDealButton(
              color: AppColor.primary,
              isOutlined: true,
              onPressed: () => pushScreen(context, ContributionHistoryScreen()),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('CV', style: labelStyle),
                  Text('${currency.format(_user.cvBalance)}', style: labelStyle),
                ],
              ),
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: CustomDealButton(
              color: AppColor.primary,
              isOutlined: true,
              onPressed: () async=> await navigatorToWithdraw(),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(L10n.of(context)!.balance2, style: labelStyle),
                  Text('${getCurrencySymbol()}${currency.format(_user.balance)}', style: labelStyle),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> navigatorToWithdraw() async {
    if(_user.kyc == UserVerifyStatus.confirmed &&
        _user.withdrawStatus == UserVerifyStatus.confirmed){
      Navigator.of(context).push(
        MaterialPageRoute(
            builder: (context) => WithdrawScreen()
        ),
      );
      return;
    }else if(_user.kyc != UserVerifyStatus.confirmed){
      if(_user.kyc == UserVerifyStatus.pending){
        pushScreen(context, IdentityVerifyScreen());
        return;
      }else{
        context.loaderOverlay.show();
        try{
          final model = await IdentityVerifyModel.getLasterModel();
          if(!context.mounted)return;
          if(model != null){
            pushScreen(context, IdentityVerifyScreen(initialStatus: _user.kyc,model: model,));
          }
        }finally{
          context.loaderOverlay.hide();
        }
        return;
      }
    }else if(_user.withdrawStatus != UserVerifyStatus.confirmed){
      if(_user.withdrawStatus == UserVerifyStatus.pending){
        pushScreen(context, BankVerifyScreen());
      }else{
        context.loaderOverlay.show();
        try{
          final res = await Future.wait([
            BankVerifyModel.getModel(),
            IdentityVerifyModel.getLasterModel()
          ]);
          final bank = res[0] as BankVerifyModel?;
          final identity = res[1] as IdentityVerifyModel;
          if(!context.mounted)return;
          if(bank != null){
            pushScreen(context, BankVerifyScreen(initialModel: bank, accountHolderName: identity.idName,));
          }
        }finally{
          context.loaderOverlay.hide();
        }
      }
    }

  }
}

/// 「激活接B奖励」横幅：将每秒倒计时刷新收敛在组件内，避免整页每秒重建。
class _QualifiedMissionBanner extends StatefulWidget {
  const _QualifiedMissionBanner({
    required this.user,
    required this.onOpenGuide,
    this.onUserRefetched,
  });

  final User user;
  final VoidCallback onOpenGuide;
  /// 限时窗口到期后拉取用户资料完成时调用，用于同步父级依赖 `_user` 的 UI（与旧版父级 `setState` 行为一致）。
  final VoidCallback? onUserRefetched;

  @override
  State<_QualifiedMissionBanner> createState() => _QualifiedMissionBannerState();
}

class _QualifiedMissionBannerState extends State<_QualifiedMissionBanner> {
  Timer? _ticker;
  bool _refetchingQualifiedWindow = false;

  bool _shouldShowPreOpenHint(User user) {
    if (user.qualifiedWindowStartedAt == null) return false;
    final raw = Global.settings['order_acceptance_opened_at']?.toString();
    if (raw == null) return true;
    var value = raw.trim();
    if (value.isEmpty || value.toLowerCase() == 'null') return true;
    if (!value.contains('T') && RegExp(r'^\d{4}-\d{2}-\d{2}\s+\d').hasMatch(value)) {
      value = value.replaceFirst(RegExp(r'\s+'), 'T');
    }
    final openedAt = DateTime.tryParse(value);
    if (openedAt == null) return true;
    return DateTime.now().isBefore(openedAt);
  }

  @override
  void initState() {
    super.initState();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      final endsAt = widget.user.qualifiedWindowEndsAt;
      if (widget.user.jiebActivatedAt != null ||
          endsAt == null ||
          _shouldShowPreOpenHint(widget.user)) {
        return;
      }
      final left = endsAt.difference(DateTime.now());
      if (left.inSeconds <= 0 && !_refetchingQualifiedWindow) {
        _refetchingQualifiedWindow = true;
        widget.user.fetchUserData(context).then((_) {
          _refetchingQualifiedWindow = false;
          if (!mounted) return;
          setState(() {});
          widget.onUserRefetched?.call();
        }).catchError((_) {
          _refetchingQualifiedWindow = false;
        });
      }
      setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  String _qualifiedMissionCountdownText(BuildContext context, DateTime endsAt) {
    final diff = endsAt.difference(DateTime.now());
    if (diff.inSeconds <= 0) {
      return L10n.of(context)!.qualifiedMissionRemainingCountdownEmpty;
    }
    return durationFormat(diff, TimeFormat.units);
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.user;
    final guideRow = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          L10n.of(context)!.qualifiedMissionActivateGuide,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: Color(0xFF8A5A00),
          ),
        ),
        const SizedBox(width: 2),
        const Icon(
          Icons.chevron_right,
          size: 16,
          color: Color(0xFF8A5A00),
        ),
      ],
    );

    // App 内 jieb_activated 已完成，本库 jieb_qualified 尚未同步为 true。
    if (user.jiebActivatedAt != null) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(15, 8, 15, 0),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8DD),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFFFE082)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              L10n.of(context)!.qualifiedMissionPostAppJiebPendingLine1,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: Color(0xFF5D4037),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              L10n.of(context)!.qualifiedMissionPostAppJiebPendingLine2,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Color(0xFF6D4C41),
              ),
            ),
          ],
        ),
      );
    }

    if (_shouldShowPreOpenHint(user)) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(15, 8, 15, 0),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8DD),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFFFE082)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    L10n.of(context)!.qualifiedMissionActivateTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF5D4037),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: widget.onOpenGuide,
                  child: guideRow,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              L10n.of(context)!.qualifiedMissionPreOpenHint,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF6D4C41),
              ),
            ),
          ],
        ),
      );
    }

    // 未开表：仅一行，左标题、右「激活说明」。
    if (user.qualifiedWindowEndsAt == null) {
      return Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(15, 8, 15, 0),
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF8DD),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: const Color(0xFFFFE082)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Text(
                    L10n.of(context)!.qualifiedMissionActivateTitle,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF5D4037),
                    ),
                  ),
                ),
                GestureDetector(
                  onTap: widget.onOpenGuide,
                  child: guideRow,
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.fromLTRB(15, 8, 15, 0),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF8DD),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFFFE082)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  L10n.of(context)!.qualifiedMissionActivateTitle,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF5D4037),
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                _qualifiedMissionCountdownText(
                  context,
                  user.qualifiedWindowEndsAt!,
                ),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF5D4037),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  L10n.of(context)!.qualifiedMissionPeriodBuySellLine(
                    user.qualifiedBuyCompleted,
                    user.qualifiedBuyRequired,
                    user.qualifiedSellCompleted,
                    user.qualifiedSellRequired,
                  ),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF6D4C41),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: widget.onOpenGuide,
                child: guideRow,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
