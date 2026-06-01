import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../main.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import 'widget/message_notification_tab.dart';
import 'widget/order_notification_tab.dart';
import 'widget/system_notification_tab.dart';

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

  final orderKey = GlobalKey<OrderNotificationTabState>();
  final chatKey = GlobalKey<MessageNotificationTabState>();
  final systemKey = GlobalKey<SystemNotificationTabState>();
  void _handleTabChanged(int index) {
    switch (index) {
      case 0:
        orderKey.currentState?.initIfNeeded();
        break;
      case 1:
        chatKey.currentState?.initIfNeeded();
        break;
      case 2:
        systemKey.currentState?.initIfNeeded();
        break;
    }
  }
  void _dispatchRefresh() {
    // 无论当前处于哪个 index，只要收到计数器变化，就尝试触发所有已经挂载的 Tab 自动刷新
    orderKey.currentState?.initIfNeeded();
    chatKey.currentState?.initIfNeeded();
    systemKey.currentState?.initIfNeeded();
  }


  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _handleTabChanged(_tabController.index);
      }
    });
    Global.unreadCountsNotifier.addListener(_dispatchRefresh);
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _handleTabChanged(0);
    });
  }



  @override
  Widget build(BuildContext context) {
    final user = GetIt.instance.get<User>();
    return user.isLoggedIn ? SafeArea(child: Column(
      children: [
        ValueListenableBuilder(valueListenable: Global.unreadCountsNotifier, builder: (context, counts, child){
          return TabBar(
              tabAlignment: TabAlignment.fill,
              indicatorSize: TabBarIndicatorSize.tab,
              labelPadding: EdgeInsets.zero,
              controller: _tabController,
              indicatorColor: AppColor.secondary,
              labelColor: AppColor.secondary,
              unselectedLabelColor: AppColor.paragraph,
              tabs:  [
                Tab(
                    child: _buildTabText(L10n.of(context)!.orderNotification, counts.order)
                ),
                Tab(child: _buildTabText(L10n.of(context)!.chatMessage, counts.chat)),
                Tab(child: _buildTabText(L10n.of(context)!.systemNotification, counts.system)),
              ]);
        }),
        Expanded(

            child: TabBarView(
                controller: _tabController,
                children: [
                  OrderNotificationTab(key: orderKey, onRead: widget.onRead,),
                  MessageNotificationTab(key: chatKey,onRead: widget.onRead,),
                  SystemNotificationTab(key: systemKey,onRead: widget.onRead,)
                ]))
      ],
    )) : const SizedBox();
  }
  Widget _buildTabText(String label, int count) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: label, style: const TextStyle(fontSize: 14)),
          if (count > 0)
            TextSpan(
              text: ' ($count)',
              style: const TextStyle(fontSize: 12),
            ),
        ],
      ),
    );
  }
}
