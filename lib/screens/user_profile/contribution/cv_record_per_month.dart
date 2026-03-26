import 'package:flutter/material.dart';

import '../../../models/cv_model.dart';
import '../../../styles/box_decoration.dart';
import '../../../styles/color.dart';
import 'cv_record.dart';

class CvRecordPerMonth extends StatelessWidget {
  final List<CVModel> cvs;
  const CvRecordPerMonth({super.key, required this.cvs});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: roundedBoxWithShadow,
      margin: const EdgeInsets.fromLTRB(15, 0, 15, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var cv in cvs) ...[
            CvRecord(cv: cv),
            cvs.last != cv
                ? Divider(
              height: 0,
              color: AppColor.paragraph.withValues(alpha: 0.4),
            )
                : Container(),
          ],
        ],
      ),
    );
  }
}