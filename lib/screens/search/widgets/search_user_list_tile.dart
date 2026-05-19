import 'package:flutter/material.dart';

import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../utils/common.dart';

/// 搜索结果页 · 用户 Tab 列表行
class SearchUserListTile extends StatelessWidget {
  const SearchUserListTile({
    super.key,
    required this.user,
    required this.onTap,
  });

  final SearchUserResult user;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final bio = user.description?.trim();
    return Material(
      color: Colors.white,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              CircleAvatar(
                radius: 20,
                backgroundImage: appNetworkImage(user.avatarUrl),
                backgroundColor: const Color(0xFFF0F0F0),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.username,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColor.title,
                      ),
                    ),
                    if (bio != null && bio.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        bio,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColor.paragraph,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right,
                color: AppColor.paragraph.withValues(alpha: 0.45),
                size: 22,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
