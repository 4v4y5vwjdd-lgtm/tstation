
import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../models/notice_model.dart';

class NoticeGradient extends StatelessWidget{
  final NoticeModel notice;
  final Function onKnown;
  final String? submitText;
  final String? secondText;
  final Function onLook;

  const NoticeGradient( {super.key,required this.notice, required this.onKnown, this.submitText, this.secondText, required this.onLook});

  @override
  Widget build(BuildContext context) {
    return  Container(
      constraints: const BoxConstraints(maxWidth: 400),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFF9E6),
            Color(0xFFFFEFD5),
            Color(0xFFFFF3E0),
          ],
        ),
        borderRadius: BorderRadius.circular(32),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.3),
            blurRadius: 40,
            spreadRadius: 0,
            offset: const Offset(0, 20),
          ),
        ],
        border: Border.all(
          color: Colors.white.withOpacity(0.8),
          width: 2,
        ),
      ),
      child: Stack(
        children: [
          // 装饰性背景圆圈
          Positioned(
            top: -30,
            right: -30,
            child: Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    Colors.orange.withOpacity(0.15),
                    Colors.amber.withOpacity(0.1),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -20,
            left: -20,
            child: Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    Colors.yellow.withOpacity(0.12),
                    Colors.orange.withOpacity(0.08),
                  ],
                ),
              ),
            ),
          ),

          // 主要内容
          Padding(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // 顶部图标区域
                _buildIconSection(),

                const SizedBox(height: 24),

                // 标题
                Text(
                  notice.title,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3436),
                    height: 1.3,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16),

                // 内容
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.7),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: Colors.orange.withOpacity(0.2),
                      width: 1.5,
                    ),
                  ),
                  child: Text(
                    notice.content,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Color(0xFF636E72),
                      height: 1.6,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

                const SizedBox(height: 28),

                // 确认按钮
                // _buildConfirmButton(),
                _buildActionButtons(context)
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildIconSection() {
    return Container(
      width: 100,
      height: 100,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFFFD93D),
            Color(0xFFFFB830),
          ],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.4),
            blurRadius: 20,
            spreadRadius: 2,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Center(
        child: Text(
          '🎉',
          style: const TextStyle(
            fontSize: 50,
          ),
        ),
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    final String? actionPath =notice.payload?['path'];
    final bool hasAction = actionPath != null && actionPath.isNotEmpty;

    return Row(
      children: [

        Expanded(
          child: _buildSingleActionButton(
            text: secondText ?? L10n.of(context)!.known,
            isPrimary: !hasAction,
            onTap: (){onKnown.call();},
          ),
        ),

        if (hasAction) ...[
          const SizedBox(width: 12),
          Expanded(
            child: _buildSingleActionButton(
              text: submitText ?? notice.actionName ?? L10n.of(context)!.toKnown,
              isPrimary: true,
              onTap: (){onLook.call();},
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildSingleActionButton({
    required String text,
    required bool isPrimary,
    required VoidCallback onTap,
  }) {
    return Container(
      height: 52,
      decoration: BoxDecoration(
        gradient: isPrimary
            ? const LinearGradient(
          colors: [Color(0xFFFF9A3D), Color(0xFFFFB830)],
        )
            : null,
        color: isPrimary ? null : const Color(0xFFFF9A3D).withOpacity(0.1),
        borderRadius: BorderRadius.circular(26),
        boxShadow: isPrimary
            ? [
          BoxShadow(
            color: const Color(0xFFFF9A3D).withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ]
            : [],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(26),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  text,
                  style: TextStyle(
                    color: isPrimary ? Colors.white : const Color(0xFFFF9A3D),
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}