import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:info_popup/info_popup.dart';
import 'package:intl/intl.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../config/definition.dart';
import '../../../enums/mystery_deal_status.dart';
import '../../../enums/supported_locale.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/partner.dart';
import '../../../models/review.dart';
import '../../../models/translation.dart';
import '../../../models/user.dart';
import '../../../styles/box_decoration.dart';
import '../../../styles/color.dart';
import '../../../styles/material_icon_assets.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/action_guard_mixin.dart';
import '../../../utils/block_repository.dart';
import '../../../utils/common.dart';
import '../../../utils/deal.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../../../utils/share_util.dart';
import '../../../utils/toast.dart';
import '../../../widgets/composes/zoomable_preview_image.dart';
import '../../../widgets/popup_menu.dart';
import '../../../widgets/screen/view_mystery_screen.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../../home/widgets/component/deal_list.dart';
import '../../order/apis/mystery_api.dart';
import '../../order/apis/mystery_favorites_api.dart';
import '../mystery_deal_record/mystery_application_selection_screen.dart';
import '../widgets/mystery_deal_record.dart';
import '../widgets/no_record.dart';
import 'partner_do_deal_screen.dart';
import 'partner_post_deal_screen.dart';
import 'report_screen.dart';
import 'static_records/rating_records_screen.dart';

GetIt _getIt = GetIt.instance;

class PartnerDetailsScreen extends StatefulWidget {
  final Partner partner;
  final bool isUser;
  const PartnerDetailsScreen({
    super.key,
    required this.partner,
    this.isUser = false,
  });

  @override
  State<PartnerDetailsScreen> createState() => _PartnerDetailsScreenState();
}

