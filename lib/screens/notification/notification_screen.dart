import 'dart:async';

import 'package:flutter/material.dart';

import 'package:loader_overlay/loader_overlay.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../exceptions/no_internet_exception.dart';
import '../../l10n/l10n.dart';
import '../../models/deal_notification.dart';
import '../../models/message_notification.dart';
import '../../models/mystery_order.dart';
import '../../models/paginated_data.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/package.dart';
import '../../utils/toast.dart';

import '../order/apis/mystery_order_api.dart';
import 'widget/notification_tile.dart';

class NotificationScreen extends StatefulWidget {
  final Function(int?)? onRead;
  const NotificationScreen({
    super.key,
    this.onRead,
  });

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen> with SingleTickerProviderStateMixin {

  late TabController _tabController;

  final RefreshController _refreshController = RefreshController(initialRefresh: false);
  bool _isFetching = false; // to avoid duplicate attemps at fetching from api

  int _page = 1;
  final List<DealNotification> _notifs = [];
  PaginatedData<List<DealNotification>>? _response;
  final ScrollController _scrollController = ScrollController();
  bool canScroll = true;


  /// 信息消息
  final RefreshController _messageRefreshController =
  RefreshController(initialRefresh: false);
  bool _isFetchingMessages = false;
  int _messagePage = 1;
  PaginatedData<List<MessageNotification>>? _messageResponse;
  final List<MessageNotification> _messageNotifs = [];
  final ScrollController _messageScrollController = ScrollController();
  bool _messageCanScroll = true;
// -------------------------
  // 信息消息逻辑
  // -------------------------
  Future<void> _refreshMessages() async {
    setState(() {
      _messageNotifs.clear();
      _isFetchingMessages = false;
      _messagePage = 1;
    });
    await _fetchMessages();
    _messageRefreshController.refreshCompleted(resetFooterState: true);
  }
  Future<void> _fetchMessages() async {
    if (_isFetchingMessages) return;
    _isFetchingMessages = true;
    try {

      final response = await MessageNotification.fetchOrders(page: _messagePage);
      _messageResponse = response;
      if(_messageResponse != null) {
        _messageNotifs.addAll(_messageResponse!.data);
      }

      setState(() {
        _messagePage++;
        _isFetchingMessages = false;
      });

      if (response != null && !response.hasNextPage()) {
        _messageRefreshController.loadNoData();
      } else {
        _messageRefreshController.loadComplete();
      }

      await Future.delayed(const Duration(milliseconds: 50));
      _scrollListenerMessages();
    } on InternetConnectionException catch (_) {
      _isFetchingMessages = false;
    }
  }
  void _scrollListenerMessages() {
    if (_messageScrollController.hasClients &&
        _messageScrollController.position.maxScrollExtent > 0) {
      _messageCanScroll = true;
    } else {
      _messageCanScroll = false;
    }
  }
  Future<void> _refresh() async {
    setState(() {
      _notifs.clear();
      _isFetching = false;
      _page = 1;
    });
    await _search();
    _refreshController.refreshCompleted(resetFooterState: true);
  }

  Future<void> _search() async {
    if (_isFetching) return;
    _isFetching = true;
    PaginatedData<List<DealNotification>>? response;
    try {
      response = await DealNotification.fetch(page: _page);
      _response = response;
      if (_response != null) _notifs.addAll(_response!.data);
      // Refresh notification count by calling setState in DealAppLayout's state
      widget.onRead?.call(null);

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
      if (!mounted) return;
      // AppToast.warn(L10n.of(context)!.noResult);
    } finally {
      if (mounted) {
        context.loaderOverlay.hide();
      }
    }
  }

  @override
  void initState() {
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      await _search();
    });

    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _refreshController.dispose();
    _messageRefreshController.dispose();
    _messageScrollController.dispose();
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
    return Column(
      children: [
        TabBar(
          controller: _tabController,
            tabs: const [
          Tab(
            child: Text(
              '订单通知',
              style: TextStyle(
                fontSize: 14,
              ),
              softWrap: false,
              overflow: TextOverflow.fade,
            ),
          ),
          Tab(
            child: Text(
              '信息通知',
              style: TextStyle(
                fontSize: 14,
              ),
              softWrap: false,
              overflow: TextOverflow.fade,
            ),
          ),
        ]),
        Expanded(

            child: TabBarView(
                controller: _tabController,
                children: [
          ScrollConfiguration(
            behavior: DisableScrollGlow(),
            child: SingleChildScrollView(
              child: SizedBox(
                height: MediaQuery.of(context).size.height * 0.9 - 60,
                child: SmartRefresher(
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
                      : ListView.builder(
                    padding: const EdgeInsets.only(top: 5),
                    controller: _scrollController,
                    itemCount: _notifs.length,
                    itemBuilder: (context, index) {
                      return NotificationTile(
                        notification: _notifs[index],
                        onRead: (count) {
                          /// To pass the updated number of notifications to bottom nav and app bar
                          widget.onRead?.call(count);
                        },
                      );
                    },
                  ),
                ),
              ),
            ),
          ),

          // 信息通知
                  ScrollConfiguration(
                    behavior: DisableScrollGlow(),
                    child: SmartRefresher(
                      controller: _messageRefreshController,
                      enablePullDown: true,
                      enablePullUp: true,
                      onRefresh: _refreshMessages,
                      onLoading: _fetchMessages,
                      footer: customFooter(hide: !_messageCanScroll),
                      child: ListView.builder(
                        padding: const EdgeInsets.only(top: 5),
                        controller: _messageScrollController,
                        itemCount: _messageNotifs.length,
                        itemBuilder: (context, index) {
                          return Text(
                            _messageNotifs[index].title,
                          );
                        },
                      ),
                    ),
                  ),
        ]))
      ],
    );
  }
}
