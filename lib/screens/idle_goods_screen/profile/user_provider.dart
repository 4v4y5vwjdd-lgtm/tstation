import 'package:flutter/material.dart';
import '../../../enums/verify_status.dart';
import '../../../models/idle/product_model.dart';
import '../../../utils/product_repository.dart'; // 请确保路径正确

// 定义一个内部类，用来聚合每个 Tab 独立的分页状态
class TabPageState {
  List<ProductModel> items = [];
  int currentPage = 1;
  bool hasMore = true;
  bool isLoading = false;
  bool isFirstLoaded = false; // 用于判断是否是第一次切换过来（实现懒加载）
}

class MineProvider with ChangeNotifier {
  // 1. 顶部的数量看板状态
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

  /// 📥 核心方法 1：获取顶部数量看板（通常进入页面就立刻调用）
  Future<void> loadCounts() async {
    _isCountLoading = true;
    notifyListeners();

    try {
      final counts = await ProductRepository.fetchMineCounts();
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

  /// 📥 核心方法 2：根据 Tab 状态进行懒加载和分页请求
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
    notifyListeners();

    try {
      // 📥 发送分页请求，传递当前页码和状态参数
      // var response = await api.get('/user/products', queryParameters: {
      //   'status': status.index,
      //   'page': state.currentPage,
      //   'per_page': 10,
      // });
      // List<ProductModel> newItems = (response.data['data'] as List).map((e) => ProductModel.fromJson(e)).toList();
      // bool hasNext = response.data['current_page'] < response.data['last_page'];

      // await Future.delayed(const Duration(milliseconds: 600)); // 模拟网络请求

      // 模拟生成分页数据
      List<ProductModel> newItems = List.generate(10, (index) {
        final uniqueId = (state.currentPage - 1) * 10 + index + 100;
        return ProductModel(
          id: uniqueId,
          title: '[第${state.currentPage}页] 物品名称 $uniqueId - 状态: ${status.name}',
          price: 199.0 + index,
          description: '', contact: '', status: status,
          verify: VerifyStatus.pending, createdAt: DateTime.now(), images: [],
        );
      });
      bool hasNext = state.currentPage < 3; // 模拟最多 3 页数据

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
    } catch (e) {
      debugPrint('加载分页失败: $e');
    } finally {
      state.isLoading = false;
      notifyListeners();
    }
  }

  /// 📥 核心方法 3：当切换 Tab 时触发的懒加载逻辑
  void handleTabSwitch(int index) {
    final status = ProductStatus.values[index];
    final state = _tabStates[status]!;

    // 只有当该 Tab 从未加载过时，才触发第一次接口请求（实现懒加载）
    if (!state.isFirstLoaded) {
      loadPage(status);
    }
  }

  /// 🔧 业务操作：改变状态（下架/重新上架）
  Future<void> updateProductStatus(ProductModel product, ProductStatus newStatus) async {
    try {
      // await api.post('/product/status', data: {'id': product.id, 'status': newStatus.index});

      // 1. 从当前 Tab 的数据源里移除该项
      _tabStates[product.status]!.items.removeWhere((item) => item.id == product.id);

      // 2. 动态更新顶部的数量统计
      _updateLocalCount(product.status, -1);
      _updateLocalCount(newStatus, 1);

      // 3. 如果目标 Tab 已经加载过数据了，可以把修改后的项塞进目标列表的头部，免去重新请求
      if (_tabStates[newStatus]!.isFirstLoaded) {
        _tabStates[newStatus]!.items.insert(0, product.copyWith(status: newStatus));
      }

      notifyListeners();
    } catch (e) {
      debugPrint('修改状态失败: $e');
    }
  }

  /// 🔧 业务操作：物理删除
  Future<void> deleteProduct(ProductModel product) async {
    try {
      // await api.delete('/product/${product.id}');
      _tabStates[product.status]!.items.removeWhere((item) => item.id == product.id);
      _updateLocalCount(product.status, -1);
      notifyListeners();
    } catch (e) {
      debugPrint('删除失败: $e');
    }
  }

  void _updateLocalCount(ProductStatus status, int offset) {
    if (status == ProductStatus.selling) _sellingCount += offset;
    if (status == ProductStatus.sold) _soldCount += offset;
    if (status == ProductStatus.off) _offShelfCount += offset;
    if (_sellingCount < 0) _sellingCount = 0;
    if (_soldCount < 0) _soldCount = 0;
    if (_offShelfCount < 0) _offShelfCount = 0;
  }
}