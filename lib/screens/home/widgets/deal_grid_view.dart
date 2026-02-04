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
import '../../../utils/deal.dart';
import '../../../utils/dialog.dart';
import '../../../utils/location.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/screen/view_order_screen.dart';
import '../../authentication/authentication_screen.dart';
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

class _DealGridViewState extends State<DealGridView> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  final RefreshController _refreshController = RefreshController(initialRefresh: false);
  bool _isFetching = false; // to avoid duplicate attemps at fetching from api
  final User _user = GetIt.instance.get<User>();

  int _page = 1;
  final List<Order> _orders = [];
  PaginatedData<List<Order>>? _response;
  final ScrollController _scrollController = ScrollController();
  bool canScroll = true;

  Future<void> _refresh() async {
    setState(() {
      _orders.clear();
      _isFetching = false;
      _page = 1;
    });
    await _search();
    _refreshController.refreshCompleted(resetFooterState: true);
  }

  Future<void> _search() async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<Order>>? response;
    try {
      Map<String, String> query = {
        'page': _page.toString(),
        'country_code': AppLocalization.currentCountryCode!,
        'filter_post': '0',
        'show_any': '1',
      };
      if (AppLocalization.locationMap != null) {
        Map<String, String> query_ = {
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
        Position? currentPosition = await getCurrentPosition().onError(
          (error, stackTrace) {
            context.loaderOverlay.hide();
            AppToast.info(error.toString());
            return;
          },
        );
        query['pos_lat'] = currentPosition!.latitude.toString();
        query['pos_lng'] = currentPosition.longitude.toString();
      } else if (widget.option == SortingOption.time) {
        query['sort_time'] = 'DESC';
      }
      response = await Order.search(query: query);
      _response = response;
      if(!mounted) return;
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
    } catch (e, s) {
      GetIt.instance.get<Logger>().e(e.toString());
      GetIt.instance.get<Logger>().e(s.toString());
    } finally {
      if (mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      await _search();
    });

    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollListener() {
    if (_scrollController.hasClients && _scrollController.position.maxScrollExtent > 0) {
      canScroll = true;
    } else {
      canScroll = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return SmartRefresher(
      controller: _refreshController,
      enablePullDown: true,
      enablePullUp: true,
      onRefresh: _refresh,
      onLoading: _search,
      footer: customFooter(
        hide: !canScroll,
      ),
      child: _isFetching
          ? Container()
          : MasonryGridView.builder(
              controller: _scrollController,
              gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
              ),
              itemCount: _orders.length,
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
                                            await _user.updateUserStatus();
                                            if (!context.mounted) return;
                                            if (!_user.isLoggedIn) {
                                              Navigator.of(context).push(
                                                MaterialPageRoute(
                                                  builder: (context) => const AuthenticationScreen(),
                                                ),
                                              );
                                              return;
                                            }
                                            if (!_user.active) {
                                              genericDialog(
                                                context: context,
                                                title: L10n.of(context)!.cannotApply2,
                                                msg: L10n.of(context)!.inactiveUser,
                                              );
                                              return;
                                            }
                                            if (!_user.canApply) {
                                              genericDialog(
                                                  context: context,
                                                  title: L10n.of(context)!.cantApplyTitle,
                                                  msg: L10n.of(context)!.cantApplyTip);
                                              return;
                                            }

                                            applyConfirmationDialog(
                                              context: context,
                                              order: order,
                                            );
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
    );
  }
}
