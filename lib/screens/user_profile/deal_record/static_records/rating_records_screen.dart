import 'package:flutter/material.dart';

import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import '../../../../config/definition.dart';
import '../../../../enums/rating_level.dart';
import '../../../../exceptions/no_internet_exception.dart';
import '../../../../l10n/l10n.dart';
import '../../../../models/paginated_data.dart';
import '../../../../models/review.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
import '../../../../utils/package.dart';
import '../../../../utils/toast.dart';
import '../../widgets/no_record.dart';
import '../../widgets/rating_record.dart';

class RatingRecordsScreen extends StatefulWidget {
  final int tabIndex;
  final int userId;
  final bool isPost;
  const RatingRecordsScreen({
    super.key,
    required this.tabIndex,
    required this.userId,
    required this.isPost,
  });

  @override
  State<RatingRecordsScreen> createState() => _RatingRecordsScreenState();
}

class _RatingRecordsScreenState extends State<RatingRecordsScreen> with SingleTickerProviderStateMixin {
  late final TabController _tabController = TabController(
    length: 3,
    vsync: this,
    initialIndex: widget.tabIndex,
  );
  late final PageController _pageController = PageController(
    initialPage: widget.tabIndex,
  );

  late final Map<RatingLevel, ptr.RefreshController> _refreshController = Map.fromEntries(
    RatingLevel.values.map((level) => MapEntry(level, ptr.RefreshController(initialRefresh: false))),
  );

  /// Fetching status for each tab
  final Map<RatingLevel, bool> _isFetching = Map.fromEntries(
    RatingLevel.values.map((type) => MapEntry(type, false)),
  );
  late int _currentPage = widget.tabIndex;
  Map<RatingLevel, List<dynamic>> _reviews = {};

  /// Pagination page number
  Map<RatingLevel, int> _page = {};
  RatingLevel _getRatingLevelFromIndex(int index) {
    return RatingLevel.values[index.clamp(0, RatingLevel.values.length - 1)];
  }

  final List<bool> _canScroll = List.filled(3, false);
  final List<ScrollController> _scrollController = List.generate(3, (_) => ScrollController());

  late RatingLevel _currentPageRatingLevel = _getRatingLevelFromIndex(_currentPage);
  PaginatedData<List<Review>>? _response;
  Future<void> _fetch(RatingLevel level) async {
    if (_isFetching[level]!) return;
    _isFetching[level] = true;
    PaginatedData<List<Review>>? response;
    try {
      if (context.mounted) {
        response = await Review.fetchPartnerReviews(
          context,
          userId: widget.userId,
          isPost: widget.isPost,
          query: {
            'rating': level.name,
            'page': _page[level].toString(),
            'country_code': AppLocalization.currentCountryCode,
          },
        );
      }

      _response = response;
      if (_response != null) _reviews[level]!.addAll(_response!.data);
      setState(() {
        _page.update(
          level,
          (value) => ++value,
          ifAbsent: () => 1,
        );
        _isFetching[level] = false;
      });
      if (!_response!.hasNextPage()) {
        _refreshController[level]!.loadNoData();
      } else {
        _refreshController[level]!.loadComplete();
      }
      // Wait for scroll controller to get the max extent of the page
      await Future.delayed(const Duration(milliseconds: 50));
      _scrollListener();
    } on InternetConnectionException catch (_) {
      // Handled by NetworkAware widget
    } catch (e) {
      if (mounted) AppToast.warn(L10n.of(context)!.noResult);
    } finally {}
  }

  Future<void> _refresh() async {
    setState(() {
      _reviews[_currentPageRatingLevel]!.clear();
      _isFetching[_currentPageRatingLevel] = false;
      _page.update(
        _currentPageRatingLevel,
        (value) => 1,
        ifAbsent: () => 1,
      );
    });
    await _fetch(_currentPageRatingLevel);
    _refreshController[_currentPageRatingLevel]!.refreshCompleted(resetFooterState: false);
  }

