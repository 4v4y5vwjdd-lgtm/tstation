import 'package:flutter/material.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../l10n/l10n.dart';
import '../main.dart';
import '../styles/color.dart';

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
