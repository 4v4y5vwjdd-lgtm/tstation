import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../screens/idle_goods_screen/idle_goods_main_screen.dart';
import '../styles/color.dart';
import 'keyword_box.dart';
import 'popup_menu.dart';

/// 首頁頂部導航：左側閒置物品入口、中間搜尋框、右側三點選單。
class HomeAppbarSearch extends StatelessWidget implements PreferredSizeWidget {
  const HomeAppbarSearch({
    super.key,
    this.currentCountry,
    required this.hintText,
    required this.onSearchSubmitted,
    required this.popupMenuItems,
    this.showAreaSwitcher = true,
    this.onAfterLocationChanged,
    this.actions,
    this.searchField,
  });

  final Map<String, dynamic>? currentCountry;
  final String hintText;
  final void Function(String keyword) onSearchSubmitted;
  final List<PopupMenuEntry<dynamic>> popupMenuItems;

  /// 为 false 时不显示左上角「閒置物品」入口（如闲置物品首页）。
  final bool showAreaSwitcher;
  final VoidCallback? onAfterLocationChanged;
  final List<Widget>? actions;

  /// 自定义搜索框（如闲置首页最近搜索联想）；为 null 时使用默认 [KeywordBox]。
  final Widget? searchField;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  static const String _idleNavIconAsset =
      'assets/images/shelves_96dp_FFFFFF.png';

  static const Color _idleNavBg = Color(0xFFFFF0F3);

  TextStyle get _idleNavTextStyle => TextStyle(
    fontSize: 13,
    height: 1.15,
    fontWeight: FontWeight.w800,
    color: AppColor.secondary,
    letterSpacing: 0.2,
  );

  Widget _idleGoodsNavLabel(BuildContext context) {
    final l10n = L10n.of(context)!;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: _idleNavBg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 4, 4, 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            ColorFiltered(
              colorFilter: ColorFilter.mode(
                AppColor.secondary,
                BlendMode.srcIn,
              ),
              child: Image.asset(
                _idleNavIconAsset,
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
                    Text(l10n.idleGoodsNavLine1, style: _idleNavTextStyle),
                    Text(l10n.idleGoodsNavLine2, style: _idleNavTextStyle),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(left: 1),
                  child: Icon(
                    Icons.keyboard_arrow_down,
                    size: 16,
                    color: AppColor.secondary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppBar(
      elevation: 2,
      backgroundColor: Colors.white,
      titleSpacing: 0,
      automaticallyImplyLeading: false,
      leadingWidth: showAreaSwitcher ? 90 : 0,
      leading: showAreaSwitcher
          ? Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute(
                builder: (context) => const IdleGoodsMainScreen(),
              ),
            );
          },
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.only(left: 6, right: 0),
            child: Center(child: _idleGoodsNavLabel(context)),
          ),
        ),
      )
          : null,
      title: Padding(
        padding: EdgeInsets.only(left: showAreaSwitcher ? 8 : 12),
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
