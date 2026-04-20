import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:logger/logger.dart';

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

/// template 2
/*class NoticeDialog extends StatefulWidget {
  final NoticeModel notice; // 保持兼容性
  final VoidCallback onConfirm;

  const NoticeDialog({
    super.key,
    required this.notice,
    required this.onConfirm,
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
    // 缩短了一点时间让弹出更干脆
    _controller = AnimationController(
      duration: const Duration(milliseconds: 450),
      vsync: this,
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.bounceOut, // 经典的 Material 弹出回弹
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
    final bool hasImage = widget.notice.imageUrl != null && widget.notice.imageUrl!.isNotEmpty;

    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
      child: Dialog(
        // 回归 Material 3 标准容器
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
        backgroundColor: Colors.white,
        clipBehavior: Clip.antiAlias, // 关键：裁切顶部图
        elevation: 12,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Container(
              constraints: const BoxConstraints(maxWidth: 380),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // 1. 顶部视觉区 (支持有图/无图)
                  if (hasImage)
                    _buildHeroImage(widget.notice.imageUrl!)
                  else
                    _buildIconSection(),

                  // 2. 内容区
                  Padding(
                    padding: const EdgeInsets.fromLTRB(28, 24, 28, 12),
                    child: Column(
                      children: [
                        Text(
                          widget.notice.title,
                          style:  TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w900,
                            color: AppColor.primary,
                            height: 1.2,
                            letterSpacing: 0.5,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          widget.notice.content,
                          style:  TextStyle(
                            fontSize: 15,
                            color: AppColor.paragraph,
                            height: 1.6,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),

                  // 3. 底部操作区
                  Padding(
                    padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
                    child: _buildConfirmButton(),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // 大图模式
  Widget _buildHeroImage(String url) {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Image.network(
        url,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _buildIconSection(), // 失败回退
      ),
    );
  }

  // 纯文字模式下的欢快 Icon 区域
  Widget _buildIconSection() {
    return Container(
      width: double.infinity,
      height: 120,
      decoration: BoxDecoration(
        // 使用 Secondary (红) 的极淡化背景，明亮不刺眼
        color: AppColor.secondary.withOpacity(0.08),
      ),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
          child:  Icon(
            Icons.celebration, // 欢庆图标
            size: 48,
            color: AppColor.secondary,
          ),
        ),
      ),
    );
  }

  Widget _buildConfirmButton() {
    // 1. 获取跳转路径逻辑
    final String? actionPath = null;
    final bool hasAction = false;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4), // 稍微给点边距
      child: Row(
        children: [
          // 按钮 A：“知道了” (始终显示)
          Expanded(
            child: SizedBox(
              height: 52,
              child: OutlinedButton(
                onPressed: () {
                  widget.onConfirm();
                  Navigator.of(context).pop();
                },
                style: OutlinedButton.styleFrom(
                  // 如果没有跳转按钮，则“知道了”使用主色背景，否则使用透明背景
                  backgroundColor: hasAction ? Colors.transparent : AppColor.secondary,
                  foregroundColor: hasAction ? AppColor.secondary : Colors.white,
                  side: BorderSide(
                    color: AppColor.secondary.withOpacity(hasAction ? 0.4 : 0),
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: const Text(
                  '知道了',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),

          // 按钮 B：“去了解” (条件显示)
          if (hasAction) ...[
            const SizedBox(width: 12),
            Expanded(
              child: SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: () {
                    // 这里执行跳转 actionPath 的逻辑
                    debugPrint("跳转至: $actionPath");
                    Navigator.of(context).pop();
                  },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColor.secondary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Text(
                        '去了解',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: 6),
                      Icon(Icons.auto_awesome, size: 18),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}*/




