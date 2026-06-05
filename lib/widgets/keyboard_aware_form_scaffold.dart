import 'package:flutter/material.dart';

import '../styles/scroll_behavior.dart';
import '../utils/misc.dart';

/// 带输入框的表单页通用布局：可滚动内容，键盘弹出时由系统自然顶起页面。
///
/// [footer] 跟在 [body] 下方一起滚动（与原版表单页一致）。
/// 点空白或下拉列表可收键盘。
class KeyboardAwareFormScaffold extends StatelessWidget {
  const KeyboardAwareFormScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.footer,
    this.backgroundColor,
    this.bodyPadding = const EdgeInsets.fromLTRB(16, 16, 16, 16),
    this.footerPadding = const EdgeInsets.fromLTRB(16, 20, 16, 20),
    this.dismissKeyboardOnTapOutside = true,
  });

  final PreferredSizeWidget? appBar;
  final Widget body;
  final Widget? footer;
  final Color? backgroundColor;
  final EdgeInsetsGeometry bodyPadding;
  final EdgeInsetsGeometry footerPadding;
  final bool dismissKeyboardOnTapOutside;

  @override
  Widget build(BuildContext context) {
    Widget scrollBody = ScrollConfiguration(
      behavior: DisableScrollGlow(),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: bodyPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            body,
            if (footer != null)
              Padding(
                padding: footerPadding,
                child: footer,
              ),
          ],
        ),
      ),
    );

    if (dismissKeyboardOnTapOutside) {
      scrollBody = GestureDetector(
        onTap: closeKeyboard,
        behavior: HitTestBehavior.translucent,
        child: scrollBody,
      );
    }

    return Scaffold(
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: true,
      appBar: appBar,
      body: scrollBody,
    );
  }
}
