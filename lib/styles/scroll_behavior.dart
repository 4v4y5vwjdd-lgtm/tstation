import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

mixin CustomScrollBehaviorMixin {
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
class CustomScrollBehavior = MaterialScrollBehavior with CustomScrollBehaviorMixin;

/// Disable the default glowing effect when scroll to the top or bottom
class DisableScrollGlow extends ScrollBehavior {
  @override
  Widget buildOverscrollIndicator(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) {
    return child;
  }
}
