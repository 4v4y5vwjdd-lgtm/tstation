import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:logger/logger.dart';

import '../../../l10n/l10n.dart';
import '../../../main.dart';
import '../../../models/idle/product_model.dart';
import '../../../models/listing_blind_box_summary.dart';
import '../../../utils/dialog.dart';
import '../../../utils/product_repository.dart';

class TabPageState {
  List<ProductModel> items = [];
  int currentPage = 1;
  bool hasMore = true;
  bool isLoading = false;
  bool isFirstLoaded = false;
}

final _logger = GetIt.I.get<Logger>();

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

  ListingBlindBoxSummary? _blindBoxSummary;
  ListingBlindBoxSummary? get blindBoxSummary => _blindBoxSummary;

  bool _isBlindBoxLoading = false;
  bool get isBlindBoxLoading => _isBlindBoxLoading;

  // 2. 统一管理三个 Tab 的分页状态
  final Map<ProductStatus, TabPageState> _tabStates = {
    ProductStatus.selling: TabPageState(),
    ProductStatus.sold: TabPageState(),
    ProductStatus.off: TabPageState(),
  };

  List<ProductModel> getItems(ProductStatus status) => _tabStates[status]!.items;
  bool isLoading(ProductStatus status) => _tabStates[status]!.isLoading;
  bool hasMore(ProductStatus status) => _tabStates[status]!.hasMore;

  /// 判断当前 Tab 的商品是否已经全部勾选
  bool isAllSelected(ProductStatus status) {
    final items = getItems(status);
    if (items.isEmpty) return false;
    // 检查当前列表的所有商品 ID 是否都包含在 selectedProductIds 中
    return items.every((item) => selectedProductIds.contains(item.id));
  }

  /// 全选 / 取消全选 当前 Tab 的所有商品
  void toggleSelectAll(ProductStatus status) {
    final items = getItems(status);
    if (items.isEmpty) return;

    if (isAllSelected(status)) {
      // 如果已经全选了，则把当前列表的所有 ID 从选中集合中移除
      for (var item in items) {
        selectedProductIds.remove(item.id);
      }
      // 如果移除后集合空了，自动退出多选模式
      if (selectedProductIds.isEmpty) {
        isMultiSelectMode = false;
      }
    } else {
      // 如果没有全选，则把当前列表的所有 ID 都加进去
      for (var item in items) {
        selectedProductIds.add(item.id);
      }
    }
    notifyListeners();
  }

