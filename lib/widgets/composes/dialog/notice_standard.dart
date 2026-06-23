import 'package:flutter/material.dart';

import '../../../l10n/l10n.dart';
import '../../../models/notice_model.dart';
import '../../../styles/color.dart';

class NoticeStandard extends StatelessWidget{
  final NoticeModel notice;
  final Function onKnown;
  final String? submitText;
  final String? secondText;
  final Function onLook;

  const NoticeStandard( {super.key,required this.notice, required this.onKnown, this.submitText, this.secondText, required this.onLook});

  @override
  Widget build(BuildContext context) {

    return  Stack(
      alignment: Alignment.topCenter,
      children: [

        _buildLightRay(),

        _buildMainCard(context),
      ],
    );
  }
  Widget _buildMainCard(BuildContext context) {
    final String? actionPath =notice.payload?['path'];
    final bool hasAction = actionPath != null && actionPath.isNotEmpty;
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
            notice.title,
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
            notice.content,
            style: TextStyle(
              fontSize: 15,
              color: AppColor.paragraph,
              height: 1.6,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 32),

          Row(
            children: [

              Expanded(
                child: _buildButton(
                  text: secondText ?? L10n.of(context)!.known,
                  isPrimary: !hasAction,
                  onTap: (){onKnown.call();},
                ),
              ),
              if(hasAction)...[
                const SizedBox(width: 12),
                Expanded(
                  child: _buildButton(
                    text: submitText ?? notice.actionName ?? L10n.of(context)!.toKnown,
                    isPrimary: true,
                    onTap: (){onLook.call();},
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
    required Function() onTap,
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
}