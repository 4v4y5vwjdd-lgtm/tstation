import 'package:expandable_page_view/expandable_page_view.dart';
import 'package:flutter/material.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../../../l10n/l10n.dart';
import '../../../../models/paginated_data.dart';
import '../../../../models/review.dart';
import '../../../../styles/color.dart';
import '../../../../styles/scroll_behavior.dart';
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

  bool _isLoading = true; // Init & refresh loading
  bool _isFetching = false; // Scroll fetching loading
  List<ScrollController> _scrollController = [];
  late int _currentPage = widget.tabIndex;

  final List<String> ratingLevels = ['good', 'mid', 'bad'];
  Map<String, List<dynamic>> _reviews = {};
  Map<String, bool> _hasMore = {};
  Map<String, int> _page = {};
  String _getRatingLevelFromIndex(int index) {
    return ratingLevels[index.clamp(0, ratingLevels.length - 1)];
  }

  late String currentPageRatingLevel = _getRatingLevelFromIndex(_currentPage);

  Future<void> _fetchReviews(String ratingLevel) async {
    if (_isFetching) return;
    _isFetching = true;
    try {
      PaginatedData<List<Review>>? record = await Review.fetchPartnerReviews(
        context,
        userId: widget.userId,
        isPost: widget.isPost,
        query: {
          'rating': ratingLevel,
          'page': _page[ratingLevel].toString(),
        },
      );
      if (record?.data.isNotEmpty ?? false) {
        setState(() {
          if (!record!.hasNextPage()) {
            _hasMore[ratingLevel] = false;
          }
          _reviews[ratingLevel]!.addAll([...record.data]);
          _isFetching = false;
          _page.update(
            ratingLevel,
            (value) => ++value,
            ifAbsent: () => 1,
          );
        });
      } else {
        setState(() {
          _isFetching = false;
          _hasMore[ratingLevel] = false;
        });
      }
    } catch (e) {
      if (context.mounted) AppToast.warn(L10n.of(context)!.failedToRetrieve);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _isLoading = true;
      _isFetching = false;
      _hasMore[currentPageRatingLevel] = true;
      _page.update(
        currentPageRatingLevel,
        (value) => 1,
        ifAbsent: () => 1,
      );
      _reviews[currentPageRatingLevel] = [];
    });
    context.loaderOverlay.show();
    await _fetchReviews(currentPageRatingLevel);
    _isLoading = false;
    if (context.mounted) context.loaderOverlay.hide();
  }

  @override
  void initState() {
    _reviews = {
      for (var level in ratingLevels) level: [],
    };
    _hasMore = Map.fromEntries(
      ratingLevels.map((status) => MapEntry(status, true)),
    );
    _page = Map.fromEntries(
      ratingLevels.map((status) => MapEntry(status, 1)),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      for (int i = 0; i < 3; i++) {
        await _fetchReviews(_getRatingLevelFromIndex(i));
      }
      if (context.mounted) context.loaderOverlay.hide();
      _isLoading = false;
      setState(() {});
    });

    _scrollController = List.generate(5, (index) => ScrollController());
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

    for (var controller in _scrollController) {
      // Controller for fetching on scroll
      controller.addListener(() async {
        if (controller.position.maxScrollExtent == controller.offset) {
          await _fetchReviews(currentPageRatingLevel);
        }
      });
    }
    super.initState();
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
                child: TabBar(
                  onTap: (value) async {
                    setState(() {
                      _currentPage = value;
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
              ExpandablePageView(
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
                controller: _pageController,
                children: [
                  !_isLoading
                      ? _reviews['good']!.isNotEmpty
                          ? RefreshIndicator(
                              onRefresh: _refresh,
                              child: SizedBox(
                                height: MediaQuery.of(context).size.height * 0.9 - 40,
                                width: MediaQuery.of(context).size.width,
                                child: ListView.builder(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  controller: _scrollController[0],
                                  itemCount: _reviews['good']!.length + 1,
                                  itemBuilder: (context, index) {
                                    if (index < _reviews['good']!.length) {
                                      return Column(
                                        children: [
                                          RatingRecord(
                                            review: _reviews['good']![index],
                                            isPost: widget.isPost,
                                          ),
                                          const Divider(
                                            thickness: 1.1,
                                            height: 0,
                                            indent: 0,
                                          )
                                        ],
                                      );
                                    } else {
                                      return _hasMore['good'] == true
                                          ? SizedBox(
                                              height: MediaQuery.of(context).size.height * 0.2,
                                              child: const Center(
                                                child: CircularProgressIndicator(),
                                              ),
                                            )
                                          : Container();
                                    }
                                  },
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _refresh,
                              child: const NoRecord(),
                            )
                      : Container(),
                  !_isLoading
                      ? _reviews['mid']!.isNotEmpty
                          ? RefreshIndicator(
                              onRefresh: _refresh,
                              child: SizedBox(
                                height: MediaQuery.of(context).size.height * 0.9 - 40,
                                width: MediaQuery.of(context).size.width,
                                child: ListView.builder(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  controller: _scrollController[0],
                                  itemCount: _reviews['mid']!.length + 1,
                                  itemBuilder: (context, index) {
                                    if (index < _reviews['mid']!.length) {
                                      return Column(
                                        children: [
                                          RatingRecord(
                                            review: _reviews['mid']![index],
                                            isPost: widget.isPost,
                                          ),
                                          const Divider(
                                            thickness: 1.1,
                                            height: 0,
                                            indent: 0,
                                          )
                                        ],
                                      );
                                    } else {
                                      return _hasMore['mid'] == true
                                          ? SizedBox(
                                              height: MediaQuery.of(context).size.height * 0.2,
                                              child: const Center(
                                                child: CircularProgressIndicator(),
                                              ),
                                            )
                                          : Container();
                                    }
                                  },
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _refresh,
                              child: const NoRecord(),
                            )
                      : Container(),
                  !_isLoading
                      ? _reviews['bad']!.isNotEmpty
                          ? RefreshIndicator(
                              onRefresh: _refresh,
                              child: SizedBox(
                                height: MediaQuery.of(context).size.height * 0.9 - 40,
                                width: MediaQuery.of(context).size.width,
                                child: ListView.builder(
                                  physics: const AlwaysScrollableScrollPhysics(),
                                  controller: _scrollController[0],
                                  itemCount: _reviews['bad']!.length + 1,
                                  itemBuilder: (context, index) {
                                    if (index < _reviews['bad']!.length) {
                                      return Column(
                                        children: [
                                          RatingRecord(
                                            review: _reviews['bad']![index],
                                            isPost: widget.isPost,
                                          ),
                                          const Divider(
                                            thickness: 1.1,
                                            height: 0,
                                            indent: 0,
                                          )
                                        ],
                                      );
                                    } else {
                                      return _hasMore['bad'] == true
                                          ? SizedBox(
                                              height: MediaQuery.of(context).size.height * 0.2,
                                              child: const Center(
                                                child: CircularProgressIndicator(),
                                              ),
                                            )
                                          : Container();
                                    }
                                  },
                                ),
                              ),
                            )
                          : RefreshIndicator(
                              onRefresh: _refresh,
                              child: const NoRecord(),
                            )
                      : Container(),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
