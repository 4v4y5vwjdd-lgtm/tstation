import 'package:flutter/widgets.dart';

import '../../../config/definition.dart';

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
          '暫時沒有任何記錄',
          style: TextStyle(
            color: AppColor.paragraph,
          ),
        ),
      ),
    );
  }
}
