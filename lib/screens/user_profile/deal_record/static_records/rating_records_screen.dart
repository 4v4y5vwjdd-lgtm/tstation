import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import '../../../../config/definition.dart';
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

  late final Map<String, ptr.RefreshController> _refreshController = Map.fromEntries(
    ratingLevels.map((status) => MapEntry(status, ptr.RefreshController(initialRefresh: false))),
  );

  bool _isFetching = false; // Scroll fetching loading
  late int _currentPage = widget.tabIndex;

  final List<String> ratingLevels = ['good', 'mid', 'bad'];
  Map<String, List<dynamic>> _reviews = {};
  Map<String, int> _page = {};
  String _getRatingLevelFromIndex(int index) {
    return ratingLevels[index.clamp(0, ratingLevels.length - 1)];
  }

  final List<bool> _canScroll = List.filled(3, false);
  final List<ScrollController> _scrollController = List.generate(3, (_) => ScrollController());

  late String _currentPageRatingLevel = _getRatingLevelFromIndex(_currentPage);
  PaginatedData<List<Review>>? _response;
  Future<void> _fetch(String ratingLevel) async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<Review>>? response;
    try {
      if (context.mounted) {
        response = await Review.fetchPartnerReviews(
          context,
          userId: widget.userId,
          isPost: widget.isPost,
          query: {
            'rating': ratingLevel,
            'page': _page[ratingLevel].toString(),
          },
        );
      }

      _response = response;
      if (_response != null) _reviews[ratingLevel]!.addAll(_response!.data);
      setState(() {
        _page.update(
          ratingLevel,
          (value) => ++value,
          ifAbsent: () => 1,
        );
        _isFetching = false;
      });
      if (!_response!.hasNextPage()) {
        _refreshController[ratingLevel]!.loadNoData();
      } else {
        _refreshController[ratingLevel]!.loadComplete();
      }
    } on InternetConnectionException catch (_) {
      // Handled by NetworkAware widget
    } catch (e) {
      if (context.mounted) AppToast.warn(L10n.of(context)!.noResult);
    }
  }

  Future<void> _refresh() async {
    context.loaderOverlay.show();
    setState(() {
      _reviews[_currentPageRatingLevel]!.clear();
      _isFetching = false;
      _page.update(
        _currentPageRatingLevel,
        (value) => 1,
        ifAbsent: () => 1,
      );
    });
    _fetch(_currentPageRatingLevel);
    _refreshController[_currentPageRatingLevel]!.refreshCompleted(resetFooterState: false);
    context.loaderOverlay.hide();
  }

  @override
  void initState() {
    _reviews = {
      for (var level in ratingLevels) level: [],
    };
    _page = Map.fromEntries(
      ratingLevels.map((status) => MapEntry(status, 1)),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      for (int i = 0; i < 3; i++) {
        await _fetch(_getRatingLevelFromIndex(i));
      }
      _scrollListener();
      if (context.mounted) context.loaderOverlay.hide();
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
                    textTheme: Global.customTextTheme?.merge(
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
                            fontSize: 12,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.mid,
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColor.paragraph,
                          ),
                        ),
                      ),
                      Tab(
                        child: Text(
                          L10n.of(context)!.bad,
                          style: TextStyle(
                            fontSize: 12,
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
                        _fetch('good');
                      },
                      footer: customFooter(
                        hide: !_canScroll[0] || _reviews['good']!.isEmpty,
                      ),
                      controller: _refreshController['good']!,
                      child: _reviews['good']!.isEmpty
                          ? const NoRecord()
                          : ListView.builder(
                              controller: _scrollController[0],
                              physics: const AlwaysScrollableScrollPhysics(),
                              itemCount: _reviews['good']!.length,
                              itemBuilder: (context, index) {
                                return RatingRecord(
                                  review: _reviews['good']![index],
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
                        _fetch('mid');
                      },
                      footer: customFooter(
                        hide: !_canScroll[1] || _reviews['mid']!.isEmpty,
                      ),
                      controller: _refreshController['mid']!,
                      child: _reviews['mid']!.isEmpty
                          ? const NoRecord()
                          : ListView.builder(
                              controller: _scrollController[1],
                              physics: const AlwaysScrollableScrollPhysics(),
                              itemCount: _reviews['mid']!.length,
                              itemBuilder: (context, index) {
                                return RatingRecord(
                                  review: _reviews['mid']![index],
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
                        _fetch('bad');
                      },
                      footer: customFooter(
                        hide: !_canScroll[2] || _reviews['bad']!.isEmpty,
                      ),
                      controller: _refreshController['bad']!,
                      child: _reviews['bad']!.isEmpty
                          ? const NoRecord()
                          : ListView.builder(
                              controller: _scrollController[2],
                              physics: const AlwaysScrollableScrollPhysics(),
                              itemCount: _reviews['bad']!.length,
                              itemBuilder: (context, index) {
                                return RatingRecord(
                                  review: _reviews['bad']![index],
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
