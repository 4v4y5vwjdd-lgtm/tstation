import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../../../l10n/l10n.dart';
import '../../../main.dart';
import '../../../models/idle/product_model.dart';
import '../../../models/partner.dart';
import '../../../utils/dialog.dart';
import '../../../utils/product_repository.dart';
import '../../../utils/toast.dart';

// 定义一个内部类，用来聚合每个 Tab 独立的分页状态
class TabPageState {
  List<ProductModel> items = [];
  int currentPage = 1;
  bool hasMore = true;
  bool isLoading = false;
  bool isFirstLoaded = false; // 用于判断是否是第一次切换过来（实现懒加载）
}
final _logger = GetIt.I.get<Logger>();
class PartnerDetailProvider with ChangeNotifier {
  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;
  // 1. 顶部的数量看板状态
  final int partnerId;
  PartnerDetailProvider({required this.partnerId});
  Partner? partner;
  int _sellingCount = 0;
  int _soldCount = 0;
  int _offShelfCount = 0;

  int get sellingCount => _sellingCount;
  int get soldCount => _soldCount;
  int get offShelfCount => _offShelfCount;

  bool _isCountLoading = false;
  bool get isCountLoading => _isCountLoading;

  // 2. 使用 Map 统一管理三个 Tab 的分页状态
  final Map<ProductStatus, TabPageState> _tabStates = {
    ProductStatus.selling: TabPageState(),
    ProductStatus.sold: TabPageState(),
    ProductStatus.off: TabPageState(),
  };

  // 暴露给 UI 的数据快捷访问器
  List<ProductModel> getItems(ProductStatus status) => _tabStates[status]!.items;
  bool isLoading(ProductStatus status) => _tabStates[status]!.isLoading;
  bool hasMore(ProductStatus status) => _tabStates[status]!.hasMore;


  Future<void> init() async{
   try{
     await Future.wait([
       loadCounts(),
       loadPartner(),
       loadPage(ProductStatus.selling)
     ]);
   }catch(e){
     _logger.e(e);
     AppToast.warn(e.toString());
   }finally{
     _isInitialized = true;
     notifyListeners();
   }
  }

  /// 📥 核心方法 1：获取顶部数量看板（通常进入页面就立刻调用）
  Future<void> loadCounts() async {
    _isCountLoading = true;
    notifyListeners();

    try {
      final counts = await ProductRepository.fetchMineCounts(userId: partnerId);
      _sellingCount = counts?.selling ?? 0;
      _soldCount = counts?.sold ?? 0;
      _offShelfCount = counts?.off ?? 0;
    } catch (e) {
      debugPrint('加载数量失败: $e');
    } finally {
      _isCountLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPartner() async {
    try {
      partner = await Partner.fetchPartnerById(partnerId);
    } catch (e) {
      debugPrint('加载商家信息失败: $e');
    }
  }

  /// 根据 Tab 状态进行懒加载和分页请求
  Future<void> loadPage(ProductStatus status, {bool isRefresh = false}) async {
    final state = _tabStates[status]!;

    // 如果已经在加载，或者非刷新情况下已经没有更多数据了，直接拦截
    if (state.isLoading || (!isRefresh && !state.hasMore)) return;

    if (isRefresh) {
      state.currentPage = 1;
      state.hasMore = true;
      // 刷新时不清除原有数据，等新数据回来再替换，防止闪烁；也可以选择清除
    }

    state.isLoading = true;
    if(_isInitialized)notifyListeners();

    try {
      final result = await ProductRepository.fetchMine(
        status: status.index,
        page: state.currentPage,
        limit: 10,
        userId: partnerId,
      );

      if (result != null) {
        final newItems = result.data;
        final hasNext = result.currentPage < result.lastPage;

        if (isRefresh) {
          state.items = newItems;
        } else {
          state.items.addAll(newItems);
        }

        state.isFirstLoaded = true;
        state.hasMore = hasNext;
        if (state.hasMore) {
          state.currentPage++;
        }
      }
    } catch (e) {
      debugPrint('加载分页失败: $e');
    } finally {
      state.isLoading = false;
      if(_isInitialized)notifyListeners();
    }
  }

  /// 🟢 供外部调用的全量刷新（通常用于从发布/编辑页返回时调用）
  /// [currentStatus] 为当前用户正在浏览的 Tab 状态
  Future<void> refreshCurrentTabAndCounts(ProductStatus currentStatus) async {

    await Future.wait([
      loadCounts(),
      loadPage(currentStatus, isRefresh: true),
    ]);

    _tabStates.forEach((status, state) {
      if (status != currentStatus) {
        state.isFirstLoaded = false;
      }
    });
  }

  ///当切换 Tab 时触发的懒加载逻辑
  void handleTabSwitch(int index) {
    final status = ProductStatus.values[index];
    final state = _tabStates[status]!;

    // 只有当该 Tab 从未加载过时，才触发第一次接口请求（实现懒加载）
    if (!state.isFirstLoaded) {
      loadPage(status);
    }
  }


}