// 存储当前选中的商品 ID
  final Set<int> selectedProductIds = {};
  bool isMultiSelectMode = false;

  /// 进入多选模式并勾选当前长按的商品
  void enterMultiSelectMode(int initialId) {
    isMultiSelectMode = true;
    selectedProductIds.clear();
    selectedProductIds.add(initialId);
    notifyListeners();
  }

  /// 退出多选模式
  void exitMultiSelectMode() {
    isMultiSelectMode = false;
    selectedProductIds.clear();
    notifyListeners();
  }

  /// 切换选中状态
  void toggleSelectProduct(int id) {
    if (selectedProductIds.contains(id)) {
      selectedProductIds.remove(id);
      // 如果全部取消勾选了，自动退出多选模式
      if (selectedProductIds.isEmpty) {
        isMultiSelectMode = false;
      }
    } else {
      selectedProductIds.add(id);
    }
    notifyListeners();
  }

  void reset() {
    _sellingCount = 0;
    _soldCount = 0;
    _offShelfCount = 0;

    _tabStates.clear();

    _tabStates.addAll({
      ProductStatus.selling: TabPageState(),
      ProductStatus.sold: TabPageState(),
      ProductStatus.off: TabPageState(),
    });

    notifyListeners();
  }

  /// 获取顶部数量看板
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

  Future<void> loadBlindBoxSummary() async {
    _isBlindBoxLoading = true;
    notifyListeners();

    try {
      _blindBoxSummary = await ListingBlindBoxSummary.fetch();
    } catch (e) {
      debugPrint('加载盲盒进度失败: $e');
    } finally {
      _isBlindBoxLoading = false;
      notifyListeners();
    }
  }

  ///根据 Tab 状态进行分页请求
  Future<void> loadPage(ProductStatus status, {bool isRefresh = false}) async {
    final state = _tabStates[status]!;

    if (state.isLoading || (!isRefresh && !state.hasMore)) return;

    if (isRefresh) {
      state.currentPage = 1;
      state.hasMore = true;
    }

    state.isLoading = true;
    notifyListeners();

    try {
      final result = await ProductRepository.fetchMine(
        status: status.index,
        page: state.currentPage,
        limit: 10,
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
      notifyListeners();
    }
  }

  ///  全量刷新（外部编辑/发布商品成功回传后调用）
  Future<void> refreshCurrentTabAndCounts(ProductStatus currentStatus) async {
    await Future.wait([
      loadCounts(),
      loadBlindBoxSummary(),
      loadPage(currentStatus, isRefresh: true),
    ]);

    _tabStates.forEach((status, state) {
      if (status != currentStatus) {
        state.isFirstLoaded = false;
      }
    });
  }

  /// 切换 Tab 懒加载触发器
  void handleTabSwitch(int index) {
    final status = ProductStatus.values[index];
    final state = _tabStates[status]!;

    if (!state.isFirstLoaded) {
      loadPage(status);
    }
  }

  ///  业务操作：上架 / 下架 / 标记已售出
  Future<bool> updateProductStatus(ProductModel product, ProductStatus newStatus) async {
    try {
      if (newStatus == ProductStatus.sold) {
        final context = navigatorKey.currentContext;
        if (context == null || !context.mounted) return false;
        final completer = Completer<bool>();

        await twoBtnDialog(
          context: context,
          title: L10n.of(context)!.confirmMarkAsSold,
          msg: L10n.of(context)!.markAsSoldWarning,
          submitText: L10n.of(context)!.confirm,
          onSubmit: () async {
            Navigator.of(context).pop();
            final updateRes = await processUpdate(product, newStatus);
            completer.complete(updateRes);
          },
          onDismissed: () {
            if (!completer.isCompleted) {
              completer.complete(false);
            }
          },
        );

        return completer.future;
      } else {
        return await processUpdate(product, newStatus);
      }
    } catch (e) {
      debugPrint('修改状态失败: $e');
      return false;
    }
  }

  /// 执行状态变更的核心逻辑
  Future<bool> processUpdate(ProductModel product, ProductStatus newStatus) async {
    try {
      final updated = await ProductRepository.updateStatus(
        productId: product.id,
        status: newStatus.index,
      );
      if (updated == null) return false;

      _tabStates.forEach((status, state) {
        state.items.removeWhere((item) => item.id == product.id);
      });

      if (_tabStates[newStatus]!.isFirstLoaded) {
        _tabStates[newStatus]!.items.insert(0, updated);
      } else {
        _tabStates[newStatus]!.isFirstLoaded = false;
      }
      await loadCounts();
      return true;
    } catch (e) {
      debugPrint('处理状态更新失败: $e');
    }
    return false;
  }

  /// 删除商品
  Future<bool> deleteProduct(ProductModel product) async {
    try {
      final deleted = await ProductRepository.delete(product.id);
      if (!deleted) return false;

      _tabStates.forEach((status, state) {
        state.items.removeWhere((item) => item.id == product.id);
      });

      await loadCounts();
      return true;
    } catch (e, s) {
      _logger.e(e, stackTrace: s);
    }
    return false;
  }

  Future<bool> batchUpdateProductStatus(ProductStatus newStatus) async {
    if (selectedProductIds.isEmpty) return false;

    final idList = selectedProductIds.toList();

    try {

      final List<ProductModel>? updatedProducts = await ProductRepository.batchUpdateStatus(
        productIds: idList,
        status: newStatus.index,
      );

      if (updatedProducts == null) return false;


      _tabStates.forEach((status, state) {
        state.items.removeWhere((item) => idList.contains(item.id));
      });


      if (_tabStates[newStatus]!.isFirstLoaded) {
        _tabStates[newStatus]!.items.insertAll(0, updatedProducts);
      } else {
        _tabStates[newStatus]!.isFirstLoaded = false;
      }
      await loadCounts();
      exitMultiSelectMode();
      return true;
    } catch (e, s) {
      _logger.e('批量更新状态失败: $e', stackTrace: s);
    }
    return false;
  }

  /// 批量删除商品（如果后端后续有实现 batchDelete 也可以无缝调用）
  Future<bool> batchDeleteProducts() async {
    if (selectedProductIds.isEmpty) return false;

    final idList = selectedProductIds.toList();

    try {
      // 调用 Repository 发起批量删除网络请求
      final success = await ProductRepository.batchDelete(productIds: idList);
      if (!success) return false;

      // 从本地列表中移除
      _tabStates.forEach((status, state) {
        state.items.removeWhere((item) => idList.contains(item.id));
      });

      await loadCounts();
      exitMultiSelectMode();
      return true;
    } catch (e, s) {
      _logger.e('批量删除商品失败: $e', stackTrace: s);
    }
    return false;
  }
}