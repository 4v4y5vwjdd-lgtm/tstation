import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../../../config/definition.dart';
import '../../../models/deal_notification.dart';
import '../../../models/user.dart';
import '../../../styles/color.dart';
import '../../../utils/deal.dart';
import '../../../utils/package.dart';
import '../../../widgets/layout_box.dart';

class NotificationTile extends StatelessWidget {
  final DealNotification notification;
  const NotificationTile({
    super.key,
    required this.notification,
  });

  @override
  Widget build(BuildContext context) {
    final bool hasImage = notification.order.imageUrls.isNotEmpty;
    final User user = GetIt.instance.get<User>();
    return Container(
      margin: const EdgeInsets.all(8),
      child: GestureDetector(
        onTap: () async {
          DealNotification.read(
            context,
            id: notification.id,
          );
          Widget page = await pagePresetByStatus(
            order: notification.order,
            user: user,
            context: context,
          );
          if (!context.mounted) return;
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => page,
            ),
          );
        },
        child: LayoutBox(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasImage)
                  Stack(
                    children: [
                      Container(
                        height: 100,
                        width: 100,
                        margin: const EdgeInsets.only(right: 8),
                        decoration: BoxDecoration(
                          image: DecorationImage(
                            image: NetworkImage(
                              notification.order.thumbUrls.isEmpty
                                  ? notification.order.imageUrls[0].toString()
                                  : notification.order.thumbUrls[0].toString(),
                            ),
                            fit: BoxFit.cover,
                          ),
                          borderRadius: BorderRadius.circular(5),
                          border: Border.all(
                            color: AppColor.paragraph.withOpacity(0.2),
                            width: 1,
                          ),
                        ),
                      ),
                      if (!notification.isRead)
                        Positioned(
                          right: 5,
                          top: 0,
                          child: Transform.translate(
                            offset: const Offset(0, -5),
                            child: Container(
                              height: 10,
                              width: 10,
                              decoration: BoxDecoration(
                                color: AppColor.secondary,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        )
                    ],
                  ),
                Expanded(
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          !hasImage && !notification.isRead
                              ? Container(
                                  height: 10,
                                  width: 10,
                                  decoration: BoxDecoration(
                                    color: AppColor.secondary,
                                    shape: BoxShape.circle,
                                  ),
                                )
                              : Container(),
                          Text(
                            timeAgoDisplay(notification.createdAt),
                            style: const TextStyle(
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              notification.text.get(AppLocalization.currentLocale!),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          Text(
                            notification.order.title,
                            style: TextStyle(
                              color: AppColor.paragraph,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(
                        height: 5,
                      ),
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
