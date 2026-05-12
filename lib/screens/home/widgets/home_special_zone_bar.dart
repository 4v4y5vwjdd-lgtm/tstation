import 'package:flutter/material.dart';

import '../../../enums/sorting_order.dart';
import '../../../l10n/l10n.dart';
import '../../../models/zone_category.dart';
import '../../../models/search_query.dart';
import '../../../styles/color.dart';
import '../../search/enums/sorting_option.dart';
import '../../search/search_result_screen.dart';
import '../../search/search_screen.dart';
import '../../order/apis/mystery_api.dart';

/// 首页通告下方的专区栏：玩盲盒 + 数据库中的三个专区，整体居中；整栏白底。
class HomeSpecialZoneBar extends StatefulWidget {
  const HomeSpecialZoneBar({super.key});

  @override
  State<HomeSpecialZoneBar> createState() => _HomeSpecialZoneBarState();
}

class _HomeSpecialZoneBarState extends State<HomeSpecialZoneBar> {
  List<ZoneCategory> _categories = [];

  static const _circleBg = Color(0xFFFFF7F9);

  static const _assetZoneSort1 = 'assets/images/diversity_3.png';
  static const _assetZoneSort2 = 'assets/images/interests.png';
  static const _assetZoneSort3 = 'assets/images/cleaning_services.png';
  static const _assetPlayMystery = 'assets/images/help_center.png';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  Future<void> _load() async {
    final list = await MysteryApi.listCategories();
    if (!mounted) return;
    setState(() => _categories = list);
  }

  void _openMysterySearch(BuildContext context) {
    final query = SearchQuery(
      radius: 0,
      sortingOptions: Map.fromIterable(
        SortingOption.values,
        value: (_) => SortingOrder.none,
      ),
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SearchResultScreen(
          type: SearchType.mystery,
          query: query,
        ),
      ),
    );
  }

  void _openCategoryHub(BuildContext context, ZoneCategory c) {
    final query = SearchQuery(
      radius: 0,
      dealCategoryId: c.id,
      sortingOptions: Map.fromIterable(
        SortingOption.values,
        value: (_) => SortingOrder.none,
      ),
    );
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => SearchResultScreen(
          type: SearchType.service,
          query: query,
        ),
      ),
    );
  }

  /// [sort_order] 为 1/2/3 时用对应本地图；否则为 `null`，圆圈内不显示图片（仅占位）。
  String? _assetPathForCategory(ZoneCategory c) {
    switch (c.sortOrder) {
      case 1:
        return _assetZoneSort1;
      case 2:
        return _assetZoneSort2;
      case 3:
        return _assetZoneSort3;
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final itemWidth = (width - 32) / 4;
    final topThree = _categories.take(3).toList();
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            offset: const Offset(0, 1),
            blurRadius: 2,
            spreadRadius: 0,
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SizedBox(
                width: itemWidth,
                child: _ZoneItem(
                  label: L10n.of(context)!.playMystery,
                  imageAsset: _assetPlayMystery,
                  circleColor: _circleBg,
                  onTap: () => _openMysterySearch(context),
                ),
              ),
              for (final c in topThree)
                SizedBox(
                  width: itemWidth,
                  child: _ZoneItem(
                    label: c.name,
                    imageAsset: _assetPathForCategory(c),
                    circleColor: _circleBg,
                    onTap: () => _openCategoryHub(context, c),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ZoneItem extends StatelessWidget {
  const _ZoneItem({
    required this.label,
    this.imageAsset,
    required this.circleColor,
    required this.onTap,
  });

  static const _slot = SizedBox(width: 28, height: 28);

  final String label;
  final String? imageAsset;
  final Color circleColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: circleColor,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColor.secondary,
                  width: 1,
                ),
              ),
              alignment: Alignment.center,
              child: imageAsset != null
                  ? Image.asset(
                imageAsset!,
                width: 28,
                height: 28,
                fit: BoxFit.contain,
                errorBuilder: (_, __, ___) => _slot,
              )
                  : _slot,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                height: 1.2,
                color: Colors.black87,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
