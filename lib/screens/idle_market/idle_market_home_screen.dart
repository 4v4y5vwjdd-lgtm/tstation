import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:loader_overlay/loader_overlay.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../models/user.dart';
import '../../services/local_storage.dart';
import '../../utils/toast.dart';
import '../../widgets/home_appbar_popup_menu.dart';
import '../../widgets/home_appbar_search.dart';
import '../../enums/user_member_status.dart';
import '../idle_goods_screen/auth/idle_goods_auth_screen.dart';
import '../idle_goods_screen/idle_goods_main_screen.dart';
import 'idle_market_product_detail_screen.dart';
import 'idle_market_search_history.dart';
import 'idle_market_search_result_screen.dart';
import '../../utils/product_repository.dart';
import 'widgets/idle_item_grid_view.dart';
import 'widgets/idle_market_home_search_box.dart';

/// 闲置物品买卖 — 产品首页（顶栏 + 预览列表）。
class IdleMarketHomeScreen extends StatefulWidget {
  const IdleMarketHomeScreen({super.key});

  @override
  State<IdleMarketHomeScreen> createState() => _IdleMarketHomeScreenState();
}

class _IdleMarketHomeScreenState extends State<IdleMarketHomeScreen> {
  final User _user = GetIt.instance.get<User>();
  late List<PopupMenuEntry<dynamic>> _popupMenuItems;

  @override
  void didChangeDependencies() {
    AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
    super.didChangeDependencies();
    _popupMenuItems = buildHomeAppbarPopupMenuItems(
      context,
      user: _user,
      includePlayHow: false,
      includeSettings: false,
      includeLegalDocuments: true,
      onProfileWhenLoggedOut: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const IdleGoodsAuthScreen(),
          ),
        );
      },
      onProfileWhenLoggedIn: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const IdleGoodsMainScreen(
              initTab: MainTab.profile,
            ),
          ),
        );
      },
      onAfterLogout: () {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => const IdleGoodsMainScreen(),
          ),
              (route) => false,
        );
      },
      onAfterLanguageSwitch: (ctx) {
        Navigator.of(ctx).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => const IdleGoodsMainScreen(),
          ),
              (route) => false,
        );
      },
    );
  }

  Future<void> _openSearchResult(BuildContext context, String keyword) async {
    final q = keyword.trim();
    if (q.isEmpty) return;
    await IdleMarketSearchHistory.addRecent(
      GetIt.instance.get<LocalStorage>(),
      q,
    );
    if (!context.mounted) return;
    context.loaderOverlay.hide();
    Navigator.of(context).push(
      PageRouteBuilder<void>(
        opaque: true,
        pageBuilder: (context, _, __) => IdleMarketSearchResultScreen(
          keyword: q,
        ),
        transitionsBuilder: (_, animation, __, child) =>
            FadeTransition(opacity: animation, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;
    return Scaffold(
      appBar: HomeAppbarSearch(
        showAreaSwitcher: false,
        showTimeTradingSwitcher: true,
        hintText: l10n.searchItems,
        popupMenuItems: _popupMenuItems,
        searchField: IdleMarketHomeSearchBox(
          hintText: l10n.searchItems,
          onSubmitted: (keyword) => _openSearchResult(context, keyword),
        ),
        onSearchSubmitted: (keyword) => _openSearchResult(context, keyword),
      ),
      body: GestureDetector(
        onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
        behavior: HitTestBehavior.translucent,
        child: IdleItemGridView(
          fetchPage: (page) => ProductRepository.listFeed(page: page),
          onItemTap: (item) {
            if (item.id <= 0) return;
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => IdleMarketProductDetailScreen(
                  productId: item.id,
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
