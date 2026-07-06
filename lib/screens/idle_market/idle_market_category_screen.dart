import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../l10n/l10n.dart';
import '../../models/idle/product_category_node.dart';
import '../../services/api.dart';
import '../../styles/color.dart';
import '../idle_goods_screen/widget/product_category_picker_content.dart';
import 'idle_market_search_result_screen.dart';

/// 闲置物品 — 分類 Tab（多级分类浏览）。
class IdleMarketCategoryScreen extends StatefulWidget {
  const IdleMarketCategoryScreen({super.key});

  @override
  State<IdleMarketCategoryScreen> createState() =>
      _IdleMarketCategoryScreenState();
}

class _IdleMarketCategoryScreenState extends State<IdleMarketCategoryScreen> {
  List<ProductCategoryNode> _categories = [];
  bool _loading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    try {
      final res = await Api().get(path: 'api/idle/product/categories');
      if (!mounted) return;

      if (res?.success ?? false) {
        final list = res!.data?['categories'] as List<dynamic>? ?? [];
        setState(() {
          _categories = [
            for (final item in list)
              ProductCategoryNode.fromJson(item as Map<String, dynamic>),
          ];
          _loading = false;
        });
        return;
      }

      setState(() {
        _loading = false;
        _errorMessage = res?.message;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _errorMessage = 'error';
      });
    }
  }

  void _openCategoryResult(ProductCategoryNode category) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => IdleMarketSearchResultScreen(
          categoryId: category.id,
          categoryLabel: category.localizedPath(_categories),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: AppColor.primary,
      ),
      child: Scaffold(
        backgroundColor: Colors.white,
        body: _buildBody(l10n),
      ),
    );
  }

  Widget _buildTabTopBar(BuildContext context) {
    return ColoredBox(
      color: AppColor.primary,
      child: SizedBox(height: MediaQuery.paddingOf(context).top + 16),
    );
  }

  Widget _buildBody(L10n l10n) {
    if (_loading) {
      return Column(
        children: [
          _buildTabTopBar(context),
          const Expanded(
            child: Center(child: CircularProgressIndicator()),
          ),
        ],
      );
    }

    if (_errorMessage != null || _categories.isEmpty) {
      return Column(
        children: [
          _buildTabTopBar(context),
          Expanded(
            child: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _errorMessage ?? l10n.loadFailed,
                    style: TextStyle(color: AppColor.paragraph),
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: _loadCategories,
                    child: Text(l10n.retry),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    return ProductCategoryPickerContent(
      roots: _categories,
      showHeader: false,
      showTabHeader: true,
      onConfirmed: _openCategoryResult,
    );
  }
}
