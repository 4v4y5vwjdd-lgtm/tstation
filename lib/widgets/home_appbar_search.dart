import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../screens/idle_goods_screen/idle_goods_main_screen.dart';
import '../styles/color.dart';
import 'keyword_box.dart';
import 'navigation.dart';
import 'popup_menu.dart';

/// 首頁頂部導航：左側區域切換入口、中間搜尋框、右側三點選單。
class HomeAppbarSearch extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppbarSearch({
    super.key,
    this.currentCountry,
    required this.hintText,
    required this.onSearchSubmitted,
    required this.popupMenuItems,
    this.showAreaSwitcher = true,
    this.showTimeTradingSwitcher = false,
    this.onAfterLocationChanged,
    this.actions,
    this.searchField,
  });

  final Map<String, dynamic>? currentCountry;
  final String hintText;
  final void Function(String keyword) onSearchSubmitted;
  final List<PopupMenuEntry<dynamic>> popupMenuItems;

  /// 为 true 时左上角显示「閒置物品」，跳转闲置物品首页。
  final bool showAreaSwitcher;

  /// 为 true 时左上角显示「時間買賣」，跳转时间交易首页（与底部栏一致）。
  final bool showTimeTradingSwitcher;
  final VoidCallback? onAfterLocationChanged;
  final List<Widget>? actions;

  /// 自定义搜索框（如闲置首页最近搜索联想）；为 null 时使用默认 [KeywordBox]。
  final Widget? searchField;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  static const String _idleNavIconAsset =
      'assets/images/shelves_96dp_FFFFFF.png';

  static const String _timeTradingNavIconAsset =
      'assets/images/more_time_96dp_000000.png';

  static const Color _idleSwitcherNavBg = Color(0xFFFFF0F3);

  /// 与首页「極速變現」板块一致。
  static const LinearGradient _timeTradingGradient = LinearGradient(
    colors: [Color(0xFFFDAB5F), Color(0xFFFADC9E)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  TextStyle _switcherNavTextStyle(Color accent) => TextStyle(
    fontSize: 13,
    height: 1.15,
    fontWeight: FontWeight.w800,
    color: accent,
    letterSpacing: 0.2,
  );

  bool get _hasLeadingSwitcher =>
      showAreaSwitcher || showTimeTradingSwitcher;

  Widget _switcherNavLabel({
    required String iconAsset,
    required String line1,
    required String line2,
    required Color accentColor,
    Color? backgroundColor,
    Gradient? backgroundGradient,
  }) {
    assert(
    backgroundColor != null || backgroundGradient != null,
    'Provide backgroundColor or backgroundGradient',
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: backgroundGradient == null ? backgroundColor : null,
        gradient: backgroundGradient,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                accentColor,
                BlendMode.srcIn,
              ),
              child: Image.asset(
                iconAsset,
                width: 27,
                height: 27,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(line1, style: _switcherNavTextStyle(accentColor)),
                    Text(line2, style: _switcherNavTextStyle(accentColor)),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 1),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    size: 16,
                    color: accentColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _idleGoodsNavLabel(BuildContext context) {
    final l10n = L10n.of(context)!;
    return _switcherNavLabel(
      iconAsset: _idleNavIconAsset,
      line1: l10n.idleGoodsNavLine1,
      line2: l10n.idleGoodsNavLine2,
      backgroundColor: _idleSwitcherNavBg,
      accentColor: AppColor.secondary,
    );
  }

  Widget _timeTradingNavLabel(BuildContext context) {
    final l10n = L10n.of(context)!;
    return _switcherNavLabel(
      iconAsset: _timeTradingNavIconAsset,
      line1: l10n.timeTradingNavLine1,
      line2: l10n.timeTradingNavLine2,
      backgroundGradient: _timeTradingGradient,
      accentColor: AppColor.title,
    );
  }

  VoidCallback? _leadingOnTap(BuildContext context) {
    if (showAreaSwitcher) {
      return () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const IdleGoodsMainScreen(),
          ),
        );
      };
    }
    if (showTimeTradingSwitcher) {
      return () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => const DealAppLayout(index: 0),
          ),
        );
      };
    }
    return null;
  }

  Widget? _leading(BuildContext context) {
    if (showAreaSwitcher) {
      return Center(child: _idleGoodsNavLabel(context));
    }
    if (showTimeTradingSwitcher) {
      return Center(child: _timeTradingNavLabel(context));
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final onLeadingTap = _leadingOnTap(context);
    return AppBar(
      elevation: 2,
      backgroundColor: Colors.white,
      titleSpacing: 0,
      automaticallyImplyLeading: false,
      leadingWidth: _hasLeadingSwitcher ? 90 : 0,
      leading: onLeadingTap == null
          ? null
          : Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onLeadingTap,
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.only(left: 6, right: 0),
            child: _leading(context),
          ),
        ),
      ),
      title: Padding(
        padding: EdgeInsets.only(left: _hasLeadingSwitcher ? 8 : 12),
        child: SizedBox(
          height: 40,
          child: searchField ??
              KeywordBox(
                minListHeight: 40.0,
                maxListHeight: 160,
                hintText: hintText,
                enableRecentSearch: true,
                onSubmitted: onSearchSubmitted,
              ),
        ),
      ),
      actions: actions ??
          [
            PopupMenu(
              iconColor: AppColor.primary,
              items: popupMenuItems,
            ),
          ],
    );
  }
}
