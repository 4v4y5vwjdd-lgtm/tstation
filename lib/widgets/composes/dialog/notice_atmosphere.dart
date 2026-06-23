import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../models/notice_model.dart';
import '../../../styles/color.dart';

class NoticeAtmosphere extends StatelessWidget{
  final NoticeModel notice;
  final Function onKnown;
  final String? submitText;
  final String? secondText;
  final Function onLook;

  const NoticeAtmosphere( {super.key,required this.notice, required this.onKnown, this.submitText, this.secondText, required this.onLook});

  @override
  Widget build(BuildContext context) {
    return  Container(
      constraints: const BoxConstraints(maxWidth: 380),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
            _buildIconSection(),

          // 2. 内容区
          Padding(
            padding: const EdgeInsets.fromLTRB(28, 24, 28, 12),
            child: Column(
              children: [
                Text(
                  notice.title,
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
                  notice.content,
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
            child: _buildConfirmButton(context),
          ),
        ],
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


  Widget _buildIconSection() {
    return Container(
      width: double.infinity,
      height: 120,
      decoration: BoxDecoration(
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

  Widget _buildConfirmButton(BuildContext context) {
    // 1. 获取跳转路径逻辑
    final String? actionPath = notice.payload?['path'];
    final bool hasAction = actionPath != null && actionPath.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4), // 稍微给点边距
      child: Row(
        children: [

          Expanded(
            child: SizedBox(
              height: 52,
              child: OutlinedButton(
                onPressed: (){onKnown.call();},
                style: OutlinedButton.styleFrom(

                  backgroundColor: hasAction ? Colors.transparent : AppColor.secondary,
                  foregroundColor: hasAction ? AppColor.secondary : Colors.white,
                  side: BorderSide(
                    color: AppColor.secondary.withOpacity(hasAction ? 0.4 : 0),
                    width: 1.5,
                  ),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child:  Text(
                  secondText ?? L10n.of(context)!.known,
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
                  onPressed: (){onLook.call();},
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColor.secondary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children:  [
                      Text(
                        submitText ?? notice.actionName ?? L10n.of(context)!.toKnown,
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
}