/// template 1
/*class NoticeDialog extends StatefulWidget {
  final dynamic notice;
  final VoidCallback onConfirm;

  const NoticeDialog({
    super.key,
    required this.notice,
    required this.onConfirm,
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
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.elasticOut,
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
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
      child: Dialog(
        backgroundColor: Colors.transparent,
        elevation: 0,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Stack(
              alignment: Alignment.topCenter,
              children: [
                // 1. 背景氛围光晕
                _buildLightRay(),

                // 2. 主体卡片 (所有内容和按钮都在这里面)
                _buildMainCard(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMainCard(BuildContext context) {
    return Container(
      width: 300,
      padding: const EdgeInsets.fromLTRB(20, 40, 20, 24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColor.secondary.withOpacity(0.15),
          width: 3,
        ),
        boxShadow: [
          BoxShadow(
            color: AppColor.primary.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // 标题
          Text(
            widget.notice.title,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColor.secondary,
              height: 1.2,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),

          // 正文
          Text(
            widget.notice.content,
            style: TextStyle(
              fontSize: 15,
              color: AppColor.paragraph,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 32),

          // 3. 按钮组：并排放入控件内部
          Row(
            children: [
              // 次要按钮：知道了
              Expanded(
                child: _buildButton(
                  text: '知道了',
                  isPrimary: false,
                  onTap: () {
                    widget.onConfirm();
                    Navigator.of(context).pop();
                  },
                ),
              ),
              if(true)...[
                const SizedBox(width: 12),
                // 主要按钮：去了解
                Expanded(
                  child: _buildButton(
                    text: '去了解',
                    isPrimary: true,
                    onTap: () {
                      // 处理跳转逻辑
                      debugPrint("Navigate to info");
                    },
                  ),
                ),
              ]
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildButton({
    required String text,
    required bool isPrimary,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isPrimary ? AppColor.secondary : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isPrimary
              ? null
              : Border.all(color: AppColor.secondary.withOpacity(0.4), width: 1.5),
          boxShadow: isPrimary ? [
            BoxShadow(
              color: AppColor.secondary.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            )
          ] : [],
        ),
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              color: isPrimary ? Colors.white : AppColor.secondary,
              fontSize: 15,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLightRay() {
    return Container(
      width: 260,
      height: 260,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            AppColor.secondary.withOpacity(0.12),
            Colors.transparent,
          ],
        ),
      ),
    );
  }
}*/

/// 在APP启动时调用此方法检查并显示公告
class NoticeManager {
  static Future<void> checkAndShowNotice(
      ) async {
    try {
      final notices = await NoticeModel.checkNotice();
      final context = navigatorKey.currentContext;
      if (context == null || !context.mounted) return;
      if (notices != null && notices.isNotEmpty) {
        await _processNoticeQueue(notices);
        // 等待一小段时间，确保UI已加载
        /*for(var notice in notices){

          await showDialog(
            context: context,
            barrierDismissible: false,
            builder: (context) => NoticeDialog(
              notice: notice,
              onLook: () async {
                Navigator.of(context).pop();
                await NoticeActionHandler.handle(notice.payload);
                await notice.confirmNotice();
              },
              onKnown: ()async{
                Navigator.of(context).pop();
                await notice.confirmNotice();
              },
            ),
          );
        }*/
      }
    } catch (e) {
      print('Error checking notice: $e');
      // 静默失败,不影响用户体验
    }
  }
  static Future<void> _processNoticeQueue(List<NoticeModel> notices) async {
    final context = navigatorKey.currentContext;
    if (context == null || !context.mounted) return;
    if (notices.isEmpty) return;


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

    getIt.get<Logger>().d(result);
    if (result == 'look') {
      await notice.confirmNotice();
      await NoticeActionHandler.handle(notice.payload);
      if (remainingNotices.isNotEmpty) {
        await Future.delayed(const Duration(milliseconds: 100));
        await _processNoticeQueue(remainingNotices);
      }
    }
    else if (result == 'known') {
      await notice.confirmNotice();
      if (remainingNotices.isNotEmpty) {
        await Future.delayed(const Duration(milliseconds: 100));
        await _processNoticeQueue(remainingNotices);
      }
    }
  }
}