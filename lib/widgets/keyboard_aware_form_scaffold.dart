import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../styles/scroll_behavior.dart';
import '../utils/misc.dart';

void _ensureKeyboardAwareFieldVisible(BuildContext fieldContext) {
  void scroll() {
    if (!fieldContext.mounted) return;
    Scrollable.ensureVisible(
      fieldContext,
      alignment: 0.5,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
    );
  }

  SchedulerBinding.instance.addPostFrameCallback((_) => scroll());
}

/// 聚焦时自动滚入可见区域；须放在 [KeyboardAwareFormScaffold] 或 [KeyboardAwareFormBinder] 内使用。
class KeyboardAwareFormField extends StatefulWidget {
  const KeyboardAwareFormField({
    super.key,
    required this.builder,
  });

  final Widget Function(FocusNode focusNode) builder;

  @override
  State<KeyboardAwareFormField> createState() => _KeyboardAwareFormFieldState();
}

class _KeyboardAwareFormFieldState extends State<KeyboardAwareFormField> {
  final _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChanged);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChanged);
    _focusNode.dispose();
    super.dispose();
  }

  void _onFocusChanged() {
    if (!_focusNode.hasFocus) return;
    _scrollIntoView();
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted && _focusNode.hasFocus) {
        _scrollIntoView();
      }
    });
  }

  void _scrollIntoView() {
    KeyboardAwareFormScope.maybeOf(context)?.ensureFieldVisible(context);
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(_focusNode);
  }
}

class KeyboardAwareFormScope extends InheritedWidget {
  const KeyboardAwareFormScope({
    required this.ensureFieldVisible,
    required super.child,
  });

  final void Function(BuildContext fieldContext) ensureFieldVisible;

  static KeyboardAwareFormScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<KeyboardAwareFormScope>();
  }

  @override
  bool updateShouldNotify(KeyboardAwareFormScope oldWidget) => false;
}

/// 为 ListView / RefreshIndicator 等自定义页面提供聚焦滚入与点空白收键盘。
class KeyboardAwareFormBinder extends StatelessWidget {
  const KeyboardAwareFormBinder({
    super.key,
    required this.child,
    this.dismissKeyboardOnTapOutside = true,
  });

  final Widget child;
  final bool dismissKeyboardOnTapOutside;

  @override
  Widget build(BuildContext context) {
    Widget content = child;

    if (dismissKeyboardOnTapOutside) {
      content = GestureDetector(
        onTap: closeKeyboard,
        behavior: HitTestBehavior.translucent,
        child: content,
      );
    }

    return KeyboardAwareFormScope(
      ensureFieldVisible: _ensureKeyboardAwareFieldVisible,
      child: content,
    );
  }
}

/// 带输入框的表单页通用布局：可滚动内容区 + 贴底操作区。
///
/// - [footer] 贴底固定，键盘弹出时**不会**上移
/// - 滚动区留白 + [KeyboardAwareFormField] 聚焦时自动滚入键盘上方
/// - 点空白或下拉可收键盘
class KeyboardAwareFormScaffold extends StatelessWidget {
  const KeyboardAwareFormScaffold({
    super.key,
    this.appBar,
    required this.body,
    this.footer,
    this.backgroundColor,
    this.bodyPadding = const EdgeInsets.fromLTRB(16, 16, 16, 16),
    this.footerPadding = const EdgeInsets.fromLTRB(16, 8, 16, 12),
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
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    final resolvedBodyPadding = bodyPadding.resolve(Directionality.of(context));

    Widget scrollBody = ScrollConfiguration(
      behavior: DisableScrollGlow(),
      child: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: resolvedBodyPadding.copyWith(
          bottom: resolvedBodyPadding.bottom + keyboardInset,
        ),
        child: body,
      ),
    );

    if (dismissKeyboardOnTapOutside) {
      scrollBody = GestureDetector(
        onTap: closeKeyboard,
        behavior: HitTestBehavior.translucent,
        child: scrollBody,
      );
    }

    return KeyboardAwareFormScope(
      ensureFieldVisible: _ensureKeyboardAwareFieldVisible,
      child: Scaffold(
        backgroundColor: backgroundColor,
        resizeToAvoidBottomInset: false,
        appBar: appBar,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(child: scrollBody),
            if (footer != null)
              SafeArea(
                top: false,
                child: Padding(
                  padding: footerPadding,
                  child: footer,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
