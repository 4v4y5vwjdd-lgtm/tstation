import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'package:loader_overlay/loader_overlay.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../enums/order_type.dart';
import '../../exceptions/no_internet_exception.dart';
import '../../l10n/l10n.dart';
import '../../models/app_notification.dart';
import '../../models/chat_conversation.dart';
import '../../models/deal_notification.dart';
import '../../models/message_notification.dart';
import '../../models/mystery_deal.dart';
import '../../models/mystery_order.dart';
import '../../models/order.dart';
import '../../models/paginated_data.dart';
import '../../models/partner.dart';
import '../../models/user.dart';
import '../../styles/color.dart';
import '../../styles/scroll_behavior.dart';
import '../../utils/common.dart';
import '../../utils/misc.dart';
import '../../utils/package.dart';
import '../../utils/toast.dart';

import '../../widgets/layout_box.dart';
import '../../widgets/screen/order_chat_screen.dart';
import '../order/apis/mystery_order_api.dart';
import 'widget/message_notification_tab.dart';
import 'widget/notification_tile.dart';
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

  @override
  void initState() {
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        _handleTabChanged(_tabController.index);
      }
    });
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      _handleTabChanged(0);
    });

    super.initState();
  }



  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TabBar(
            tabAlignment: TabAlignment.fill,
            indicatorSize: TabBarIndicatorSize.tab,
            labelPadding: EdgeInsets.zero,
            controller: _tabController,
            indicatorColor: AppColor.secondary,
            labelColor: AppColor.secondary,
            unselectedLabelColor: AppColor.paragraph,
            tabs:  [
          Tab(
            child: Text(
              L10n.of(context)!.orderNotification,
              style: TextStyle(
                fontSize: 14,
              ),
              softWrap: false,
              overflow: TextOverflow.fade,
            ),
          ),
          Tab(
            child: Text(
              L10n.of(context)!.chatMessage,
              style: TextStyle(
                fontSize: 14,
              ),
              softWrap: false,
              overflow: TextOverflow.fade,
            ),
          ),
              Tab(
                child: Text(
                  L10n.of(context)!.systemNotification,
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
                  OrderNotificationTab(key: orderKey, onRead: widget.onRead,),
                  MessageNotificationTab(key: chatKey,onRead: widget.onRead,),
                  SystemNotificationTab(key: systemKey,onRead: widget.onRead,)
        ]))
      ],
    );
  }
}
