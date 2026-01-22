import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../config/definition.dart';
import '../../../enums/mystery_deal_status.dart';
import '../../../l10n/l10n.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../utils/dialog.dart';
import '../../../utils/misc.dart';
import '../../../utils/package.dart';
import '../../../widgets/colored_corner.dart';
import '../../../widgets/screen/view_mystery_screen.dart';
import '../../order/apis/mystery_api.dart';
import '../../order/apis/mystery_favorites_api.dart';
import '../../user_profile/deal_record/post_mystery_screen.dart';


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
    final width = MediaQuery.of(context).size.width * 0.42;

    // 2. 判断是否有图
    final bool noImage = deal.thumbUrls.isEmpty && deal.imageUrls.isEmpty;

    return Container(
      margin: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(3),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: ColoredCorner(
        // Minimize size to make it appears that it is not rendered
        size: deal.isMystery ? 45 : 0,
        content: Text.rich(
          TextSpan(
            text: deal.isMystery ? L10n.of(context)!.mystery : '',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        color: AppColor.secondary,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(3),
            onTap: () async {
              /*if (!_user.isLoggedIn) {
              Navigator.of(context).push(
                MaterialPageRoute(builder: (context) => const AuthenticationScreen()),
              );
              return;
            }*/
              if (deal.owner!.id == _user.id) {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const PostMysteryScreen(tabIndex: 1)),
                );
                return;
              }
              try {
                context.loaderOverlay.show();
                final newDealFuture = MysteryApi.getMysteryDetails(id: deal.id);
                bool favorite = false;
                if(_user.isLoggedIn){
                  final favoriteFuture = MysteryFavoritesApi.checkFavorites(mysteryId: deal.id);
                  favorite = await favoriteFuture;
                }
                final newDeal = await newDealFuture;
                if (newDeal != null && mounted ) {
                  context.loaderOverlay.hide();
                  if(newDeal.statusId == MysteryDealStatus.post.id) {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => ViewMysteryScreen(deal: newDeal, initFavorite: favorite, reportable: true,)),
                    );
                  }else{
                    genericDialog(context: context, title: L10n.of(context)!.failedDeal2, msg: L10n.of(context)!.itemRemoved);
                  }
                }
              } finally {
                if (mounted) context.loaderOverlay.hide();
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // 上半部分：图片/标题/详情
                  Column(
                    children: [
                      // A. 图片区域
                      if (!noImage)
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              height: width, // 正方形图片
                              width: width,
                              margin: const EdgeInsets.only(top: 8),
                              decoration: BoxDecoration(
                                image: DecorationImage(
                                  image: NetworkImage(
                                    deal.thumbUrls.isEmpty
                                        ? deal.imageUrls[0].toString()
                                        : deal.thumbUrls[0].toString(),
                                  ),
                                  fit: BoxFit.cover,
                                ),
                                borderRadius: BorderRadius.circular(5),
                                border: Border.all(
                                  color: AppColor.paragraph.withOpacity(0.2),
                                  width: 1,
                                ),
                              ),
                              // 盲盒标签
                              child: null,
                            ),
                          ],
                        ),

                      const SizedBox(height: 8),

                      // B. 时间 (发布时间)
                      Container(
                        padding: EdgeInsets.zero,
                        width: width,
                        child: Text(
                          timeAgoDisplay(deal.updateTime),
                          style: const TextStyle(fontSize: 10),
                          textAlign: TextAlign.end,
                        ),
                      ),
                      const SizedBox(height: 5),

                      // C. 标题
                      SizedBox(
                        width: width,
                        child: Text(
                          deal.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: noImage ? 20 : 17,
                          ),
                          maxLines: noImage ? 3 : 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 5),

                      // D. 详情 (仅在无图时显示)
                      /*if (deal.details != null && noImage) ...[
                      SizedBox(
                        width: width,
                        child: Text(
                          deal.details!,
                          style: TextStyle(fontSize: 12, color: AppColor.paragraph),
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],*/
                    ],
                  ),

                  // 下半部分：底部信息 (用户信息、时长/人数、价格)
                  SizedBox(
                    width: width,
                    child: Column(
                      children: [
                        if(!deal.isMystery)...[
                          //显示“时长”或“人数”
                          Row(
                            // 1. 关键属性：让子元素在水平方向两端对齐
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              // 左侧：时长
                              Flexible( // 使用 Flexible 防止文字过长导致溢出
                                child: Text(
                                  '${deal.minServiceDuration}h',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColor.paragraph,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),

                              // 添加一点间距，防止两个文字紧贴在一起
                              const SizedBox(width: 4),

                              // 右侧：人数
                              Flexible(
                                child: Text(
                                  deal.maxParticipants == null ? L10n.of(context)!.noLimit1 : L10n.of(context)!.peopleCap(deal.maxParticipants!),
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColor.paragraph,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.right, // 2. 确保文字靠右对齐（如果是多行或非满宽时有用）
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 5),
                        ],

                        // F. 用户名 和 价格
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            // 用户名
                            Row(
                              children: [
                                Icon(
                                  Icons.person_sharp,
                                  color: AppColor.paragraph,
                                  size: 16,
                                ),
                                SizedBox(
                                  width: width / 2.7,
                                  child: Text(
                                    deal.owner?.username ?? '',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: AppColor.paragraph,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    softWrap: false,
                                  ),
                                ),
                              ],
                            ),

                            // 价格
                            Text(
                              priceFormat(
                                context: context,
                                price: deal.price * deal.minServiceDuration,
                                locale: AppLocalization.currentLocale!,
                              ),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColor.secondary, // 使用主题色
                              ),
                            )
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  )
                ],
              ),
            ),
          ),
        ),),
    );

  }
}