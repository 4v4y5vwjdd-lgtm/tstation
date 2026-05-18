import 'package:flutter/material.dart';

import '../../../enums/sorting_order.dart';
import '../../../l10n/l10n.dart';
import '../../../models/zone_category.dart';
import '../../../utils/zone_category_material_symbol_map.dart';
import '../../../models/search_query.dart';
import '../../../styles/color.dart';
import '../../search/enums/sorting_option.dart';
import '../../search/search_result_screen.dart';
import '../../search/search_screen.dart' show SearchType;
import '../../order/apis/mystery_api.dart';

/// 首页通告下方的专区栏：玩盲盒 + 数据库中 `active=1` 的专区，横向滑动；整栏白底。
///
/// 專區圖標：後端 `icon_image`（assets 或 URL）優先，否則 `material_symbol` → [zoneCategoryMaterialSymbolIcon]。
class HomeSpecialZoneBar extends StatefulWidget {
  const HomeSpecialZoneBar({super.key});

  @override
  State<HomeSpecialZoneBar> createState() => _HomeSpecialZoneBarState();
}

class _HomeSpecialZoneBarState extends State<HomeSpecialZoneBar> {
  List<ZoneCategory> _categories = [];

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

  /// 專區：有 `icon_image` 用圖（與 `material_symbol` 無需同名）；否則用 Material Symbol。
  Widget _categoryGlyph(ZoneCategory c) {
    const size = 32.0;
    final path = c.iconImage;
    if (path != null && path.isNotEmpty) {
      if (path.startsWith('http://') || path.startsWith('https://')) {
        return Image.network(
          path,
          width: size,
          height: size,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => Icon(
            zoneCategoryMaterialSymbolIcon(c.materialSymbol),
            size: 30,
            color: Colors.white,
          ),
        );
      }
      return Image.asset(
        path,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => Icon(
          zoneCategoryMaterialSymbolIcon(c.materialSymbol),
          size: 30,
          color: Colors.white,
        ),
      );
    }
    return Icon(
      zoneCategoryMaterialSymbolIcon(c.materialSymbol),
      size: 30,
      color: Colors.white,
    );
  }

  @override
  Widget build(BuildContext context) {
    const itemWidth = 76.0;
    final mysteryRaster = Image.asset(
      _assetPlayMystery,
      width: 32,
      height: 32,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => Icon(
        zoneCategoryMaterialSymbolIcon('help'),
        size: 30,
        color: Colors.white,
      ),
    );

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
        height: 92,
        child: ListView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(8, 6, 8, 6),
          children: [
            SizedBox(
              width: itemWidth,
              child: _ZoneItem(
                label: L10n.of(context)!.playMystery,
                icon: mysteryRaster,
                onTap: () => _openMysterySearch(context),
              ),
            ),
            for (final c in _categories)
              SizedBox(
                width: itemWidth,
                child: _ZoneItem(
                  label: c.name,
                  icon: _categoryGlyph(c),
                  onTap: () => _openCategoryHub(context, c),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ZoneItem extends StatelessWidget {
  const _ZoneItem({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final Widget icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Widget display = icon is Icon
        ? icon
        : ColorFiltered(
      colorFilter: const ColorFilter.mode(
        Colors.white,
        BlendMode.srcIn,
      ),
      child: icon,
    );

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
                color: AppColor.secondary,
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColor.secondary,
                  width: 1,
                ),
              ),
              alignment: Alignment.center,
              child: display,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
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
