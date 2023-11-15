import 'package:flutter/widgets.dart';

import '../../../l10n/l10n.dart';
import '../../../styles/color.dart';

class NoRecord extends StatelessWidget {
  const NoRecord({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      child: Container(
        alignment: Alignment.center,
        constraints: BoxConstraints(
          minHeight: MediaQuery.of(context).size.height * 0.9 - 40,
        ),
        child: Text(
          L10n.of(context)!.currentlyNoRecord,
          style: TextStyle(
            color: AppColor.paragraph,
          ),
        ),
      ),
    );
  }
}
