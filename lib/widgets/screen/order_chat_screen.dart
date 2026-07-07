
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_chat_types/flutter_chat_types.dart' as types;
import 'package:flutter_chat_ui/flutter_chat_ui.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';

import '../../enums/order_type.dart';
import '../../l10n/l10n.dart';
import '../../models/order.dart';
import '../../models/partner.dart';
import '../../models/user.dart';
import '../../screens/authentication/authentication_screen.dart';
import '../../screens/order/apis/mystery_api.dart';
import '../../screens/order/apis/mystery_favorites_api.dart';
import '../../screens/order/order_screen.dart';
import '../../screens/user_profile/deal_record/application_selection/application_selection_screen.dart';
import '../../screens/user_profile/deal_record/partner_details_screen.dart';
import '../../screens/user_profile/mystery_deal_record/mystery_application_selection_screen.dart';
import '../../services/api.dart';
import '../../services/chat_status_service.dart';
import '../../services/notification_handler.dart';
import '../../styles/color.dart';
import '../../utils/action_guard_mixin.dart';
import '../../utils/common.dart';
import '../../utils/deal.dart';
import '../../utils/dialog.dart';
import '../../utils/order_route_helper.dart';
import '../../utils/toast.dart';
import 'view_mystery_screen.dart';
import 'view_order_screen.dart';

class OrderChatScreen extends StatefulWidget{

  final OrderType type;
  final String? conversationUuid;
  final int dealId;
  final Partner partner;
  final bool isOwner;
  final bool canSend;

  const OrderChatScreen({
    super.key,
    required this.dealId,
    required this.partner,
    required this.type,
    this.conversationUuid,
    this.isOwner = false,
    this.canSend = true,
    });
  @override
  State<StatefulWidget> createState() => _OrderChatScreenState();

}

