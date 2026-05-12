import 'package:flutter/material.dart';

import '../../enums/sorting_order.dart';
import '../../models/search_query.dart';
import '../../models/zone_category.dart';
import '../../styles/color.dart';
import '../search/enums/sorting_option.dart';
import '../search/search_result_screen.dart';
import '../search/search_screen.dart';

/// 首页专区入口的落地页：标题为专区名，内容为该专区下的服务单列表（与搜寻结果共用逻辑）。
class ZoneCategoryHubScreen extends StatelessWidget {
  const ZoneCategoryHubScreen({super.key, required this.category});

  final ZoneCategory category;

  @override
  Widget build(BuildContext context) {
    final query = SearchQuery(
      radius: 0,
      dealCategoryId: category.id,
      sortingOptions: Map.fromIterable(
        SortingOption.values,
        value: (_) => SortingOrder.none,
      ),
    );
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_outlined, color: Colors.white),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          category.name,
          style: const TextStyle(fontSize: 18, color: Colors.white),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SearchResultScreen(
          type: SearchType.service,
          query: query,
        ),
      ),
    );
  }
}