  @override
  void initState() {
    _reviews = {
      for (var level in RatingLevel.values) level: [],
    };
    _page = Map.fromEntries(
      RatingLevel.values.map((level) => MapEntry(level, 1)),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      for (int i = 0; i < 3; i++) {
        await _fetch(_getRatingLevelFromIndex(i));
      }
      if (mounted) context.loaderOverlay.hide();
      setState(() {});
    });
    // Expandable Page View controls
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
    if (_scrollController[_currentPage].hasClients && _scrollController[_currentPage].position.maxScrollExtent > 0) {
      _canScroll[_currentPage] = true;
    } else {
      _canScroll[_currentPage] = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).pop();
          },
        ),
        title: Text(
          widget.isPost ? L10n.of(context)!.postRatings : L10n.of(context)!.doRatings,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: Column(
            children: [
              Container(
                width: MediaQuery.of(context).size.width,
                height: 40,
                alignment: Alignment.center,
                color: Colors.grey.shade100,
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
                    onTap: (value) async {
                      setState(() {
                        _currentPage = value;
                        _scrollListener();
                        _currentPageRatingLevel = _getRatingLevelFromIndex(_currentPage);
                        _pageController.animateToPage(
                          _currentPage,
                          duration: const Duration(milliseconds: 300),
                          curve: Curves.ease,
                        );
                      });
                    },
                    padding: EdgeInsets.zero,
                    controller: _tabController,
                    indicatorColor: AppColor.secondary,
                    tabAlignment: TabAlignment.fill,
                    indicatorSize: TabBarIndicatorSize.tab,
                    labelPadding: EdgeInsets.zero,
                    tabs: [
                      Tab(
                        child: Text(
                          L10n.of(context)!.good,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.mid,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.bad,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              ExpandablePageView(
                pageSnapping: true,
                onPageChanged: (value) {
                  // For page snapping -> avoid animate to 2 tabs away from current page on 1 swipe
                  setState(() {
                    _currentPage = value;
                    _scrollListener();
                    _currentPageRatingLevel = _getRatingLevelFromIndex(_currentPage);
                    _tabController.animateTo(
                      _currentPage,
                      duration: const Duration(
                        milliseconds: 300,
                      ),
                    );
                  });
                },
                scrollBehavior: DisableScrollGlow(),
                controller: _pageController,
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.9 - 40,
                    width: MediaQuery.of(context).size.width,
                    child: ptr.SmartRefresher(
                      enablePullDown: true,
                      enablePullUp: true,
                      onRefresh: _refresh,
                      onLoading: () {
                        _fetch(RatingLevel.good);
                      },
                      footer: customFooter(
                        hide: !_canScroll[0] || _reviews[RatingLevel.good]!.isEmpty,
                      ),
                      controller: _refreshController[RatingLevel.good]!,
                      child: _isFetching[RatingLevel.good]!
                          ? Container()
                          : _reviews[RatingLevel.good]!.isEmpty
                              ? const NoRecord()
                              : ListView.builder(
                                  controller: _scrollController[0],
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  itemCount: _reviews[RatingLevel.good]!.length,
                                  itemBuilder: (context, index) {
                                    return RatingRecord(
                                      review: _reviews[RatingLevel.good]![index],
                                      isPost: widget.isPost,
                                    );
                                  },
                                ),
                    ),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.9 - 40,
                    width: MediaQuery.of(context).size.width,
                    child: ptr.SmartRefresher(
                      enablePullDown: true,
                      enablePullUp: true,
                      onRefresh: _refresh,
                      onLoading: () {
                        _fetch(RatingLevel.mid);
                      },
                      footer: customFooter(
                        hide: !_canScroll[1] || _reviews[RatingLevel.mid]!.isEmpty,
                      ),
                      controller: _refreshController[RatingLevel.mid]!,
                      child: _isFetching[RatingLevel.mid]!
                          ? Container()
                          : _reviews[RatingLevel.mid]!.isEmpty
                              ? const NoRecord()
                              : ListView.builder(
                                  controller: _scrollController[1],
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  itemCount: _reviews[RatingLevel.mid]!.length,
                                  itemBuilder: (context, index) {
                                    return RatingRecord(
                                      review: _reviews[RatingLevel.mid]![index],
                                      isPost: widget.isPost,
                                    );
                                  },
                                ),
                    ),
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height * 0.9 - 40,
                    width: MediaQuery.of(context).size.width,
                    child: ptr.SmartRefresher(
                      enablePullDown: true,
                      enablePullUp: true,
                      onRefresh: _refresh,
                      onLoading: () {
                        _fetch(RatingLevel.bad);
                      },
                      footer: customFooter(
                        hide: !_canScroll[2] || _reviews[RatingLevel.bad]!.isEmpty,
                      ),
                      controller: _refreshController[RatingLevel.bad]!,
                      child: _isFetching[RatingLevel.bad]!
                          ? Container()
                          : _reviews[RatingLevel.bad]!.isEmpty
                              ? const NoRecord()
                              : ListView.builder(
                                  controller: _scrollController[2],
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  itemCount: _reviews[RatingLevel.bad]!.length,
                                  itemBuilder: (context, index) {
                                    return RatingRecord(
                                      review: _reviews[RatingLevel.bad]![index],
                                      isPost: widget.isPost,
                                    );
                                  },
                                ),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
