import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../config/definition.dart';
import '../../../enums/order_type.dart';
import '../../../exceptions/no_internet_exception.dart';
import '../../../models/chat_conversation.dart';
import '../../../models/deal_notification.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/order.dart';
import '../../../models/paginated_data.dart';
import '../../../models/partner.dart';
import '../../../models/user.dart';
import '../../../styles/scroll_behavior.dart';
import '../../../utils/package.dart';
import '../../../utils/security_guard.dart';
import '../../../widgets/screen/order_chat_screen.dart';
import '../../authentication/authentication_screen.dart';
import 'notification_layout.dart';

class MessageNotificationTab extends StatefulWidget{
  final Function(int?)? onRead;
  const MessageNotificationTab({
    super.key,
    this.onRead,
  });
  @override
  State<StatefulWidget> createState() => MessageNotificationTabState();
}




class MessageNotificationTabState extends State<MessageNotificationTab>
 with AutomaticKeepAliveClientMixin{
  final RefreshController _messageRefreshController =
  RefreshController(initialRefresh: false);
  bool _isFetchingMessages = false;
  int _messagePage = 1;
  PaginatedData<List<ChatConversation>>? _messageResponse;
  final List<ChatConversation> _messageNotifs = [];
  final ScrollController _messageScrollController = ScrollController();
  bool _messageCanScroll = true;
  final User user = GetIt.instance.get<User>();
// -------------------------
  // 信息消息逻辑
  // -------------------------
  Future<void> _refreshMessages() async {
    try {
      setState(() {
        _messageNotifs.clear();
        _isFetchingMessages = false;
        _messagePage = 1;
      });
      await _fetchMessages();
    } catch (e) {
      _messageRefreshController.refreshFailed(); // 失败
    } finally {
      _messageRefreshController.refreshCompleted(resetFooterState: true); // 无论成功失败都停止转圈
    }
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

  bool _initialized = false;
  int _lastCount = 0;
  void initIfNeeded() {
    if (!mounted) return;

    int currentCount = Global.unreadCountsNotifier.value.chat;
    // 1. 当前未读数比上一次记录的要多（证明有新通知进来了）
    // 2. 或者当前有未读消息，且列表还从来没有初始化过
    if (currentCount > _lastCount || (currentCount > 0 && !_initialized)) {
      _lastCount = currentCount;
      _initialized = true;


      _messageRefreshController.requestRefresh();
    } else {

      _lastCount = currentCount;
    }
  }

  @override
  void dispose() {
    _messageRefreshController.dispose();
    _messageScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ScrollConfiguration(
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
              final deal = _messageNotifs[index].deal as MysteryDeal;
              final bool hasImage = deal.imageUrls.isNotEmpty;
              final conversation = _messageNotifs[index];

              final unread = user.id == conversation.ownerId ? _messageNotifs[index].owner_unread : _messageNotifs[index].applicant_unread;
              return NotificationLayout(
                  title: deal.title,
                  subtitle: conversation.last_message,
                  time: timeAgoDisplay(conversation.last_time!),
                  imageUrl: hasImage
                      ? (deal.thumbUrls.isEmpty
                          ? deal.imageUrls[0].toString()
                          : deal.thumbUrls[0].toString())
                      : null,
                  unread: unread > 0,
                  onTap: () async {
                    setState(() {
                      _makeRead(conversation, index);
                    });
                    await DealNotification.count();
                    if(!context.mounted) return;
                    await _handMysteryChat(context, conversation);
                  });
            }else{
              final conversation = _messageNotifs[index];
              final deal = _messageNotifs[index].deal as Order;
              final bool hasImage = deal.imageUrls.isNotEmpty;
              final User user = GetIt.instance.get<User>();
              final unread = user.id == conversation.ownerId ? _messageNotifs[index].owner_unread : _messageNotifs[index].applicant_unread;
              return  NotificationLayout(
                  title: deal.title,
                  time: timeAgoDisplay(conversation.last_time!),
                  unread: unread > 0,
                  subtitle: conversation.last_message,
                  imageUrl: hasImage ? (deal.thumbUrls.isEmpty
                      ? deal.imageUrls[0].toString()
                      : deal.thumbUrls[0].toString()) : null,
                  onTap: ()async{
                    setState(() {
                      _makeRead(conversation, index);
                    });
                    await DealNotification.count();
                    if(!context.mounted) return;
                  await _handleDealChat(context, conversation);
              });
            }
          },
        ),
      ),
    );
  }


  Future<void> _handMysteryChat(BuildContext context, ChatConversation conversation) async{
    {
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
        SecurityGuard.push(context, MaterialPageRoute(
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
    }
  }

  Future<void> _handleDealChat(BuildContext context, ChatConversation conversation)async{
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
        type: OrderType.deal.name);
    final partnerId = user.id ==
        conversation.ownerId ? conversation
        .applicantId : conversation.ownerId;
    final partner = await Partner.fetchPartnerById(
        partnerId);
    if (context.mounted) {
      context.loaderOverlay.hide();
      SecurityGuard.push(context, MaterialPageRoute(
          builder: (_) =>
              OrderChatScreen(
                conversationUuid: conver?.uuid,
                type: OrderType.deal,
                dealId: conversation.dealId,
                partner: partner!,
                isOwner: user.id ==
                    conversation.ownerId,
              )));
    }
  }

  void _makeRead(ChatConversation conversation, int index){
    bool isOwner = user.id == conversation.ownerId;
    if(isOwner) {
     _messageNotifs[index] =  _messageNotifs[index].copyWith(owner_unread: 0);
    } else {
      _messageNotifs[index] = _messageNotifs[index].copyWith(applicant_unread: 0);
    }
  }
  @override
  bool get wantKeepAlive => true;
}