class _PartnerDetailsScreenState extends State<PartnerDetailsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 2,
    vsync: this,
  );
  late final PageController _pageController = PageController();
  late Partner _partner;
  int _currentPage = 0;
  final User user = _getIt.get<User>();
  int _activeTab = 0; // 0: 服务 1: 任务
  late final InfoPopupController _controller;
  Map<String, dynamic> count = {};
  Map<String, dynamic> score = {};
  bool isFetching = true;
  List<String> postCriteria = [];
  List<String> doCriteria = [];
  final RefreshController _refreshController = RefreshController(initialRefresh: false);
  bool _isFetching = false; // to avoid duplicate attemps at fetching from api

  int _page = 1;
  final List<dynamic> _orders = [];
  PaginatedData<List<dynamic>>? _response;
  final ScrollController _scrollController = ScrollController();
  bool _canScroll = true;
  bool isBlocked = false;
  Future<void> _refresh() async {
    setState(() {
      _orders.clear();
      _isFetching = false;
      _page = 1;
    });
    await _fetch();
    _refreshController.refreshCompleted(resetFooterState: false);
  }

  Future<void> _fetch() async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<dynamic>>? response;
    try {
      if (context.mounted) {
        response = await User.fetchUserOrderHistory(
            userId: _partner.id,
            page: _page,
            type: _activeTab == 0 ? 'mystery' : 'deal'
        );
      }
      _response = response;
      if (_response != null) _orders.addAll(_response!.data);
      setState(() {
        _page++;
        _isFetching = false;
      });
      if (!_response!.hasNextPage()) {
        _refreshController.loadNoData();
      } else {
        _refreshController.loadComplete();
      }
      // Wait for scroll controller to get the max extent of the page
      await Future.delayed(const Duration(milliseconds: 50));
      _scrollListener();
    } on InternetConnectionException catch (_) {
    } catch (e) {
      if (mounted) AppToast.warn(L10n.of(context)!.noResult);
    }
  }

  @override
  void initState() {
    _partner = widget.partner;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();

      try{
        final results = await Future.wait([
          _fetch(),
          User.getStatusCount(id: _partner.id),
          Partner.fetchPartnerScores(context, id: _partner.id),
          User.getBlockStatus(_partner.id),
          Partner.fetchPartnerById(_partner.id),
        ]);
        if(!mounted)return;
        Map<String, List<dynamic>> criteria = Review.criteriaNames!;
        for (var reason in criteria['post'] ?? []) {
          postCriteria.add(
            Translation.fromFieldName('name', reason).get(AppLocalization.currentLocale ?? SupportedLocale.en),
          );
        }
        for (var reason in criteria['do'] ?? []) {
          doCriteria.add(
            Translation.fromFieldName('name', reason).get(AppLocalization.currentLocale ?? SupportedLocale.en),
          );
        }
        setState(() {
          count = results[1] as Map<String, dynamic>;
          score = results[2] as Map<String, dynamic>;
          isBlocked = results[3] as bool;
          final fetched = results[4] as Partner?;
          if (fetched != null) {
            _partner = fetched;
          }
          isFetching = false;
        });
      }catch(e){

      }finally{
        if(mounted) context.loaderOverlay.hide();
      }
    });
    _tabController.addListener(() {
      if (_tabController.index != _currentPage) {
        _pageController.animateToPage(
          _currentPage,
          duration: const Duration(milliseconds: 300),
          curve: Curves.ease,
        );
      }
    });
    _pageController.addListener(() {
      if (_pageController.page != _currentPage) {
        _tabController.animateTo(
          _currentPage,
          duration: const Duration(milliseconds: 300),
          curve: Curves.ease,
        );
      }
    });
    super.initState();
  }

  void _scrollListener() {
    if (_scrollController.hasClients && _scrollController.position.maxScrollExtent > 0) {
      _canScroll = true;
    } else {
      _canScroll = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios,
            color: Colors.white,
          ),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        actions: widget.isUser
            ? null
            : <Widget>[
          IconButton(onPressed: ()=> ShareUtil.shareUser(partner: _partner), icon: Icon(
            Icons.share,
            color: Colors.white,
            size: 20,
          )),
          PopupMenu(
            items: [
              if(!isBlocked)...[
                PopupMenuItem(
                  value: 0,
                  onTap: _onBlock,
                  child: Row(
                    children: [
                      Text(
                        L10n.of(context)!.block,
                        style: const TextStyle(
                          color: Colors.black,
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                ),
                const PopupMenuDivider(
                  height: 5,
                ),
              ],
              PopupMenuItem(
                value: 1,
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (context) => ReportScreen(
                        partner: _partner,
                        type: ReportType.user,
                      ),
                    ),
                  );
                },
                child: Row(
                  children: [
                    Text(
                      L10n.of(context)!.report,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 13,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
        title: Image.asset(
          'assets/images/icon_108x108.png',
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
      // Dismiss popup when tap anywhere on screen other than the popup content
      body: SafeArea(child: GestureDetector(
        onTap: () {
          if (_partner.description != null) {
            _controller.dismissInfoPopup();
          }
        },
        child: ScrollConfiguration(
          behavior: DisableScrollGlow(),
          child: SingleChildScrollView(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(15, 18, 15, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      /*SizedBox(
                        width: 100,
                        child: GestureDetector(
                          onTap: () {
                            Navigator.of(context).push(
                              PageRouteBuilder(
                                opaque: false,
                                barrierColor: Colors.black.withOpacity(0.7),
                                pageBuilder: (context, animation, secondaryAnimation) => Stack(
                                  children: [
                                    PhotoView.customChild(
                                      backgroundDecoration: const BoxDecoration(color: Colors.transparent),
                                      minScale: 0.7,
                                      maxScale: 3.5,
                                      child: Center(
                                        child: appImage(
                                          _partner.avatar,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      top: 20,
                                      right: 10,
                                      child: TextButton(
                                        onPressed: () {
                                          Navigator.of(context).pop();
                                        },
                                        style: TextButton.styleFrom(
                                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          minimumSize: const Size(0, 0),
                                        ),
                                        child: const Icon(
                                          Icons.close,
                                          color: Colors.white,
                                        ),
                                      ),
                                    )
                                  ],
                                ),
                              ),
                            );
                          },
                          child: CircleAvatar(
                            radius: 50.0,
                            backgroundImage: appNetworkImage(_partner.avatar),
                            backgroundColor: Colors.transparent,
                          ),
                        ),
                      ),*/
                      ZoomablePreviewImage(
                        imageUrl: _partner.avatar,
                        height: 100,
                        width: 100,
                        protectScreenOnPreview: false,
                        needZoom: false,
                        isCircle: true,
                        previewBarrierAlpha: 0.7,
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Expanded(
                                    child: Text.rich(
                                      TextSpan(
                                        children: [
                                          TextSpan(text: _partner.username),
                                          if (_partner.isKycConfirmed)
                                            WidgetSpan(
                                              alignment: PlaceholderAlignment.middle,
                                              child: _buildProfileStatusBadge(
                                                asset: MaterialIconAssets.verified,
                                                tip: L10n.of(context)!.confirmed,
                                              ),
                                            ),
                                        ],
                                      ),
                                      style: TextStyle(
                                        height: 1.3,
                                        fontSize: 18,
                                        color: AppColor.primary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                              if (_partner.showTitle || _partner.dob != null)
                                Row(
                                  children: [
                                    if (_partner.showTitle) ...[
                                      Image.asset(
                                        _partner.title.id == 1
                                            ? MaterialIconAssets.genderMale
                                            : MaterialIconAssets.genderFemale,
                                        width: 18,
                                        height: 18,
                                        fit: BoxFit.contain,
                                      ),
                                      const SizedBox(width: 3),
                                    ],
                                    if (_partner.dob != null) ...[
                                      Text(
                                        L10n.of(context)!.ageTitle,
                                        style: TextStyle(
                                          color: AppColor.primary,
                                          fontSize: 11,
                                        ),
                                        strutStyle: AppLocalization.currentLocale == SupportedLocale.en
                                            ? const StrutStyle(
                                          height: 1.4,
                                        )
                                            : null,
                                      ),
                                      const SizedBox(
                                        width: 3,
                                      ),
                                      Text(
                                        _partner.showAge
                                            ? '${calculateAge(DateTime.parse(_partner.dob!))}${L10n.of(context)!.age}'
                                            : getAgeRangeString(calculateAge(DateTime.parse(_partner.dob!)), context),
                                        style: const TextStyle(
                                          fontSize: 14,
                                        ),
                                        strutStyle: const StrutStyle(
                                          height: 1.4,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              Row(
                                children: [
                                  Text(
                                    L10n.of(context)!.register,
                                    style: TextStyle(
                                      color: AppColor.primary,
                                      fontSize: 11,
                                    ),
                                    strutStyle: AppLocalization.currentLocale == SupportedLocale.en
                                        ? const StrutStyle(
                                      height: 1.4,
                                    )
                                        : null,
                                  ),
                                  const SizedBox(
                                    width: 3,
                                  ),
                                  Text(
                                    DateFormat('yyyy-MM-dd').format(DateTime.parse(_partner.registerDate)).toString(),
                                    style: const TextStyle(
                                      fontSize: 14,
                                    ),
                                    strutStyle: const StrutStyle(
                                      height: 1.4,
                                    ),
                                  ),
                                ],
                              ),
                              _partner.description == null || (_partner.description?.isEmpty ?? true)
                                  ? Container()
                                  : InfoPopupWidget(
                                onControllerCreated: (controller) {
                                  setState(() {
                                    _controller = controller;
                                  });
                                },
                                contentOffset: Offset(
                                  -MediaQuery.of(context).size.width * 0.1,
                                  3,
                                ),
                                indicatorOffset: Offset(
                                  -MediaQuery.of(context).size.width * 0.165,
                                  3,
                                ),
                                dismissTriggerBehavior: PopupDismissTriggerBehavior.manuel,
                                customContent: () => Container(
                                  width: MediaQuery.of(context).size.width * 0.9,
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.grey,
                                    ),
                                  ),
                                  padding: const EdgeInsets.all(8),
                                  child: Text(_partner.description!,
                                      style: const TextStyle(
                                        fontSize: 14,
                                      )),
                                ),
                                arrowTheme: InfoPopupArrowTheme(
                                  color: AppColor.primary,
                                ),
                                child: GestureDetector(
                                  onTap: () {
                                    _controller.isShowing ? _controller.dismissInfoPopup() : _controller.show();
                                  },
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          _partner.description!,
                                          style: const TextStyle(
                                            fontSize: 14,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.fade,
                                          softWrap: false,
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_drop_down,
                                        color: AppColor.primary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(
                  height: 25,
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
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
                      width: MediaQuery.of(context).size.width,
                      height: 40,
                      alignment: Alignment.center,
                      child: Theme(
                        data: ThemeData(
                          textTheme: GoogleFonts.getTextTheme(Global.settings['google_font_family']).merge(
                            const TextTheme(
                              bodySmall: TextStyle(letterSpacing: -0.3),
                              bodyMedium: TextStyle(letterSpacing: -0.3),
                              bodyLarge: TextStyle(letterSpacing: -0.3),
                            ),
                          ),
                        ),
                        child: TabBar(
                          tabAlignment: TabAlignment.fill,
                          indicatorSize: TabBarIndicatorSize.tab,
                          labelPadding: EdgeInsets.zero,
                          controller: _tabController,
                          indicatorColor: AppColor.secondary,
                          labelColor: AppColor.secondary,
                          unselectedLabelColor: AppColor.paragraph,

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
                          tabs: [
                            Tab(
                              child: Text(
                                L10n.of(context)!.ratingsRecord,
                                style: TextStyle(
                                  fontSize: 14,

                                ),
                                softWrap: false,
                                overflow: TextOverflow.fade,
                              ),
                            ),
                            Tab(
                              child: Text(
                                L10n.of(context)!.publishedDeal,
                                style: TextStyle(
                                  fontSize: 14,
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
                          _scrollListener();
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
                        Column(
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
                                      padding: const EdgeInsets.only(top: 6.0),
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                        children: [
                                          Text.rich(
                                            TextSpan(
                                              children: [
                                                TextSpan(
                                                  text: AppLocalization.currentLocale == SupportedLocale.en
                                                      ? '${L10n.of(context)!.buyTime2.split(' ')[0]}\n'
                                                      : '${L10n.of(context)!.buyTime2.substring(0, 1)}\n',
                                                  style: TextStyle(
                                                    fontSize: 22,
                                                    color: AppColor.primary,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text: AppLocalization.currentLocale == SupportedLocale.en
                                                      ? L10n.of(context)!.buyTime2.split(' ')[1]
                                                      : L10n.of(context)!.buyTime2.substring(1),
                                                  style: TextStyle(
                                                    fontSize: 15,
                                                    color: AppColor.primary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            textAlign: TextAlign.center,
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => RatingRecordsScreen(
                                                    tabIndex: 0,
                                                    userId: _partner.id,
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
                                                    color: AppColor.secondary,
                                                    fontSize: 20,
                                                  ),
                                                ),
                                                const SizedBox(
                                                  height: 3,
                                                ),
                                                Container(
                                                  decoration: BoxDecoration(
                                                    color: AppColor.primary,
                                                    borderRadius: BorderRadius.circular(5),
                                                  ),
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                  child: Text(
                                                    L10n.of(context)!.good,
                                                    style: const TextStyle(
                                                      color: Colors.white,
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
                                            color: AppColor.paragraph.withOpacity(0.7),
                                            width: 0,
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => RatingRecordsScreen(
                                                    tabIndex: 1,
                                                    userId: _partner.id,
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
                                                    color: AppColor.secondary,
                                                    fontSize: 20,
                                                  ),
                                                ),
                                                const SizedBox(
                                                  height: 3,
                                                ),
                                                Container(
                                                  decoration: BoxDecoration(
                                                    color: AppColor.primary,
                                                    borderRadius: BorderRadius.circular(5),
                                                  ),
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                  child: Text(
                                                    L10n.of(context)!.mid,
                                                    style: const TextStyle(
                                                      color: Colors.white,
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
                                            color: AppColor.paragraph.withOpacity(0.7),
                                            width: 0,
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => RatingRecordsScreen(
                                                    tabIndex: 2,
                                                    userId: _partner.id,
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
                                                    color: AppColor.secondary,
                                                    fontSize: 20,
                                                  ),
                                                ),
                                                const SizedBox(
                                                  height: 3,
                                                ),
                                                Container(
                                                  decoration: BoxDecoration(
                                                    color: AppColor.primary,
                                                    borderRadius: BorderRadius.circular(5),
                                                  ),
                                                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                  child: Text(
                                                    L10n.of(context)!.bad,
                                                    style: const TextStyle(
                                                      color: Colors.white,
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
                                    width: MediaQuery.of(context).size.width,
                                    child: !isFetching
                                        ? Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: [
                                        for (int i = 0; i < postCriteria.length; i++)
                                          SizedBox(
                                            width: MediaQuery.of(context).size.width * 0.2,
                                            child: Text(
                                              '${score['create']['c${i + 1}']}\n${postCriteria[i]}',
                                              style: TextStyle(
                                                fontSize: AppLocalization.currentLocale == SupportedLocale.en ? 13 : 14,
                                                color: AppColor.paragraph,
                                              ),
                                              textAlign: TextAlign.center,
                                              maxLines: 3,
                                            ),
                                          ),
                                      ],
                                    )
                                        : Container(),
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      Container(
                                        margin: const EdgeInsets.only(top: 10),
                                        width: MediaQuery.of(context).size.width * 0.4,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: AppColor.primary,
                                          ),
                                          borderRadius: BorderRadius.circular(5),
                                        ),
                                        child: TextButton(
                                          onPressed: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) => PartnerPostDealScreen(
                                                  tabIndex: 0,
                                                  partnerId: _partner.id,
                                                ),
                                              ),
                                            );
                                          },
                                          style: TextButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                '${L10n.of(context)!.completedDeal2} ',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: AppColor.primary,
                                                ),
                                              ),
                                              Text(
                                                countEstimate(count['dealer_done'] ?? 0),
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: AppColor.secondary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Container(
                                        margin: const EdgeInsets.only(top: 10),
                                        width: MediaQuery.of(context).size.width * 0.4,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: AppColor.primary,
                                          ),
                                          borderRadius: BorderRadius.circular(5),
                                        ),
                                        child: TextButton(
                                          onPressed: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) => PartnerPostDealScreen(
                                                  tabIndex: 1,
                                                  partnerId: _partner.id,
                                                ),
                                              ),
                                            );
                                          },
                                          style: TextButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                '${L10n.of(context)!.cancelDeal2} ',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: AppColor.primary,
                                                ),
                                              ),
                                              Text(
                                                countEstimate(count['dealer_cancel_dealing'] ?? 0),
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: AppColor.secondary,
                                                  fontWeight: FontWeight.w600,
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
                              margin: const EdgeInsets.fromLTRB(15, 0, 15, 15),
                              decoration: roundedBoxWithShadow,
                              child: Column(
                                children: [
                                  const SizedBox(
                                    height: 10,
                                  ),
                                  IntrinsicHeight(
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: [
                                        Text.rich(
                                          TextSpan(
                                            children: [
                                              TextSpan(
                                                text: AppLocalization.currentLocale == SupportedLocale.en
                                                    ? '${L10n.of(context)!.takeTime.split(' ')[0]}\n'
                                                    : '${L10n.of(context)!.takeTime.substring(0, 1)}\n',
                                                style: TextStyle(
                                                  fontSize: 22,
                                                  color: AppColor.primary,
                                                ),
                                              ),
                                              TextSpan(
                                                text: AppLocalization.currentLocale == SupportedLocale.en
                                                    ? L10n.of(context)!.takeTime.split(' ')[1]
                                                    : L10n.of(context)!.takeTime.substring(1),
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  color: AppColor.primary,
                                                ),
                                              ),
                                            ],
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) => RatingRecordsScreen(
                                                  tabIndex: 0,
                                                  userId: _partner.id,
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
                                                  color: AppColor.secondary,
                                                  fontSize: 20,
                                                ),
                                              ),
                                              const SizedBox(
                                                height: 3,
                                              ),
                                              Container(
                                                decoration: BoxDecoration(
                                                  color: AppColor.primary,
                                                  borderRadius: BorderRadius.circular(5),
                                                ),
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                child: Text(
                                                  L10n.of(context)!.good,
                                                  style: const TextStyle(
                                                    color: Colors.white,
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
                                          color: AppColor.paragraph.withOpacity(0.7),
                                          width: 0,
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) => RatingRecordsScreen(
                                                  tabIndex: 1,
                                                  userId: _partner.id,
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
                                                  color: AppColor.secondary,
                                                  fontSize: 20,
                                                ),
                                              ),
                                              const SizedBox(
                                                height: 3,
                                              ),
                                              Container(
                                                decoration: BoxDecoration(
                                                  color: AppColor.primary,
                                                  borderRadius: BorderRadius.circular(5),
                                                ),
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                child: Text(
                                                  L10n.of(context)!.mid,
                                                  style: const TextStyle(
                                                    color: Colors.white,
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
                                          color: AppColor.paragraph.withOpacity(0.7),
                                          width: 0,
                                        ),
                                        TextButton(
                                          onPressed: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) => RatingRecordsScreen(
                                                  tabIndex: 2,
                                                  userId: _partner.id,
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
                                                  color: AppColor.secondary,
                                                  fontSize: 20,
                                                ),
                                              ),
                                              const SizedBox(
                                                height: 3,
                                              ),
                                              Container(
                                                decoration: BoxDecoration(
                                                  color: AppColor.primary,
                                                  borderRadius: BorderRadius.circular(5),
                                                ),
                                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                                child: Text(
                                                  L10n.of(context)!.bad,
                                                  style: const TextStyle(
                                                    color: Colors.white,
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
                                    width: MediaQuery.of(context).size.width,
                                    child: !isFetching
                                        ? Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                      children: [
                                        for (int i = 0; i < doCriteria.length; i++)
                                          SizedBox(
                                            width: MediaQuery.of(context).size.width * 0.2,
                                            child: Text(
                                              '${score['accept']['c${i + 1}']}\n${doCriteria[i]}',
                                              style: TextStyle(
                                                fontSize: AppLocalization.currentLocale == SupportedLocale.en ? 13 : 14,
                                                color: AppColor.paragraph,
                                              ),
                                              textAlign: TextAlign.center,
                                              maxLines: 3,
                                            ),
                                          ),
                                      ],
                                    )
                                        : Container(),
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                    children: [
                                      Container(
                                        margin: const EdgeInsets.symmetric(vertical: 10),
                                        width: MediaQuery.of(context).size.width * 0.26,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: AppColor.primary,
                                          ),
                                          borderRadius: BorderRadius.circular(5),
                                        ),
                                        child: TextButton(
                                          onPressed: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) => PartnerDoDealScreen(
                                                  tabIndex: 0,
                                                  partnerId: _partner.id,
                                                ),
                                              ),
                                            );
                                          },
                                          style: TextButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                '${L10n.of(context)!.completedDeal2} ',
                                                textAlign: TextAlign.center,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: AppColor.primary,
                                                ),
                                              ),
                                              Text(
                                                countEstimate(count['doer_done'] ?? 0),
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: AppColor.secondary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Container(
                                        margin: const EdgeInsets.symmetric(vertical: 10),
                                        width: MediaQuery.of(context).size.width * 0.26,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: AppColor.primary,
                                          ),
                                          borderRadius: BorderRadius.circular(5),
                                        ),
                                        child: TextButton(
                                          onPressed: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) => PartnerDoDealScreen(
                                                  tabIndex: 1,
                                                  partnerId: _partner.id,
                                                ),
                                              ),
                                            );
                                          },
                                          style: TextButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                '${L10n.of(context)!.failedDeal2} ',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: AppColor.primary,
                                                ),
                                              ),
                                              Text(
                                                countEstimate(count['doer_fail'] ?? 0),
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: AppColor.secondary,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Container(
                                        margin: const EdgeInsets.symmetric(vertical: 10),
                                        width: MediaQuery.of(context).size.width * 0.26,
                                        decoration: BoxDecoration(
                                          border: Border.all(
                                            color: AppColor.primary,
                                          ),
                                          borderRadius: BorderRadius.circular(5),
                                        ),
                                        child: TextButton(
                                          onPressed: () {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) => PartnerDoDealScreen(
                                                  tabIndex: 2,
                                                  partnerId: _partner.id,
                                                ),
                                              ),
                                            );
                                          },
                                          style: TextButton.styleFrom(
                                            padding: EdgeInsets.zero,
                                            tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                          ),
                                          child: Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              Text(
                                                '${L10n.of(context)!.cancelDeal2} ',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: AppColor.primary,
                                                ),
                                              ),
                                              Text(
                                                countEstimate(count['doer_cancel_dealing'] ?? 0),
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: AppColor.secondary,
                                                  fontWeight: FontWeight.w600,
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
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.67,
                          child: Column(
                            children: [
                              _buildTopSwitcher(),
                              Expanded(child: SmartRefresher(
                                controller: _refreshController,
                                enablePullDown: true,
                                enablePullUp: true,
                                onRefresh: _refresh,
                                onLoading: _fetch,
                                footer: customFooter(
                                  hide: !_canScroll,
                                ),
                                child: _isFetching
                                    ? Container()
                                    : _orders.isEmpty
                                    ? const NoRecord()
                                    : ListView.builder(
                                  controller: _scrollController,
                                  itemCount: _orders.length,
                                  itemBuilder: (context, index) {
                                    final item = _orders[index];
                                    if(item is Order){
                                      Order order = _orders[index];
                                      return DealList(
                                        order: order,
                                        search: false,
                                        onTap: user.id == order.owner?.id
                                            ? () async {
                                          await pagePresetByStatus(
                                            context: context,
                                            order: order,
                                            user: user,
                                          ).then((page) {
                                            Navigator.of(context).push(
                                              MaterialPageRoute(
                                                builder: (context) => page,
                                              ),
                                            );
                                          });
                                        }
                                            : () async {
                                          bool apply = applied(
                                            order.applicantsId,
                                            user.id,
                                          );
                                          bool cancelledDeal = cannotApply(
                                            order.cancelRecord,
                                            order.cancelApplicantsId,
                                            user.id,
                                          );
                                          context.loaderOverlay.show();
                                          await Order.viewDeal(
                                            order: order,
                                            context: context,
                                          ).then((deal) {
                                            if (deal != null) {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => ViewOrderScreen(
                                                    enableShare: true,
                                                    order: deal,
                                                    floatingButtonColor:
                                                    apply || cancelledDeal ? AppColor.paragraph.withOpacity(0.2) : AppColor.primary,
                                                    reportable: true,
                                                    floatingButtonText: apply
                                                        ? Text(
                                                      L10n.of(context)!.applied,
                                                      style: TextStyle(
                                                        color: AppColor.paragraph.withOpacity(0.5),
                                                        fontSize: 14,
                                                      ),
                                                    )
                                                        : cancelledDeal
                                                        ? Text(
                                                      L10n.of(context)!.cannotApply,
                                                      style: TextStyle(
                                                        color: AppColor.paragraph.withOpacity(0.5),
                                                        fontSize: 14,
                                                      ),
                                                    )
                                                        : Text(
                                                      L10n.of(context)!.apply,
                                                      style: const TextStyle(
                                                        color: Colors.white,
                                                        fontSize: 14,
                                                      ),
                                                    ),
                                                    floatingButtonAction: apply || cancelledDeal
                                                        ? () {}
                                                        : () async {
                                                      await runGuardedApply(context, () async {
                                                        applyConfirmationDialog(
                                                          context: context,
                                                          order: order,
                                                        );
                                                      });
                                                    },
                                                    btnDescription: cancelledDeal ? '*${L10n.of(context)!.cannotApplyTip}' : null,
                                                  ),
                                                ),
                                              );
                                            }
                                            context.loaderOverlay.hide();
                                          });
                                        },
                                      );
                                    }else{
                                      MysteryDeal deal = _orders[index];
                                      return MysteryDealRecord(
                                        deal: deal,
                                        showBorder: true,
                                        onTap: () async {
                                          _mysteryOnTap(context, deal);
                                        },
                                      );
                                    }
                                  },
                                ),
                              ))
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                )
              ],
            ),
          ),
        ),
      )),
    );
  }

  Future<void> _mysteryOnTap(BuildContext context, MysteryDeal deal) async{
    final isOwner = deal.owner?.id == user.id;
    if(isOwner){
      context.loaderOverlay.show();
      /*Navigator.of(context).push(MaterialPageRoute(
                builder: (context) => MysteryApplicantsScreen(
                      deal: deal,
                    )));*/
      final newDealFuture = MysteryApi.getMysteryDetails(id: deal.id);
      final favoriteFuture =  MysteryFavoritesApi.checkFavorites(mysteryId: deal.id);
      final favorite = await favoriteFuture;
      final newDeal = await newDealFuture;
      if(context.mounted && newDeal != null){
        context.loaderOverlay.hide();
        final locked = newDeal.mysteryOwnerMustCloseNotUnpublish;
        final apps = newDeal.applicationsCount > 0;
        final closeFormKey = GlobalKey<FormState>();
        Navigator.of(context).push(MaterialPageRoute(
            builder: (context) => ViewMysteryScreen(
              deal: newDeal,
              initFavorite: favorite,
              customButtonText: locked
                  ? L10n.of(context)!.closeItem
                  : (apps
                  ? L10n.of(context)!
                  .application(newDeal.applicationsCount)
                  : L10n.of(context)!.unpublish),
              customButtonColor: Colors.red,
              customOnPressed: locked
                  ? () {
                final controller = TextEditingController();
                showCloseDialog(
                    context: context,
                    order: newDeal,
                    formKey: closeFormKey,
                    controller: controller);
              }
                  : (apps
                  ? () {
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (context) =>
                        MysteryApplicationSelectionScreen(
                          deal: newDeal,
                        )));
              }
                  : () {
                showUnpublishDealDialog(
                    deal: newDeal, context: context);
              }),
            )));
      }
    }else{
      try {
        context.loaderOverlay.show();
        final newDealFuture = MysteryApi.getMysteryDetails(id: deal.id);
        bool favorite = false;
        if(user.isLoggedIn){
          final favoriteFuture = MysteryFavoritesApi.checkFavorites(mysteryId: deal.id);
          favorite = await favoriteFuture;
        }
        final newDeal = await newDealFuture;
        if (newDeal != null && context.mounted ) {
          context.loaderOverlay.hide();
          if(newDeal.statusId == MysteryDealStatus.post.id) {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => ViewMysteryScreen(deal: newDeal, initFavorite: favorite, reportable: true,)),
            );
          }else{
            genericDialog(context: context, title: L10n.of(context)!.failedDeal2, msg: L10n.of(context)!.itemInactive);
          }
        }
      } finally {
        if (context.mounted) context.loaderOverlay.hide();
      }
    }
  }

  Widget _buildProfileStatusBadge({
    required String asset,
    required String tip,
  }) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: GestureDetector(
        onTap: () => AppToast.info(tip),
        behavior: HitTestBehavior.opaque,
        child: Image.asset(
          asset,
          width: 22,
          height: 22,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  Widget _buildTopSwitcher() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _tabButton(title: L10n.of(context)!.partnerTaPassiveOrders, index: 0),
          const SizedBox(width: 12),
          _tabButton(title: L10n.of(context)!.partnerTaPostedTasks, index: 1),
        ],
      ),
    );
  }

  Widget _tabButton({required String title, required int index}){
    bool isSelect = _activeTab == index;
    return TextButton(
      onPressed: () async {
        if(isSelect)return;
        setState(() {
          _activeTab = index;
          _orders.clear();
          _page = 1;
        });
        _refreshController.requestRefresh();
      },
      style: TextButton.styleFrom(
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: Size.zero,
        splashFactory: NoSplash.splashFactory,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color:  isSelect
              ? AppColor.primary
              : Colors.transparent,
          border: Border.all(color: AppColor.primary),
          borderRadius: BorderRadius.circular(5),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelect
                ? Colors.white
                : AppColor.primary,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Future<void> _onBlock()async{
    await twoBtnDialog(
        context: context,
        title: L10n.of(context)!.blockConfirmTitle,
        msg: L10n.of(context)!.blockConfirmMsg,
        submitText: L10n.of(context)!.confirm,
        onSubmit: ()async{
          Navigator.of(context).pop();
          context.loaderOverlay.show();
          try {
            final res =
            await BlockRepository.block(_partner.id);
            if (res && mounted) {
              AppToast.success(L10n.of(context)!.saveSuccess);
              setState(() {
                isBlocked = true;
              });
            }
          } catch (e) {
            if (mounted) {
              AppToast.warn(L10n.of(context)!.unknownError);
            }
          } finally {
            if (mounted) context.loaderOverlay.hide();
          }
        });
  }
}
