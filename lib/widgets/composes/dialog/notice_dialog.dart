import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

import '../../../config/definition.dart';
import '../../../main.dart';
import '../../../models/notice_model.dart';
import '../../../screens/authentication/authentication_screen.dart';
import 'notice_action_handler.dart';
import 'notice_atmosphere.dart';
import 'notice_gradient.dart';
import 'notice_standard.dart';


class NoticeDialog extends StatefulWidget {
  final NoticeModel notice;
  final Function onLook;
  final Function onKnown;
  const NoticeDialog({
    super.key,
    required this.notice,
    required this.onLook,
    required this.onKnown,
  });

  @override
  State<NoticeDialog> createState() => _NoticeDialogState();
}

class _NoticeDialogState extends State<NoticeDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCirc,
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final template = widget.notice.template;
    Widget child;
    switch(template){
      case 0:
        child = NoticeStandard(notice: widget.notice, onKnown: widget.onKnown, onLook: widget.onLook,);
        break;
      case 1:
        child = NoticeGradient(notice: widget.notice, onLook: widget.onLook, onKnown: widget.onKnown,);
        break;
      case 2:
        child = NoticeAtmosphere(notice: widget.notice, onLook: widget.onLook, onKnown: widget.onKnown,);
        break;
      default:
        child = NoticeStandard(notice: widget.notice, onKnown: widget.onKnown, onLook: widget.onLook,);
    }
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(scale: _scaleAnimation, child: child),
        ),
      ),
    );
  }
}


/// 在APP启动时调用此方法检查并显示公告
class NoticeManager {
  static Future<void> checkAndShowNotice(BuildContext context) async {
    try {
      final notices = await NoticeModel.checkNotice();
      final context = navigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      if (notices != null && notices.isNotEmpty) {
        await _processNoticeQueue(context, notices);
      }
    } catch (e) {
      print('Error checking notice: $e');
      // 静默失败,不影响用户体验
    }
  }
  static Future<void> _processNoticeQueue(BuildContext context, List<NoticeModel> notices) async {


    final notice = notices.first;
    final remainingNotices = notices.sublist(1);


    final result = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => NoticeDialog(
        notice: notice,
        onLook: () {
          Navigator.of(ctx).pop('look');
        },
        onKnown: () {
          Navigator.of(ctx).pop('known');
        },
      ),
    );

    if (result == 'look') {
      await notice.confirmNotice();
      await NoticeActionHandler.handle(notice.payload);
      if (remainingNotices.isNotEmpty) {
        await Future.delayed(const Duration(milliseconds: 100));
        if (!context.mounted) return;
        await _processNoticeQueue(context, remainingNotices);
      }
    }
    else if (result == 'known') {
      await notice.confirmNotice();
      if (remainingNotices.isNotEmpty) {
        await Future.delayed(const Duration(milliseconds: 100));
        if (!context.mounted) return;
        await _processNoticeQueue(context, remainingNotices);
      }
    }
  }
}