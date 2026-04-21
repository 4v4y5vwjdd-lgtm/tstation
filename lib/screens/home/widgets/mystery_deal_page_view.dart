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
import '../../../widgets/mystery_grid_card.dart';
import 'component/deal_grid.dart' show kHomeMasonryHorizontalPadding;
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
          : Padding(
        padding: const EdgeInsets.symmetric(horizontal: kHomeMasonryHorizontalPadding),
        child: MasonryGridView.builder(
          controller: _scrollController,
          gridDelegate: const SliverSimpleGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
          ),
          itemCount: _orders.length,
          itemBuilder: (context, index){
            return MysteryGridCard(deal: _orders[index]);
          },
        ),
      ),
    );
  }

}