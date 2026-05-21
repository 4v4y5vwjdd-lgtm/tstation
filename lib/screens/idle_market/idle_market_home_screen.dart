import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../config/definition.dart';
import '../../l10n/l10n.dart';
import '../../models/user.dart';
import '../../utils/toast.dart';
import '../../widgets/home_appbar_popup_menu.dart';
import '../../widgets/home_appbar_search.dart';
import '../../widgets/navigation.dart';
import 'idle_market_preview_data.dart';
import 'widgets/idle_item_grid_view.dart';

/// 闲置物品买卖 — 产品首页（顶栏 + 预览列表）。
class IdleMarketHomeScreen extends StatefulWidget {
  const IdleMarketHomeScreen({super.key});

  @override
  State<IdleMarketHomeScreen> createState() => _IdleMarketHomeScreenState();
}

class _IdleMarketHomeScreenState extends State<IdleMarketHomeScreen> {
  final User _user = GetIt.instance.get<User>();
  late List<PopupMenuEntry<dynamic>> _popupMenuItems;

  Map<String, dynamic> get _currentCountry =>
      AppLocalization.countries!
          .where((c) => c['code'] == AppLocalization.currentCountryCode)
          .firstOrNull ??
          AppLocalization.countries!.first;

  @override
  void didChangeDependencies() {
    AppLocalization.currentLocale = AppLocalization.getCurrentLocale(context);
    super.didChangeDependencies();
    _popupMenuItems = buildHomeAppbarPopupMenuItems(
      context,
      user: _user,
      includePlayHow: false,
      onProfileWhenLoggedIn: () {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => const DealAppLayout(index: 4),
          ),
              (route) => false,
        );
      },
      onAfterLogout: () {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => const IdleMarketHomeScreen(),
          ),
              (route) => false,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = L10n.of(context)!;
    return Scaffold(
      appBar: HomeAppbarSearch(
        currentCountry: _currentCountry,
        hintText: l10n.idleMarketSearchHint,
        popupMenuItems: _popupMenuItems,
        onAfterLocationChanged: () {
          if (!mounted) return;
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(
              builder: (context) => const IdleMarketHomeScreen(),
            ),
                (route) => false,
          );
        },
        onSearchSubmitted: (_) {
          AppToast.info(l10n.idleMarketTabSearch);
        },
      ),
      body: IdleItemGridView(
        items: idleMarketPreviewRows(),
        onItemTap: (_) => AppToast.info(l10n.idleMarketDetailComingSoon),
      ),
    );
  }
}
