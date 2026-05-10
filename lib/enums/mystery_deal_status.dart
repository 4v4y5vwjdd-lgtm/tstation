import 'package:flutter/cupertino.dart';

import '../l10n/l10n.dart';

enum MysteryDealStatus{

  pending(1, 'Pending'), // 待上线(草稿)
  post(2, 'Post'), // 已上线
  closed(3, 'Closed'), // 已下架
  deleted(4, 'Deleted'); // 已删除
  final int id;
  final String label;
  const MysteryDealStatus(this.id, this.label);

  static  MysteryDealStatus fromId(int id) {
    return MysteryDealStatus.values.firstWhere(
          (status) => status.id == id,
      // orElse: () => throw ArgumentError.value(id, 'id', 'No MysteryDealStatus with this ID'),
    );
  }
}
extension MysteryDealStatusLocalized on MysteryDealStatus {
  String getLocalizedLabel(BuildContext context) {
    switch (this) {
      case MysteryDealStatus.pending:
        return L10n.of(context)!.pPost;
      case MysteryDealStatus.post:
        return L10n.of(context)!.pApply;
      case MysteryDealStatus.closed:
        return L10n.of(context)!.mysteryArchived;
      case MysteryDealStatus.deleted:
        return L10n.of(context)!.mysteryArchived;
    }
  }
}