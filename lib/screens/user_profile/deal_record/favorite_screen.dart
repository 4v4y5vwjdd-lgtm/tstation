import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart' as ptr;

import '../../../enums/network_status.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/deal.dart';
import '../../../utils/network.dart';
import '../../../utils/package.dart';
import '../../../utils/toast.dart';
import '../../../widgets/navigation.dart';
import '../../../widgets/network_aware.dart';
import '../widgets/deal_record.dart';
import '../widgets/no_record.dart';

class FavoriteScreen extends StatefulWidget {
  const FavoriteScreen({super.key});

  @override
  State<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends State<FavoriteScreen> {
  final List<Order> _orders = [];
  List<dynamic> _ids = [];
  PaginatedData<List<Order>>? _response;
  final ptr.RefreshController _refreshController = ptr.RefreshController(initialRefresh: false);
  bool _isFetching = false;
  int _page = 1;
  final User user = GetIt.instance.get<User>();

  Future<void> _fetch(bool refresh) async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<Order>>? response;
    if (refresh) {
      await User.fetchFavorites(context).then((favorites) async {
        _ids = favorites.map((e) => e['id']).toList();
      });
    }
    try {
      if (context.mounted) {
        response = await Order.getDealById(
          context,
          ids: _ids,
          page: _page,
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
    } on InternetConnectionException catch (_) {
      // Handled by NetworkAware widget
    } catch (e) {
      if (context.mounted) AppToast.warn(L10n.of(context)!.noResult);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _orders.clear();
      _isFetching = false;
      _page = 1;
    });

    _fetch(true);
    _refreshController.refreshCompleted(resetFooterState: true);
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      await _fetch(true);
      if (context.mounted) context.loaderOverlay.hide();
    });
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
            Navigator.of(context).pushAndRemoveUntil(
              MaterialPageRoute(
                builder: (context) => DealAppLayout(index: 4),
              ),
              (route) => false,
            );
          },
        ),
        title: const Text(
          '收藏',
          style: TextStyle(fontSize: 18.0, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: ScrollConfiguration(
        behavior: DisableScrollGlow(),
        child: SingleChildScrollView(
          child: StreamProvider<NetworkStatus>(
            create: (context) => NetworkStatusService().networkStatusController.stream,
            initialData: NetworkStatus.online,
            child: NetworkAware(
              onlineChild: SizedBox(
                width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height * 0.9,
                child: ptr.SmartRefresher(
                  enablePullDown: true,
                  enablePullUp: true,
                  onRefresh: _refresh,
                  onLoading: () {
                    _fetch(false);
                  },
                  controller: _refreshController,
                  footer: customFooter(
                    hide: _orders.isNotEmpty && _orders.length < 4,
                  ),
                  child: ListView.builder(
                    itemCount: _orders.length,
                    itemBuilder: (context, index) {
                      Order order = _orders[index];
                      return Column(
                        children: [
                          DealRecord(
                            order: order,
                            showBorder: true,
                            onTap: () async {
                              Widget page = await pagePresetByStatus(
                                context: context,
                                order: order,
                                user: user,
                                isCreatedDeals: order.ownerId == user.id,
                              );
                              if (context.mounted) {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => page,
                                  ),
                                );
                              }
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ),
              offlineChild: RefreshIndicator(
                onRefresh: _refresh,
                child: const NoRecord(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
