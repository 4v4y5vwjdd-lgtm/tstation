import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';
import 'package:logger/logger.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../../../config/definition.dart';
import '../../../models/mystery_deal.dart';
import '../../../models/paginated_data.dart';
import '../../../models/user.dart';
import '../../../utils/package.dart';
import '../../../widgets/mystery_grid_card.dart';
import '../../authentication/authentication_screen.dart';
import '../../order/apis/mystery_api.dart';
import 'component/deal_grid.dart' show kHomeMasonryHorizontalPadding;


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
  // final ScrollController _scrollController = ScrollController();
  bool canScroll = true;
  final User _user = GetIt.instance.get<User>();
  int _pageSize = 1;
  final List<MysteryDeal> _orders = [];
  PaginatedData<List<MysteryDeal>>? _response;

  @override
  bool get wantKeepAlive => true;

  /*void _scrollListener() {
    if (_scrollController.hasClients && _scrollController.position.maxScrollExtent > 0) {
      canScroll = true;
    } else {
      canScroll = false;
    }
  }*/

  // 下拉刷新逻辑
  Future<void> _onRefresh() async{
    setState(() {
      // _orders.clear();
      _isFetching = false;
      _pageSize = 1;
      Global.globalSeed = DateTime.now().millisecondsSinceEpoch;
    });
    await _fetchNewData();
    if (!mounted) return;
    _refreshController.refreshCompleted(resetFooterState: true);
  }
  Future<void> _fetchNewData() async {
    if (_isFetching) return;
    _isFetching = true;

    try {
      // 假设我们刷新永远拿第一页
      var response = await MysteryApi.getAllPublished(page: 1);

      if (!mounted) return;

      setState(() {
        // 拿到数据后再统一更新，这样列表不会经历“从有到无再到有”的瞬间消失
        _orders.clear();
        if (response != null) {
          _orders.addAll(response.data);
        }
        _pageSize = 2; // 下一次加载从第二页开始
        _isFetching = false;
      });
    } catch (e, s) {
      _logger.e(e.toString());
      if (mounted) {
        _refreshController.refreshFailed();
        setState(() => _isFetching = false);
      }
    }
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
      // _scrollListener();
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
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      context.loaderOverlay.show();
      try {
        await _onRefresh();
      } finally {
        if (mounted) {
          context.loaderOverlay.hide();
        }
      }
    });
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
      // 与 DealGridView 相同：须用 CustomScrollView，SmartRefresher 才能识别 ScrollView 并联动下拉/上拉
      child: CustomScrollView(
        primary: false,
        physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.symmetric(
              horizontal: kHomeMasonryHorizontalPadding,
              vertical: 10,
            ),
            sliver: SliverMasonryGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: 0,
              crossAxisSpacing: 0,
              childCount: _orders.length,
              itemBuilder: (context, index) {
                return MysteryGridCard(deal: _orders[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

}