import 'dart:ui';

import 'package:flutter/material.dart';

mixin CustomScrollBehaviorMixin {
  @override
  Set<PointerDeviceKind> get dragDevices => {
        PointerDeviceKind.touch,
        PointerDeviceKind.stylus,
        PointerDeviceKind.invertedStylus,
        PointerDeviceKind.trackpad,
        PointerDeviceKind.mouse,
        PointerDeviceKind.unknown,
      };
}

/// Enable scrolling for different device
///
/// Reference: https://juejin.cn/post/7143623032006213640
class CustomScrollBehavior = MaterialScrollBehavior
    with CustomScrollBehaviorMixin;