class _OrderChatScreenState extends State<OrderChatScreen> with ActionGuardMixin{
  int _page = 1;
  bool _hasMore = true;
  bool _isLoadingMore = false;
  List<types.Message> _messages = [];
  final User _user = GetIt.instance.get<User>();
  StreamSubscription? _fbSubscription;
  final ChatStatusService _chatStatus = GetIt.instance.get<ChatStatusService>();
  StreamSubscription? _messageSubscription;
  late types.User _typeUser;
   bool _isLoading = false;
   bool _canSend = false;
  final _textController = TextEditingController();
  final _closeDialogController = TextEditingController();
  String? _conversationUuid;
  final GlobalKey formKey = GlobalKey<FormState>();
  @override
  void initState() {
    super.initState();

    _textController.addListener(_textControllerListener);

    _canSend = widget.canSend;
    _conversationUuid = widget.conversationUuid;
    _messageSubscription = _chatStatus.messageStream.listen((data) {
      // 转换并更新 UI
      _handleIncomingMessage(data);
    });
    _typeUser = types.User(id: _user.id!.toString(), firstName: _user.username);
    _chatStatus.setActiveChat(_conversationUuid);
    _loadHistory();
    NotificationHandler.readMessage(conversationUuid: _conversationUuid);
    // _listenRealtime();
  }
  void _handleIncomingMessage(Map<String, dynamic> data) {

    final newMessage = _convertToMessage(data);

    setState(() {
      // 1. 插入消息
      _messages.insert(0, newMessage);
      final ids = _messages.map((e) => e.id).toSet();
      _messages.retainWhere((x) => ids.remove(x.id));

      _messages.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
    });
    if (data['is_truncated'] == '1' || data['is_truncated'] == 1) {
      _fetchSingleMessageFromServer(data['msg_id']);
    }
  }
  @override
  void dispose() {
    _chatStatus.clear();
    _fbSubscription?.cancel();
    _messageSubscription?.cancel();
    _textController.removeListener(_textControllerListener);
    _textController.dispose();
    _closeDialogController.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: InkWell(
        onTap: () {
          pushScreen(context, PartnerDetailsScreen(partner: widget.partner, isUser: false,));
        },
        borderRadius: BorderRadius.circular(8), // 加上点击水波纹的圆角
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // 用户头像
              CircleAvatar(
                radius: 16.0,
                backgroundImage: appNetworkImage(widget.partner.avatar),
              ),
              const SizedBox(width: 10.0),
              Flexible(
                child: Text(
                  widget.partner.username,
                  style: const TextStyle(fontSize: 18.0, color: Colors.white),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
      centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.assignment_outlined, color: Colors.white),
            tooltip: L10n.of(context)!.dealDetail,
            onPressed: ()async=>_navigatorToDetails(),
          ),
        ],),

      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(child: Chat(
        emptyState: Center(
          child: Text(L10n.of(context)!.emptyChatTip),
        ),
        messages: _messages,
        onSendPressed: _handleSend,
        user: _typeUser,
        showUserNames: true,
        inputOptions: InputOptions(enabled: _canSend, textEditingController: _textController), // 是否允许输入,
        onEndReached: ()=>_loadHistory(loadMore: true),
        isLastPage: _hasMore,
        theme: DefaultChatTheme(
          primaryColor: AppColor.primary,
          inputPadding: EdgeInsets.symmetric(vertical: 14),
          inputMargin: EdgeInsets.fromLTRB(
              10, 0, 10, 20),
          inputBorderRadius: BorderRadius.all(Radius.circular(30)),
        ),
        l10n:
        ChatL10nZhCN(inputPlaceholder: _canSend ? L10n.of(context)!.sendMessage : L10n.of(context)!.itemFinishedChatTip),
      )),
    );
  }
  void _textControllerListener() {
    if (_textController.text.length > 1000) {
      AppToast.alert(L10n.of(context)!.maxInputLimit);
      _textController.text = _textController.text.substring(0, 1000);
      _textController.selection = TextSelection.fromPosition(
        TextPosition(offset: _textController.text.length),
      );
    }
  }
  Future<void> _loadHistory({bool loadMore = false}) async {
    if(_isLoadingMore)return;
    if(loadMore){
      if(!_hasMore) return;
      _isLoadingMore = true;
    }else{
      setState(() {
        _isLoading = true;
      });
    }
    try {
      Map<String, String>? queries;
      if(_conversationUuid != null){
        queries =  {
          'conversation_uuid': _conversationUuid!,
          'page': _page.toString()
        };
      }
      final response = await Api().get(
        path: '/api/chat/message',
        queries: queries
      );

      if (response != null && response.success) {
        final List<dynamic> data = response.data!['messages'];
        _conversationUuid = response.data!['conversation_uuid'];
        final messages = data.map((json) {
          getIt.get<Logger>().d(json);
          return _convertToMessage(Map<String, dynamic>.from(json));
        }).toList();

        if(loadMore){
          setState(() {
            _messages.addAll(messages);
            _messages.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
          });
        }else{
          setState(() {
            _messages = messages;
            _messages.sort((a, b) => b.createdAt!.compareTo(a.createdAt!));
          });
        }

        if(data.isEmpty){
          _hasMore = false;
        }else{
          _page++;
        }

      }
    } catch (e) {
      print(e);
    }
    setState(() {
      _isLoading =false;
      _isLoadingMore = false;
    });
  }
  types.Message _convertToMessage(Map<String, dynamic> json) {
    getIt.get<Logger>().d(json);
    final msgType = json['msg_type'];
    Map<String, dynamic> data = {};

    if (json['data'] != null) {
      if (json['data'] is String) {
        data = jsonDecode(json['data']);
      } else if (json['data'] is Map) {
        data = json['data'];
      }
    }
    bool isTruncated = json['is_truncated'] == '1' || json['is_truncated'] == 1;
    switch(msgType){
      case 'text':
        return  types.TextMessage(
          author: types.User(id: json['sender_id'].toString()),
          createdAt: int.tryParse(json['timestamp'].toString()),
          id: json['msg_id'],
          text: data['text'],
          status: isTruncated ? types.Status.sending : types.Status.delivered,
        );
      case 'image':
        return types.ImageMessage(
          author: types.User(id: json['sender_id'].toString()),
          createdAt: int.tryParse(json['timestamp'].toString()),
          id: json['msg_id'],
          uri: data['url'],
          name: 'image',
          size: data['size'] ?? 0,
        );
      default:
        return types.TextMessage(
          author: types.User(id: json['sender_id'].toString()),
          createdAt: int.tryParse(json['timestamp'].toString()),
          id: json['msg_id'],
          text: '[unsupported message]',
        );
    }
  }

  void _handleSend(types.PartialText message) async {
    final msgId = DateTime.now().millisecondsSinceEpoch.toString();
    // 1. 立即更新 UI
    final myMsg = types.TextMessage(
      author: _typeUser,
      createdAt: DateTime.now().millisecondsSinceEpoch,
      id: msgId,
      text: message.text,
      status: types.Status.sending
    );
    setState(() => _messages.insert(0, myMsg));

    final logger = GetIt.I.get<Logger>();
    logger.d(widget.type.name);
    var payload;
    if(_conversationUuid== null){
      payload = {
        'type': widget.type.name,
        'deal_id': widget.dealId,
        'owner_id': widget.isOwner ? _user.id : widget.partner.id,
        'applicant_id': (!widget.isOwner) ? _user.id : widget.partner.id,

        'msg_type': 'text',
        'data':{
          'text':message.text
        }
      };
    }else{
      payload = {
        'conversation_uuid': _conversationUuid,
        'type': widget.type.name,
        'msg_type': 'text',
        'data': {
          'text': message.text
        }
      };
    }
    // 2. 调用 PHP 接口
    try{
      final res = await Api().post(path: 'api/chat/message', payload: payload);
      if(res?.success ?? false){
        _conversationUuid = res!.data!['conversation_uuid'];
        _chatStatus.setActiveChat(_conversationUuid);
        setState(() {
          int index = _messages.indexWhere((m) => m.id == msgId);
          if (index != -1) {
            final oldMsg = _messages[index] as types.TextMessage;
            String serverMsgId = res.data!['msg_id'] ?? msgId;
            _messages[index] = oldMsg.copyWith(
              id: serverMsgId,
              status: types.Status.delivered,
            );
          }
        });
      }else{
        _handleSendError(msgId, errorMsg: res?.message);
      }
    }catch(e){
      getIt.get<Logger>().e(e);
      _handleSendError(msgId, errorMsg: e.toString());
    }

  }
  void _handleSendError(String localMsgId, {String? errorMsg}) {
    setState(() {
      int index = _messages.indexWhere((m) => m.id == localMsgId);
      if (index != -1) {
        final oldMsg = _messages[index] as types.TextMessage;
        _messages[index] = oldMsg.copyWith(
          status: types.Status.error,
        );
      }
    });


    if (errorMsg != null && errorMsg.isNotEmpty) {
      AppToast.alert(errorMsg);
    } else {
      // 降级话术
      AppToast.alert(L10n.of(context)!.unknownError);
    }
  }
  Future<void> _navigatorToDetails()async{

    try{
      final orderId = await hadOrder();
      if(!mounted) return;
      if(orderId == null){
        if(widget.type == OrderType.deal){
          Order deal = await Order.getDealById(context: context, ids: widget.dealId);
          if(!mounted) return;
          bool apply = applied(
            deal.applicantsId,
            _user.id,
          );
          bool cancelledDeal = cannotApply(
            deal.cancelRecord,
            deal.cancelApplicantsId,
            _user.id,
          );
          if(_user.id == deal.owner!.id){
            bool applied = (deal.applicantsId != null && deal.applicantsId!.isNotEmpty) ||
                (deal.cancelRecord?.isNotEmpty ?? false);
            pushScreen(context, ViewOrderScreen(
              order: deal,
              floatingButtonText: applied
                  ? null
                  : Text(
                L10n.of(context)!.edit2,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
              floatingButtonColor: applied ? null : AppColor.paragraph,
              floatingButtonAction: applied
                  ? null
                  : () async {
                await Order.getDealById(context: context, ids: deal.id).then((deal) async {
                  if ((deal as Order).applicantsId != null && deal.applicantsId!.isNotEmpty) {
                    genericDialog(
                      context: context,
                      title: L10n.of(context)!.cantEdit,
                      msg: L10n.of(context)!.userApplying,
                      buttonText: L10n.of(context)!.checkNow,
                      onDismissed: () async {
                        Navigator.of(context).pushReplacement(
                          MaterialPageRoute(
                            builder: (context) => ApplicationSelectionScreen(
                              order: deal,
                            ),
                          ),
                        );
                      },
                    );
                  } else {
                    final r = await Navigator.of(context).push<int>(
                      MaterialPageRoute(
                        builder: (context) => OrderScreen(
                          order: deal,
                        ),
                      ),
                    );
                    if (context.mounted && r != null) {
                      Navigator.of(context).pop(r);
                    }
                  }
                });
              },
              secondaryButtonText: applied
                  ? Text(
                L10n.of(context)!.application(deal.applicantsId?.length ?? 0),
                style: const TextStyle(color: Colors.white, fontSize: 14),
              )
                  : Text(
                L10n.of(context)!.extraFee,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
              secondaryButtonAction: applied
                  ? () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (context) => ApplicationSelectionScreen(
                      order: deal,
                    ),
                  ),
                );
              }
                  : () {
                // Apply page bottom modal
                showPriceUpdateModal(
                  context: context,
                  order: deal,
                  originalPrice: deal.price,
                  formKey: formKey as GlobalKey<FormState>,
                );
              },
              secondaryButtonColor: applied ? AppColor.secondary : AppColor.primary,
            ));
          }
          else {
            pushScreen(context, ViewOrderScreen(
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
                    order: deal,
                  );
                });
              },
              btnDescription: cancelledDeal ? '*${L10n.of(context)!.cannotApplyTip}' : null,
            ));
            if(mounted)context.loaderOverlay.hide();
          }
        }
        else{
          final newDealFuture = MysteryApi.getMysteryDetails(id: widget.dealId);
          final favoriteFuture =  MysteryFavoritesApi.checkFavorites(mysteryId: widget.dealId);
          final favorite = await favoriteFuture;
          final deal = await newDealFuture;
          if(deal == null) return;
          final bool locked = deal.mysteryOwnerMustCloseNotUnpublish;
          final bool hasApplied = deal.applicationsCount > 0;
          final closeFormKey = GlobalKey<FormState>();
          if(mounted){
            if(_user.id == deal.owner!.id){
              Navigator.of(context).push(MaterialPageRoute(
                  builder: (context) => ViewMysteryScreen(
                    deal: deal,
                    initFavorite: favorite,
                    customButtonText: locked
                        ? L10n.of(context)!.closeItem
                        : (hasApplied
                        ? L10n.of(context)!
                        .application(deal.applicationsCount)
                        : L10n.of(context)!.unpublish),
                    customButtonColor: Colors.red,
                    customOnPressed: locked
                        ? () {
                      showCloseDialog(
                          context: context,
                          order: deal,
                          formKey: closeFormKey,
                          controller: _closeDialogController);
                    }
                        : (hasApplied
                        ? () {
                      Navigator.of(context).push(MaterialPageRoute(
                          builder: (context) =>
                              MysteryApplicationSelectionScreen(
                                deal: deal,
                              )));
                    }
                        : () {
                      showUnpublishDealDialog(
                          deal: deal, context: context);
                    }),
                  )));
            }else{
              pushScreen(context, ViewMysteryScreen(deal: deal, initFavorite: favorite, reportable: true,));
            }
            context.loaderOverlay.hide();
          }
        }
      }else {
        await OrderRouteHelper.navByStatus( widget.type.name, orderId);

      }
    }catch(e, s){
      getIt.get<Logger>().e(e, stackTrace: s);
      if(mounted)AppToast.alert(L10n.of(context)!.unknownError);
    }
  }
  Future<int?> hadOrder()async{
    var applicantId = widget.isOwner ? widget.partner.id : _user.id!;
    final queries = {
      'deal_id': widget.dealId.toString(),
      'applicant_id': applicantId.toString(),
      'type': widget.type.name
    };
    var res = await Api().get(path: 'api/user/had-order', queries: queries);
    if(res?.success ?? false){
      return res!.data!['deal_id'];
    }else{
      return null;
    }
  }

  Future<void> _fetchSingleMessageFromServer(String msgId) async {
    try {
      final response = await Api().get(
          path: '/api/chat/message/detail',
          queries: {'msg_id': msgId, 'uuid': _conversationUuid}
      );

      if (response != null && response.success) {
        final Map<String, dynamic> fullMsgJson = Map<String, dynamic>.from(response.data!);
        final fullMessage = _convertToMessage(fullMsgJson);

        setState(() {

          int index = _messages.indexWhere((m) => m.id == msgId);
          if (index != -1) {
            _messages[index] = fullMessage;
          }
        });
      }
    } catch (e) {
      GetIt.instance.get<Logger>().e('后台下载完整消息失败: $e');
      // 可选：如果下载失败，把状态改成 partialText 或者是 failed，让用户知道没加载出来
    }
  }
}