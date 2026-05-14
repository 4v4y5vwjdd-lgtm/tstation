import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../config/definition.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../utils/action_guard_mixin.dart';
import '../../../utils/deal.dart';
import '../../../utils/dialog.dart';
import '../../../utils/location.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../../search/enums/sorting_option.dart';
import 'component/deal_grid.dart';

class DealGridView extends StatefulWidget {
  final SortingOption option;
  const DealGridView({
    super.key,
    this.option = SortingOption.time,
  });

  @override
  State<DealGridView> createState() => _DealGridViewState();
}

class _DealGridViewState extends State<DealGridView> with AutomaticKeepAliveClientMixin, ActionGuardMixin {
  @override
  bool get wantKeepAlive => true;

  final RefreshController _refreshController = RefreshController(initialRefresh: false);
  bool _isFetching = false;
  final User _user = GetIt.instance.get<User>();

  int _page = 1;
  final List<Order> _orders = [];
  PaginatedData<List<Order>>? _response;
  final ScrollController _scrollController = ScrollController();

  Future<void> _onRefresh() async {
    setState(() {
      _isFetching = false;
      _page = 1;
    });
    Global.globalDealSeed = DateTime.now().millisecondsSinceEpoch;
    final ok = await _fetchNewData();
    if (!mounted) return;
    if (ok) {
      _refreshController.refreshCompleted(resetFooterState: true);
    } else {
      _refreshController.refreshFailed();
    }
  }

  Future<bool> _fetchNewData() async {
    if (_isFetching) return false;
    _isFetching = true;
    try {
      final query = await _buildSearchQuery(1);
      if (!mounted) return false;
      if (query == null) {
        setState(() => _isFetching = false);
        return false;
      }
      final response = await Order.allPublished(1);
      if (!mounted) {
        _isFetching = false;
        return false;
      }
      setState(() {
        _orders.clear();
        if (response != null) {
          _orders.addAll(response.data);
        }
        _page = 2;
        _isFetching = false;
      });
      _response = response;
      await Future.delayed(const Duration(milliseconds: 50));
      return true;
    } on InternetConnectionException catch (_) {
      if (mounted) {
        setState(() => _isFetching = false);
      }
      return false;
    } catch (e, s) {
      GetIt.instance.get<Logger>().e(e.toString());
      GetIt.instance.get<Logger>().e(s.toString());
      if (mounted) {
        setState(() => _isFetching = false);
      }
      return false;
    } finally {
      if (mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  /// 上拉加载下一页：与 MysteryDealPageView._onLoading 对应
  Future<void> _onLoading() async {
    if (_isFetching) return;
    _isFetching = true;
    try {
      final query = await _buildSearchQuery(_page);
      if (!mounted) return;
      if (query == null) {
        setState(() => _isFetching = false);
        _refreshController.loadFailed();
        return;
      }
      final response = await Order.allPublished(_page);
      _response = response;
      if (!mounted) {
        _isFetching = false;
        return;
      }
      if (response != null) {
        setState(() {
          _orders.addAll(response.data);
          _page++;
          _isFetching = false;
        });
      } else {
        setState(() => _isFetching = false);
      }
      if (response == null || !response.hasNextPage()) {
        _refreshController.loadNoData();
      } else {
        _refreshController.loadComplete();
      }
      await Future.delayed(const Duration(milliseconds: 50));
    } on InternetConnectionException catch (_) {
      if (mounted) {
        _refreshController.loadFailed();
        setState(() => _isFetching = false);
      }
    } catch (e, s) {
      GetIt.instance.get<Logger>().e(e.toString());
      GetIt.instance.get<Logger>().e(s.toString());
      if (mounted) {
        _refreshController.loadFailed();
        setState(() => _isFetching = false);
      }
    } finally {
      if (mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  Future<Map<String, String>?> _buildSearchQuery(int page) async {
    final Map<String, String> query = {
      'page': page.toString(),
      'country_code': AppLocalization.currentCountryCode!,
      'filter_post': '0',
      'show_any': '1',
    };
    if (AppLocalization.locationMap != null) {
      final Map<String, String> query_ = {
        'province_code': AppLocalization.locationMap!['province_code'].toString(),
      };
      if (AppLocalization.locationMap?['city_code'] != null) {
        query_['city_code'] = AppLocalization.locationMap!['city_code'].toString();
      }
      if (AppLocalization.locationMap?['area_code'] != null) {
        query_['area_code'] = AppLocalization.locationMap!['area_code'].toString();
      }
      if (AppLocalization.locationMap?['street_code'] != null) {
        query_['street_code'] = AppLocalization.locationMap!['street_code'].toString();
      }
      query['address'] = jsonEncode(query_);
    }
    if (_user.isLoggedIn) {
      query['user_id'] = _user.id.toString();
    }
    if (widget.option == SortingOption.distance) {
      query['sort_distance'] = 'ASC';
      try {
        final Position? currentPosition = await getCurrentPosition();
        if (currentPosition == null) {
          if (mounted) {
            context.loaderOverlay.hide();
          }
          return null;
        }
        query['pos_lat'] = currentPosition.latitude.toString();
        query['pos_lng'] = currentPosition.longitude.toString();
      } catch (e) {
        if (mounted) {
          context.loaderOverlay.hide();
          AppToast.info(e.toString());
        }
        return null;
      }
    } else if (widget.option == SortingOption.time) {
      query['sort_time'] = 'DESC';
    }
    return query;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      context.loaderOverlay.show();
      await _onRefresh();
    });
  }

  @override
  void dispose() {
    _refreshController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return SmartRefresher(
      controller: _refreshController,
      enablePullDown: true,
      enablePullUp: true,
      onRefresh: _onRefresh,
      onLoading: _onLoading,
      footer: customFooter(),
      // MasonryGridView 不是 pull_to_refresh 识别的 ScrollView 子类，会导致 Header/Footer 不联动；
      // 使用 CustomScrollView + SliverMasonryGrid 才能正常显示下拉/上拉指示器。
      child: CustomScrollView(
        controller: _scrollController,
        primary: false,
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: kHomeMasonryHorizontalPadding,
              vertical: 10,
            ),
            sliver: SliverMasonryGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: 0,
              crossAxisSpacing: 0,
              childCount: _orders.length,
              itemBuilder: (context, index) {
                Order order = _orders[index];
                bool isOwner = order.owner?.id == _user.id;
                bool apply = applied(
                  order.applicantsId,
                  _user.id,
                );
                bool cancelledDeal = cannotApply(
                  order.cancelRecord,
                  order.cancelApplicantsId,
                  _user.id,
                );

                return DealGrid(
                  order: order,
                  onTap: isOwner
                      ? () async {
                    await pagePresetByStatus(
                      context: context,
                      order: order,
                      user: _user,
                    ).then((page) {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (context) => page,
                        ),
                      );
                    });
                  }
                      : () async {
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
                                guardApply(context, () async {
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
              },
            ),
          ),
        ],
      ),
    );
  }
}
