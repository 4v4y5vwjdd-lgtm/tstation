import 'package:flutter/widgets.dart';

import '../../../l10n/l10n.dart';
import '../../../styles/color.dart';

class NoRecord extends StatelessWidget {
  final String? customText;
  const NoRecord({super.key, this.customText});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      child: Text(
        customText ?? L10n.of(context)!.currentlyNoRecord,
        style: TextStyle(
          color: AppColor.paragraph,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
