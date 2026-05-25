import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';

/// 任务搜索 — 与当前位置相关的距离筛选（与发单「指定范围」radius 不同）。
enum DistanceFilterOption {
  none,
  nearest,
  m500,
  m800,
  km1;

  String label(BuildContext context) {
    final l10n = L10n.of(context)!;
    return switch (this) {
      none => '',
      nearest => l10n.sortNearestToMe,
      m500 => l10n.distance500m,
      m800 => l10n.distance800m,
      km1 => l10n.distance1km,
    };
  }

  int? get maxDistanceMeters => switch (this) {
    m500 => 500,
    m800 => 800,
    km1 => 1000,
    _ => null,
  };

  bool get requiresLocation =>
      this == nearest || maxDistanceMeters != null;
}
