import 'package:flutter/material.dart';
import 'package:pull_to_refresh_flutter3/pull_to_refresh_flutter3.dart';

import '../styles/color.dart';

ClassicFooter? buildCustomFooter({bool hide = false}) {
  return ClassicFooter(
    loadStyle: LoadStyle.ShowWhenLoading,
    canLoadingText: '上拉以加載更多',
    noDataText: hide ? '' : '沒有更多資料',
    loadingText: '加載中...',
    idleText: '上拉以加載更多',
    noMoreIcon: Icon(
      Icons.clear,
      color: hide ? Colors.transparent : AppColor.paragraph,
    ),
  );
}
