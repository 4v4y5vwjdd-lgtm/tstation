import 'package:flutter/material.dart';

import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:provider/provider.dart';

import '../../../enums/network_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/deal.dart';
import '../../../utils/network.dart';
import '../../../utils/toast.dart';
import '../../../widgets/network_aware.dart';
import '../widgets/deal_record.dart';
import '../widgets/no_record.dart';

GetIt _getIt = GetIt.instance;

class AllRecordScreen extends StatefulWidget {
  final bool isCreatedDeals;
  const AllRecordScreen({
    super.key,
    required this.isCreatedDeals,
  });

  @override
  State<AllRecordScreen> createState() => _AllRecordScreenState();
}

class _AllRecordScreenState extends State<AllRecordScreen> {
  final List<Order> _order = [];

  bool _hasMore = true;
  int _page = 1; // API pagination
  bool _isLoading = true; // Init & refresh loading
  bool _isFetching = false; // Scroll fetching loading
  final ScrollController _scrollController = ScrollController();

  User user = _getIt.get<User>();

  Future<void> _fetchHistory() async {
    if (_isFetching) return;
    _isFetching = true;

    try {
      PaginatedData<List<Order>>? record = widget.isCreatedDeals && context.mounted
          ? await User.fetchUserDealHistory(
              context,
              page: _page,
              userId: user.id!,
            )
          : context.mounted
              ? await User.fetchUserAcceptDealHistory(
                  context,
                  page: _page,
                  userId: user.id!,
                )
              : null;
      if (record!.data.isNotEmpty) {
        setState(() {
          if (!record.hasNextPage()) {
            _hasMore = false;
          }
          _order.addAll([...record.data]);
          _isFetching = false;
          _page++;
        });
      } else {
        setState(() {
          _hasMore = false;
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
      _hasMore = true;
      _page = 1;
      _order.clear();
    });
    context.loaderOverlay.show();
    await _fetchHistory();
    _isLoading = false;
    if (context.mounted) context.loaderOverlay.hide();
  }

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      await _fetchHistory();
      if (context.mounted) context.loaderOverlay.hide();
      _isLoading = false;
      setState(() {});
    });

    _scrollController.addListener(() async {
      if (_scrollController.position.extentAfter < 300) {
        await _fetchHistory();
      }
    });

    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0.0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () {
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
        title: Text(
          widget.isCreatedDeals ? L10n.of(context)!.postDeal : L10n.of(context)!.doDeal,
          style: const TextStyle(fontSize: 18.0, color: Colors.white),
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
              onlineChild: !_isLoading
                  ? _order.isNotEmpty
                      ? RefreshIndicator(
                          onRefresh: _refresh,
                          child: SizedBox(
                            width: MediaQuery.of(context).size.width,
                            height: MediaQuery.of(context).size.height * 0.9,
                            child: ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              controller: _scrollController,
                              itemCount: _order.length + 1,
                              itemBuilder: (context, index) {
                                if (index < _order.length) {
                                  return Column(
                                    children: [
                                      DealRecord(
                                        order: _order[index],
                                        displayStatus: widget.isCreatedDeals
                                            ? _order[index].statusName
                                            : _order[index].acceptStatusName,
                                        onTap: () async {
                                          Widget page = await pagePresetByStatus(
                                            order: _order[index],
                                            user: user,
                                            isCreatedDeals: widget.isCreatedDeals,
                                            context: context,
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
                                      index != _order.length - 1 || _order.length < 4
                                          ? const Divider(
                                              thickness: 1.1,
                                              height: 0,
                                              indent: 0,
                                            )
                                          : Container(),
                                    ],
                                  );
                                } else {
                                  return _hasMore == true
                                      ? const Padding(
                                          padding: EdgeInsets.all(20.0),
                                          child: Center(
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
