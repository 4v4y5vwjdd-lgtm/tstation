import 'package:flutter/material.dart';

import '../../../../models/transaction.dart';
import '../../../../styles/box_decoration.dart';
import '../../../../styles/color.dart';
import 'transaction_record.dart';

class RecordPerMonth extends StatelessWidget {
  final List<Transaction> transactions;
  const RecordPerMonth({super.key, required this.transactions});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: roundedBoxWithShadow,
      margin: const EdgeInsets.fromLTRB(15, 0, 15, 18),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var tran in transactions) ...[
            TransactionRecord(tran: tran),
            transactions.last != tran
                ? Divider(
                    height: 0,
                    color: AppColor.paragraph.withOpacity(0.4),
                  )
                : Container(),
          ],
        ],
      ),
    );
  }
}
