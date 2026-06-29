import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../config/definition.dart';
import '../../../l10n/l10n.dart';
import '../../../models/cancellation.dart';
import '../../../models/partner.dart';
import '../../../styles/box_decoration.dart';
import '../../../styles/color.dart';

class CancelRecord extends StatelessWidget {
  final Cancellation cancellation;
  final Partner user;
  final Function()? onTap;
  const CancelRecord({
    super.key,
    required this.cancellation,
    this.onTap,
    required this.user,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        onTap?.call();
      },
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.all(10.0),
        margin: const EdgeInsets.all(8),
        decoration: roundedBoxWithShadow,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 4,
                    children: [
                      for (int i = 0; i < cancellation.reasons.length; i++)
                        Text(
                          '#${cancellation.reasons[i].get(AppLocalization.currentLocale!)}',
                          style: TextStyle(
                            color: AppColor.paragraph,
                            fontSize: 13,
                          ),
                          strutStyle: const StrutStyle(
                            height: 1.5,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  DateFormat('yyyy-MM-dd').format(cancellation.createTime!).toString(),
                  style: const TextStyle(
                    fontSize: 10,
                  ),
                ),
              ],
            ),
            if (cancellation.comment != null) ...[
              const SizedBox(
                height: 10,
              ),
              Row(
                children: [
                  Text(
                    '${L10n.of(context)!.detailComment}: ',
                    style: TextStyle(
                      color: AppColor.primary,
                      fontSize: 14,
                    ),
                    strutStyle: const StrutStyle(
                      height: 1.5,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      cancellation.comment!,
                      style: TextStyle(
                        color: AppColor.paragraph,
                        fontSize: 14,
                      ),
                      overflow: TextOverflow.ellipsis,
                      strutStyle: const StrutStyle(
                        height: 1.5,
                      ),
                    ),
                  )
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
