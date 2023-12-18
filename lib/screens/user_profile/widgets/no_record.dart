import 'package:flutter/widgets.dart';

import '../../../l10n/l10n.dart';
import '../../../styles/color.dart';

class NoRecord extends StatelessWidget {
  const NoRecord({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      alignment: Alignment.center,
      height: MediaQuery.of(context).size.height * 0.9 - 40,
      width: MediaQuery.of(context).size.width,
      child: Text(
        L10n.of(context)!.currentlyNoRecord,
        style: TextStyle(
          color: AppColor.paragraph,
        ),
        textAlign: TextAlign.center,
      ),
    );
  }
}
