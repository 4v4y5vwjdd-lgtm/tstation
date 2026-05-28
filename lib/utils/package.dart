import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../config/definition.dart';
import '../enums/supported_locale.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../styles/color.dart';
import '../widgets/refresh/home_nested_water_drop_header.dart';
import 'package:timeago/timeago.dart' as timeago;

/// Lazy loading's `footer` style
ClassicFooter? customFooter({bool hide = false}) {
  return ClassicFooter(
    loadStyle: LoadStyle.ShowWhenLoading,
    canLoadingText: L10n.of(navigatorKey.currentContext!)!.pullToLoadMore,
    noDataText: hide ? '' : L10n.of(navigatorKey.currentContext!)!.noMore,
    loadingText: L10n.of(navigatorKey.currentContext!)!.loading,
    idleText: L10n.of(navigatorKey.currentContext!)!.pullToLoadMore,
    noMoreIcon: Icon(
      Icons.clear,
      color: hide ? Colors.transparent : AppColor.paragraph,
    ),
  );
}

/// 首頁 Nested 下拉刷新配置：觸發距離與水滴 header 總高度一致，避免拉一半就刷新。
Widget homeNestedRefreshConfig({required Widget child}) {
  return RefreshConfiguration(
    headerTriggerDistance: kHomeNestedHeaderTriggerDistance,
    enableBallisticRefresh: false,
    child: child,
  );
}

/// 首頁 Nested + 吸頂 Tab：與 [customHeader] 相同水滴完成態，並帶繪製下移避免被 Tab 擋住。
HomeNestedWaterDropHeader customHeaderHomeNested() {
  return HomeNestedWaterDropHeader(
    complete: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.check,
          color: AppColor.paragraph,
        ),
        const SizedBox(
          width: 10,
        ),
        Text(
          L10n.of(navigatorKey.currentContext!)!.refreshed,
          style: TextStyle(color: AppColor.paragraph),
        ),
      ],
    ),
  );
}

/// Lazy loading's `header` style
WaterDropHeader customHeader() {
  return WaterDropHeader(
    complete: Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.check,
          color: AppColor.paragraph,
        ),
        const SizedBox(
          width: 10,
        ),
        Text(
          L10n.of(navigatorKey.currentContext!)!.refreshed,
          style: TextStyle(color: AppColor.paragraph),
        ),
      ],
    ),
  );
}

/// Convert a [DateTime] object into timeago with locale
String timeAgoDisplay(DateTime time) {
  return DateTime.now().difference(time) >= const Duration(days: 7)
      ? DateFormat('yyyy-MM-dd').format(time)
      : timeago.format(
    time,
    locale: AppLocalization.currentLocale == SupportedLocale.en
        ? 'en'
        : AppLocalization.currentLocale == SupportedLocale.zhCn
        ? 'zh_CN'
        : 'zh',
  );
}
