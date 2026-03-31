import 'package:flutter/material.dart';

import '../../../styles/color.dart';

class CommonSettingTile extends StatelessWidget {
  final String title;          // 左侧标题
  final String? trailingText;  // 右侧可选文字（如手机号、版本号等）
  final VoidCallback? onTap;   // 点击回调
  final Widget? leading;       // 左侧可选图标

  const CommonSettingTile({
    super.key,
    required this.title,
    this.trailingText,
    this.onTap,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      style: TextButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: const Size(0, 0),
        splashFactory: NoSplash.splashFactory,
        foregroundColor: Colors.white,
      ),
      onPressed: onTap,
      child: Row(
        children: [
          // 左侧图标（如果有的话）
          if (leading != null) ...[
            leading!,
            const SizedBox(width: 12),
          ],
          // 左侧主标题
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: AppColor.title,
                fontSize: 14,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
          // 右侧部分：文字 + 箭头
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (trailingText != null)
                Text(
                  trailingText!,
                  style: TextStyle(
                    color: AppColor.paragraph,
                    fontWeight: FontWeight.w400,
                    fontSize: 14,
                  ),
                ),
              const SizedBox(width: 4),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppColor.paragraph,
                size: 16,
              ),
            ],
          )
        ],
      ),
    );
  }
}