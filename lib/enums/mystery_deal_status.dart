import 'package:flutter/cupertino.dart';

import '../l10n/l10n.dart';

enum MysteryDealStatus{

  pending(1, 'Pending'), // 待上线(草稿)
  post(2, 'Post'), // 已上线
  closed(3, 'Closed'); // 已下架
  final int id;
  final String label;
  const MysteryDealStatus(this.id, this.label);

  static  MysteryDealStatus fromId(int id) {
    return MysteryDealStatus.values.firstWhere(
          (status) => status.id == id,
      orElse: () => MysteryDealStatus.pending,
    );
  }
}
extension MysteryDealStatusLocalized on MysteryDealStatus {
  String getLocalizedLabel(BuildContext context) {
    switch (this) {
      case MysteryDealStatus.pending:
        return L10n.of(context)!.mysteryDraft;
      case MysteryDealStatus.post:
        return L10n.of(context)!.mysteryPublished;
      case MysteryDealStatus.closed:
        return L10n.of(context)!.mysteryArchived;
    }
  }
}