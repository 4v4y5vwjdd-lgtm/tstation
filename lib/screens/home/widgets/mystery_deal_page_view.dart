import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../config/definition.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../../../widgets/screen/view_mystery_screen.dart';
import '../../authentication/authentication_screen.dart';
import '../../order/apis/mystery_api.dart';
import '../../user_profile/deal_record/post_mystery_screen.dart'; // 建议引入用于图片缓存


final _logger = GetIt.instance.get<Logger>();
/// 玩盲盒页面
class MysteryDealPageView extends StatefulWidget {
  const MysteryDealPageView({super.key});

  @override
  State<MysteryDealPageView> createState() => _MysteryDealPageViewState();
}

class _MysteryDealPageViewState extends State<MysteryDealPageView> with AutomaticKeepAliveClientMixin{
  final RefreshController _refreshController = RefreshController(initialRefresh: false);
  bool _isFetching = false;
  final ScrollController _scrollController = ScrollController();
  bool canScroll = true;
  final User _user = GetIt.instance.get<User>();
  int _pageSize = 1;
  final List<MysteryDeal> _orders = [];
  PaginatedData<List<MysteryDeal>>? _response;

  @override
  bool get wantKeepAlive => true;

  void _scrollListener() {
    if (_scrollController.hasClients && _scrollController.position.maxScrollExtent > 0) {
      canScroll = true;
    } else {
      canScroll = false;
    }
  }

  // 下拉刷新逻辑
  Future<void> _onRefresh() async{
    setState(() {
      _orders.clear();
      _isFetching = false;
      _pageSize = 1;
    });
    await _onLoading();
    _refreshController.refreshCompleted(resetFooterState: true);
  }
  // 上拉加载逻辑
  Future<void> _onLoading() async{
    if(_isFetching) return;
    _isFetching = true;
    PaginatedData<List<MysteryDeal>>? response;
    try{
      response = await MysteryApi.getAllPublished(page: _pageSize);
      _response = response;
      if(_response != null) _orders.addAll(_response!.data);
      if(!mounted) return;
      setState(() {
        _pageSize++;
        _isFetching = false;
      });
      if(!_response!.hasNextPage()){
        _refreshController.loadNoData();
      }else{
        _refreshController.loadComplete();
      }
      await Future.delayed(const Duration(milliseconds: 50));
      _scrollListener();
    }catch(e, s){
      _logger.e(e.toString());
      _logger.e(s.toString());
    }finally{
      if (mounted) {
        context.loaderOverlay.hide();
      }
    }
  }


  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      context.loaderOverlay.show();
      await _onLoading();
    });
    super.initState();
  }

  @override
  void dispose() {
    _refreshController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    // 使用 GridView 展示商品卡片
    return SmartRefresher(
        controller: _refreshController,
        enablePullDown: true,
        enablePullUp: true,
        onRefresh: _onRefresh,
        onLoading: _onLoading,
        footer: customFooter(
        ),
      child: _isFetching ? Container()
      : MasonryGridView.builder(
          controller: _scrollController,
          gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
          ),
          itemCount: _orders.length,
          itemBuilder: (context, index){
            return _buildMysteryBoxCard(_orders[index]);
          },
      ),
    );
  }

  Widget _buildMysteryBoxCard(MysteryDeal deal) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      // 2. 使用 Material 包裹以支持 InkWell 和 背景色
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        clipBehavior: Clip.antiAlias,
        child: InkWell(

          onTap: () async{
            //  跳转到详情页
            if(!_user.isLoggedIn){
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const AuthenticationScreen(),
                ),
              );
              return;
            }
            if(deal.owner!.id == _user.id){
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (context) => const PostMysteryScreen(tabIndex: 1),
                ),
              );
              return;
            }
            try{
              context.loaderOverlay.show();
              await MysteryApi.getMysteryDetails(id: deal.id).then((newDeal){
                if(newDeal != null){
                  if(mounted){
                    if(mounted) context.loaderOverlay.hide();
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => ViewMysteryScreen(order: newDeal),
                      ),
                    );
                  }
                }
              });
            }finally{
              if(mounted)context.loaderOverlay.hide();
            }
          },
          // 4. 原有的 Column 作为 InkWell 的 child
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [

              AspectRatio(
                aspectRatio: 4 / 3,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        'assets/images/captcha_image.png',
                        fit: BoxFit.cover,
                      ),
                    ),
                    // 盲盒标签
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          "Mystery",
                          style: TextStyle(color: Colors.white, fontSize: 10),
                        ),
                      ),
                    )
                  ],
                ),
              ),

              // --- 信息区域 ---
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // 标题
                    Text(
                      deal.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),

                    const SizedBox(height: 4),

                    // 发布者 + 时间
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 8,
                          backgroundImage: NetworkImage(deal.owner!.avatar),
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            deal.owner?.username ?? '',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 11, color: Colors.grey[600]),
                          ),
                        ),
                        Text(
                          timeAgoDisplay(deal.updateTime),
                          style: TextStyle(fontSize: 10, color: Colors.grey[400]),
                        ),
                      ],
                    ),

                    const SizedBox(height: 4),

                    // 价格 + 购买按钮
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          priceFormat(
                            context: context,
                            price: deal.price,
                            locale: AppLocalization.currentLocale!,
                          ),
                          style: const TextStyle(
                            fontSize: 18,
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                            height: 1,
                          ),
                        ),
                        const Spacer(),
                        InkWell(
                          onTap: () {
                            Navigator.of(context).push(
                                MaterialPageRoute(builder: (context) => ViewMysteryScreen(order: deal,))
                            );
                          },
                          borderRadius: BorderRadius.circular(20),
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.red.shade50,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.add_shopping_cart, size: 16, color: Colors.red),
                          ),
                        )
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}