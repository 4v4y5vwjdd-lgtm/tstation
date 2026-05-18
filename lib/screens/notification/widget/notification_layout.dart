import 'package:flutter/cupertino.dart';

import '../../../styles/color.dart';
import '../../../utils/common.dart';
import '../../../widgets/layout_box.dart';

class NotificationLayout extends StatelessWidget {
  final String title;
  final String time;
  final String? subtitle;
  final String? imageUrl;
  final bool unread;
  final VoidCallback onTap;

  const NotificationLayout({
    super.key,
    required this.title,
    required this.time,
    this.subtitle,
    this.imageUrl,
    required this.unread,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: GestureDetector(
        onTap: onTap,
        child: Stack(
          children: [
            LayoutBox(
              child: Padding(
                padding: const EdgeInsets.all(8.0),
                child: Column(
                  children: [
                    /// 标题 + 时间
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: Text(
                              title,
                              style: const TextStyle(fontSize: 17),
                            ),
                          ),
                        ),
                        Text(
                          time,
                          style: const TextStyle(fontSize: 10),
                        ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    /// 图片 + 副标题
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (imageUrl != null)
                          Container(
                            height: 50,
                            width: 50,
                            margin: const EdgeInsets.only(right: 8),
                            decoration: BoxDecoration(
                              image: DecorationImage(
                                image: appNetworkImage(imageUrl!),
                                fit: BoxFit.cover,
                              ),
                              borderRadius: BorderRadius.circular(5),
                            ),
                          ),

                        if (subtitle != null)
                          Expanded(
                            child: Text(
                              subtitle!,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                              style: TextStyle(
                                color: AppColor.paragraph,
                                fontSize: 12,
                              ),
                            ),
                          )
                      ],
                    ),
                  ],
                ),
              ),
            ),

            /// 未读点
            if (unread)
              Positioned(
                left: 3,
                top: 3,
                child: Container(
                  height: 8,
                  width: 8,
                  decoration: BoxDecoration(
                    color: AppColor.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
              )
          ],
        ),
      ),
    );
  }
}