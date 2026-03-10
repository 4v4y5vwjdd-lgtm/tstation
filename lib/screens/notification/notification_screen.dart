import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import 'package:loader_overlay/loader_overlay.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../enums/order_type.dart';
import '../../exceptions/no_internet_exception.dart';
import '../../l10n/l10n.dart';
import '../../models/chat_conversation.dart';
import '../../models/deal_notification.dart';
import '../../models/message_notification.dart';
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
  PaginatedData<List<ChatConversation>>? _messageResponse;
  final List<ChatConversation> _messageNotifs = [];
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

      final response = await ChatConversation.fetchChats(page: _messagePage);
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
      await Future.wait([
      _search(),
      _fetchMessages()
      ]);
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
                         bool isMystery = (_messageNotifs[index].type == OrderType.mystery.name);
                         if(isMystery){
                           /*final order = _messageNotifs[index].order as MysteryOrder;
                           final bool hasImage = order.imageUrls.isNotEmpty;*/
                           final conversation = _messageNotifs[index];
                           final User user = GetIt.instance.get<User>();
                           final read = user.id == conversation.ownerId ? _messageNotifs[index].owner_unread : _messageNotifs[index].applicant_unread;
                           return Container(
                             margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                             child: GestureDetector(
                               onTap: () async {
                                 /*final partner = (user.id == order.owner?.id) ? order.applicant : order.owner;
                                 if(user.id == order.owner?.id){
                                   _messageNotifs[index] = _messageNotifs[index].copyWith(doerRead: true);
                                   setState(() {});
                                 }*/
                                 // _messageNotifs[index] = _messageNotifs[index]
                                 // TODO 聊天界面
                                 context.loaderOverlay.show();
                                 final conver = await ChatConversation
                                     .getChatConversation(
                                     ownerId: conversation.ownerId,
                                     applicantId: conversation.applicantId,
                                     dealId: conversation.dealId,
                                     type: OrderType.mystery.name);
                                 final partnerId = user.id ==
                                     conversation.ownerId ? conversation
                                     .applicantId : conversation.ownerId;
                                 final partner = await Partner.fetchPartnerById(
                                     partnerId);
                                 if (context.mounted) {
                                   context.loaderOverlay.hide();
                                   Navigator.of(context).push(MaterialPageRoute(
                                       builder: (_) =>
                                           OrderChatScreen(
                                             conversationUuid: conver?.uuid,
                                             type: OrderType.mystery,
                                             dealId: conversation.dealId,
                                             partner: partner!,
                                             isOwner: user.id ==
                                                 conversation.ownerId,
                                           )));
                                 }
                               },
                               child: Stack(
                                 children: [
                                   LayoutBox(
                                     child: Padding(
                                       padding: const EdgeInsets.all(8.0),
                                       child: Column(
                                         children: [
                                           Row(
                                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                             crossAxisAlignment: CrossAxisAlignment.start,
                                             children: [
                                               Expanded(
                                                 child: Padding(
                                                   padding: const EdgeInsets.only(right: 8.0),
                                                   child: Text(
                                                     conversation.applicantId.toString() ?? '',
                                                     style: const TextStyle(
                                                       fontSize: 17,
                                                     ),
                                                   ),
                                                 ),
                                               ),
                                               Text(
                                                 timeAgoDisplay(conversation.last_time!),
                                                 style: const TextStyle(
                                                   fontSize: 10,
                                                 ),
                                               ),
                                             ],
                                           ),
                                           const SizedBox(
                                             height: 5,
                                           ),
                                           Row(
                                             crossAxisAlignment: CrossAxisAlignment.start,
                                             mainAxisSize: MainAxisSize.min,
                                             children: [
                                               /*if (hasImage)
                                                 Container(
                                                   height: 50,
                                                   width: 50,
                                                   margin: const EdgeInsets.only(right: 8),
                                                   decoration: BoxDecoration(
                                                     image: DecorationImage(
                                                       image: appNetworkImage(
                                                         order!.thumbUrls.isEmpty
                                                             ? order!.imageUrls[0].toString()
                                                             : order!.thumbUrls[0].toString(),
                                                       ),
                                                       fit: BoxFit.cover,
                                                     ),
                                                     borderRadius: BorderRadius.circular(5),
                                                     border: Border.all(
                                                       color: AppColor.paragraph.withOpacity(0.2),
                                                       width: 1,
                                                     ),
                                                   ),
                                                 ),*/
                                               Expanded(
                                                 child: Text(
                                                   conversation.dealId.toString(),
                                                   style: TextStyle(
                                                     color: AppColor.paragraph,
                                                     fontSize: 12,
                                                   ),
                                                 ),
                                               )
                                             ],
                                           ),
                                         ],
                                       ),
                                     ),
                                   ),

                                   /// Unread dot
                                   if (read > 0)
                                     Positioned(
                                       left: 3,
                                       top: 3,
                                       child: Container(
                                         height: 8,
                                         width: 8,
                                         decoration: BoxDecoration(
                                           color: AppColor.secondary,
                                           shape: BoxShape.circle,
                                         ),
                                       ),
                                     )
                                 ],
                               ),
                             ),
                           );
                         }else{
                           final conversation = _messageNotifs[index];
                           /*final order = _messageNotifs[index].order as Order;
                           final bool hasImage = order.imageUrls.isNotEmpty;*/
                           final User user = GetIt.instance.get<User>();
                           final read = user.id == conversation.ownerId ? _messageNotifs[index].owner_unread : _messageNotifs[index].applicant_unread;
                           return Container(
                             margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                             child: GestureDetector(
                               onTap: () async{
                                 /*final partner = (user.id == order.owner?.id) ? order.finalApplicant : order.owner;
                                 if(user.id == order.owner?.id){
                                   _messageNotifs[index] = _messageNotifs[index].copyWith(userRead: true);
                                   setState(() {});
                                 }*/
                                 // TODO 聊天界面
                                 context.loaderOverlay.show();
                                 final conver = await ChatConversation
                                     .getChatConversation(
                                     ownerId: conversation.ownerId,
                                     applicantId: conversation.applicantId,
                                     dealId: conversation.dealId,
                                     type: OrderType.mystery.name);
                                 final partnerId = user.id ==
                                     conversation.ownerId ? conversation
                                     .applicantId : conversation.ownerId;
                                 final partner = await Partner.fetchPartnerById(
                                     partnerId);
                                 if (context.mounted) {
                                   context.loaderOverlay.hide();
                                   Navigator.of(context).push(MaterialPageRoute(
                                       builder: (_) =>
                                           OrderChatScreen(
                                             conversationUuid: conver?.uuid,
                                             type: OrderType.mystery,
                                             dealId: conversation.dealId,
                                             partner: partner!,
                                             isOwner: user.id ==
                                                 conversation.ownerId,
                                           )));
                                 }
                               },
                               child: Stack(
                                 children: [
                                   LayoutBox(
                                     child: Padding(
                                       padding: const EdgeInsets.all(8.0),
                                       child: Column(
                                         children: [
                                           Row(
                                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                             crossAxisAlignment: CrossAxisAlignment.start,
                                             children: [
                                               Expanded(
                                                 child: Padding(
                                                   padding: const EdgeInsets.only(right: 8.0),
                                                   child: Text(
                                                     conversation.uuid,
                                                     style: const TextStyle(
                                                       fontSize: 17,
                                                     ),
                                                   ),
                                                 ),
                                               ),
                                               /*Text(
                                                 timeAgoDisplay(widget.notification.createdAt),
                                                 style: const TextStyle(
                                                   fontSize: 10,
                                                 ),
                                               ),*/
                                             ],
                                           ),
                                           const SizedBox(
                                             height: 5,
                                           ),
                                           Row(
                                             crossAxisAlignment: CrossAxisAlignment.start,
                                             mainAxisSize: MainAxisSize.min,
                                             children: [
                                               /*if (hasImage)
                                                 Container(
                                                   height: 50,
                                                   width: 50,
                                                   margin: const EdgeInsets.only(right: 8),
                                                   decoration: BoxDecoration(
                                                     image: DecorationImage(
                                                       image: appNetworkImage(
                                                         order.thumbUrls.isEmpty
                                                             ? order.imageUrls[0].toString()
                                                             : order.thumbUrls[0].toString(),
                                                       ),
                                                       fit: BoxFit.cover,
                                                     ),
                                                     borderRadius: BorderRadius.circular(5),
                                                     border: Border.all(
                                                       color: AppColor.paragraph.withOpacity(0.2),
                                                       width: 1,
                                                     ),
                                                   ),
                                                 ),*/
                                               Expanded(
                                                 child: Text(
                                                   conversation.dealId.toString(),
                                                   style: TextStyle(
                                                     color: AppColor.paragraph,
                                                     fontSize: 12,
                                                   ),
                                                 ),
                                               )
                                             ],
                                           ),
                                         ],
                                       ),
                                     ),
                                   ),

                                   /// Unread dot
                                   if (read > 0)
                                     Positioned(
                                       left: 3,
                                       top: 3,
                                       child: Container(
                                         height: 8,
                                         width: 8,
                                         decoration: BoxDecoration(
                                           color: AppColor.secondary,
                                           shape: BoxShape.circle,
                                         ),
                                       ),
                                     )
                                 ],
                               ),
                             ),
                           );
                         }
                        },
                      ),
                    ),
                  ),
        ]))
      ],
    );
  }
}
